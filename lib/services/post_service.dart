import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post.dart';

class PostService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Check if user has posted today
  Future<bool> hasPostedToday() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return false;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    try {
      final response = await _supabase
          .from('posts')
          .select()
          .eq('user_id', userId)
          .gte('created_at', startOfDay.toIso8601String())
          .lte('created_at', endOfDay.toIso8601String());

      return response.isNotEmpty;
    } catch (e) {
      print('Error checking if posted today: $e');
      return false;
    }
  }

  // Upload image to Supabase Storage
  Future<String?> uploadImage(File imageFile) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${userId}_$timestamp.jpg';

      await _supabase.storage.from('post-images').upload(fileName, imageFile);

      final imageUrl = _supabase.storage
          .from('post-images')
          .getPublicUrl(fileName);

      return imageUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // Create a new post
  Future<Post?> createPost({
    required String imageUrl,
    required String caption,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _supabase
          .from('posts')
          .insert({
            'user_id': userId,
            'image_url': imageUrl,
            'caption': caption,
          })
          .select()
          .single();

      return Post.fromJson(response);
    } catch (e) {
      print('Error creating post: $e');
      return null;
    }
  }

  // Get feed (all posts with pagination)
  Future<List<Post>> getFeed({int page = 0, int limit = 10}) async {
    try {
      final response = await _supabase
          .from('posts')
          .select('''
            *,
            profiles!inner(username, avatar_url)
          ''')
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      return (response as List).map((json) {
        final post = Post.fromJson(json);
        return Post(
          id: post.id,
          userId: post.userId,
          imageUrl: post.imageUrl,
          caption: post.caption,
          createdAt: post.createdAt,
          username: json['profiles']['username'] as String?,
          avatarUrl: json['profiles']['avatar_url'] as String?,
        );
      }).toList();
    } catch (e) {
      print('Error getting feed: $e');
      return [];
    }
  }

  // Get user's posts
  Future<List<Post>> getUserPosts(String userId) async {
    try {
      final response = await _supabase
          .from('posts')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Post.fromJson(json)).toList();
    } catch (e) {
      print('Error getting user posts: $e');
      return [];
    }
  }
}
