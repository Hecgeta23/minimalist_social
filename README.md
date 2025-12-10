# Minimalist Social - MVP

Una red social minimalista que permite a los usuarios compartir **una única foto al día** con un breve texto.

## 🎯 Características

- ✅ Autenticación con email y contraseña
- ✅ Publicación de una foto diaria con caption
- ✅ Feed global de descubrimiento
- ✅ Perfil de usuario básico
- ✅ Diseño minimalista y limpio

## 🛠️ Tecnologías

- **Flutter** - Framework de UI
- **Supabase** - Backend (Auth, Database, Storage)
- **Dart** - Lenguaje de programación

## 📋 Requisitos Previos

- Flutter SDK (3.9.2 o superior)
- Cuenta de Supabase (gratuita)
- Editor de código (VS Code, Android Studio, etc.)

## 🚀 Configuración

### 1. Clonar/Descargar el Proyecto

Este proyecto ya está inicializado. Si lo descargaste, simplemente navega al directorio.

### 2. Instalar Dependencias

```bash
flutter pub get
```

### 3. Configurar Supabase

#### 3.1 Crear Proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com)
2. Crea una cuenta o inicia sesión
3. Crea un nuevo proyecto
4. Espera a que se complete la configuración

#### 3.2 Ejecutar el Script SQL

1. En tu proyecto de Supabase, ve a **SQL Editor**
2. Abre el archivo `supabase/schema.sql` de este proyecto
3. Copia todo el contenido
4. Pégalo en el SQL Editor de Supabase
5. Haz clic en **Run**

Esto creará:
- Tabla `profiles` para información de usuarios
- Tabla `posts` para publicaciones
- Políticas de seguridad (RLS)
- Trigger para crear perfiles automáticamente

#### 3.3 Crear Bucket de Storage

1. En Supabase, ve a **Storage**
2. Haz clic en **Create bucket**
3. Nombre: `post-images`
4. Marca como **Public bucket**
5. Haz clic en **Create**

#### 3.4 Obtener Credenciales

1. En Supabase, ve a **Settings** > **API**
2. Copia:
   - **Project URL**
   - **anon public** key

#### 3.5 Configurar Credenciales en la App

Abre el archivo `lib/config/supabase_config.dart` y reemplaza:

```dart
static const String supabaseUrl = 'TU_URL_DE_SUPABASE';
static const String supabaseAnonKey = 'TU_ANON_KEY_DE_SUPABASE';
```

### 4. Ejecutar la Aplicación

```bash
flutter run
```

Selecciona el dispositivo/emulador donde quieres ejecutar la app.

## 📱 Uso de la Aplicación

### Registro e Inicio de Sesión

1. Al abrir la app, verás la pantalla de autenticación
2. Para crear una cuenta, ingresa:
   - Username
   - Email
   - Password (mínimo 6 caracteres)
3. Haz clic en **Sign Up**
4. Para iniciar sesión posteriormente, usa tu email y password

### Publicar una Foto

1. Ve a la pestaña **Today**
2. Toca el área de imagen para seleccionar una foto
3. Elige entre cámara o galería
4. Escribe un caption (máximo 280 caracteres)
5. Haz clic en **Publish**
6. ⚠️ Solo puedes publicar **una vez al día**

### Explorar el Feed

1. Ve a la pestaña **Discover**
2. Desliza hacia abajo para ver más publicaciones
3. Pull-to-refresh para actualizar el feed

### Ver tu Perfil

1. Ve a la pestaña **Profile**
2. Verás tu username y número de posts
3. Tus publicaciones se muestran en un grid
4. Puedes cerrar sesión desde aquí

## 🎨 Diseño Minimalista

La aplicación sigue principios de diseño minimalista:

- Paleta de colores neutros (blanco, negro, grises)
- Tipografía simple y clara
- Sin sombras excesivas ni efectos complejos
- Enfoque en el contenido

## 📂 Estructura del Proyecto

```
lib/
├── config/
│   └── supabase_config.dart    # Configuración de Supabase
├── models/
│   ├── post.dart                # Modelo de publicación
│   └── user_profile.dart        # Modelo de perfil
├── screens/
│   ├── auth_screen.dart         # Login/Registro
│   ├── daily_post_screen.dart   # Publicación diaria
│   ├── discover_screen.dart     # Feed global
│   ├── profile_screen.dart      # Perfil de usuario
│   └── home_screen.dart         # Navegación principal
├── services/
│   ├── auth_service.dart        # Servicio de autenticación
│   ├── post_service.dart        # Servicio de publicaciones
│   └── profile_service.dart     # Servicio de perfiles
├── theme/
│   └── app_theme.dart           # Tema minimalista
├── widgets/
│   ├── loading_indicator.dart   # Indicador de carga
│   └── post_card.dart           # Tarjeta de publicación
└── main.dart                    # Punto de entrada
```

## 🔧 Solución de Problemas

### Error: "Target of URI doesn't exist"

Ejecuta:
```bash
flutter pub get
```

### Error al subir imagen

Verifica que:
1. El bucket `post-images` existe en Supabase Storage
2. El bucket está marcado como público
3. Las credenciales en `supabase_config.dart` son correctas

### No aparecen las publicaciones

1. Verifica que ejecutaste el script SQL completo
2. Revisa que las políticas RLS estén activas
3. Comprueba la consola de Supabase para errores

### Error de autenticación

1. Verifica las credenciales en `supabase_config.dart`
2. Asegúrate de que el email sea válido
3. La contraseña debe tener al menos 6 caracteres

## 📝 Notas Importantes

- **Restricción diaria**: La app verifica la fecha local del dispositivo. Si cambias la fecha del sistema, podrás publicar de nuevo.
- **Imágenes**: Las imágenes se redimensionan automáticamente a 1080x1080 para optimizar el almacenamiento.
- **Captions**: Máximo 280 caracteres por publicación.

## 🚀 Próximas Mejoras (Fuera del MVP)

- Edición de perfil
- Likes y comentarios
- Notificaciones
- Búsqueda de usuarios
- Modo oscuro
- Compartir en otras redes

## 📄 Licencia

Este es un proyecto de demostración MVP.
