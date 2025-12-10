import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/post_service.dart';
import '../widgets/loading_indicator.dart';

class DailyPostScreen extends StatefulWidget {
  const DailyPostScreen({super.key});

  @override
  State<DailyPostScreen> createState() => _DailyPostScreenState();
}

class _DailyPostScreenState extends State<DailyPostScreen> {
  final _postService = PostService();
  final _captionController = TextEditingController();
  final _imagePicker = ImagePicker();

  File? _selectedImage;
  bool _isLoading = false;
  bool _hasPostedToday = false;
  bool _isCheckingStatus = true;

  @override
  void initState() {
    super.initState();
    _checkPostStatus();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _checkPostStatus() async {
    // Check if testing mode is enabled
    final prefs = await SharedPreferences.getInstance();
    final isTestingMode = prefs.getBool('testing_mode') ?? false;

    // If testing mode is ON, skip the daily check
    if (isTestingMode) {
      setState(() {
        _hasPostedToday = false;
        _isCheckingStatus = false;
      });
      return;
    }

    // Normal daily check
    final hasPosted = await _postService.hasPostedToday();
    setState(() {
      _hasPostedToday = hasPosted;
      _isCheckingStatus = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting image: $e'),
            backgroundColor: Colors.black,
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _publishPost() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image'),
          backgroundColor: Colors.black,
        ),
      );
      return;
    }

    if (_captionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a caption'),
          backgroundColor: Colors.black,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload image
      final imageUrl = await _postService.uploadImage(_selectedImage!);

      if (imageUrl == null) {
        throw Exception('Failed to upload image');
      }

      // Create post
      final post = await _postService.createPost(
        imageUrl: imageUrl,
        caption: _captionController.text.trim(),
      );

      if (post != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Post published successfully!'),
            backgroundColor: Colors.black,
          ),
        );

        setState(() {
          _selectedImage = null;
          _captionController.clear();
          _hasPostedToday = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error publishing post: $e'),
            backgroundColor: Colors.black,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingStatus) {
      return const LoadingIndicator();
    }

    if (_hasPostedToday) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Colors.black,
              ),
              const SizedBox(height: 24),
              Text(
                'You\'ve already shared today',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Come back tomorrow to share your next moment',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          Text(
            'Today\'s Moment',
            style: Theme.of(context).textTheme.displayLarge,
          ),

          const SizedBox(height: 8),

          Text(
            'Share one photo that captures your day',
            style: Theme.of(context).textTheme.bodyMedium,
          ),

          const SizedBox(height: 32),

          // Image preview or picker
          LayoutBuilder(
            builder: (context, constraints) {
              // Calculate responsive height (max 60% of screen height or width)
              final screenSize = MediaQuery.of(context).size;
              final maxHeight = screenSize.height * 0.5;
              final containerHeight =
                  screenSize.width - 48; // Full width minus padding
              final imageHeight = containerHeight < maxHeight
                  ? containerHeight
                  : maxHeight;

              return GestureDetector(
                onTap: _isLoading ? null : _showImageSourceDialog,
                child: Container(
                  height: imageHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit
                                .contain, // Changed to contain to show full image
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 48,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tap to select a photo',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // Caption input
          TextField(
            controller: _captionController,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Describe your moment...',
            ),
            maxLines: 3,
            maxLength: 280,
            enabled: !_isLoading,
          ),

          const SizedBox(height: 24),

          // Publish button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _publishPost,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Publish'),
            ),
          ),
        ],
      ),
    );
  }
}
