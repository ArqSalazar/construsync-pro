# ConstrusyncPro - Flutter Dependencies Setup

## Step 1: Verify Platform Support

Before proceeding, ensure all platforms are enabled:

```bash
# Navigate to project directory
cd /Users/arq.salazar/BSALAZAR_SYNC/AntiGravity/Consrtusync

# Enable all platforms
flutter config --enable-web
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop

# Verify enabled platforms
flutter devices

# Expected output should show simulators/emulators for:
# - iOS (iPhone/iPad Simulator)
# - Android (Android Emulator)
# - macOS (macOS)
# - Chrome (Web)
# - Windows (if on Windows machine)

# Create platform folders if they don't exist
flutter create --platforms=ios,android,web,macos,windows .
```

## Step 2: Core Dependencies

```bash
# ================================================
# DATABASE (Drift + SQLite)
# ================================================

# Drift core
flutter pub add drift drift_flutter

# SQLite native support (iOS/Android/macOS/Windows)
flutter pub add sqlite3_flutter_libs

# SQLite WASM support (Web)
flutter pub add sqlite3_web

# Drift code generation
flutter pub add --dev drift_dev build_runner

# ================================================
# BACKEND (Supabase)
# ================================================

flutter pub add supabase_flutter

# ================================================
# STATE MANAGEMENT (BLoC Pattern)
# ================================================

flutter pub add flutter_bloc
flutter pub add equatable

# ================================================
# CODE GENERATION (Freezed + JSON)
# ================================================

# Freezed for immutable classes and unions
flutter pub add freezed_annotation
flutter pub add --dev freezed

# JSON serialization
flutter pub add json_annotation
flutter pub add --dev json_serializable

# ================================================
# UTILITIES
# ================================================

# UUID generation
flutter pub add uuid

# Crypto (for file hashing)
flutter pub add crypto

# Connectivity detection
flutter pub add connectivity_plus

# Path provider (native platforms only - use conditionally)
flutter pub add path_provider

# Path manipulation
flutter pub add path

# HTTP client (for file uploads)
flutter pub add http

# ================================================
# ROUTING
# ================================================

flutter pub add go_router

# ================================================
# DEPENDENCY INJECTION
# ================================================

flutter pub add get_it
flutter pub add injectable
flutter pub add --dev injectable_generator

# ================================================
# UI/UX UTILITIES
# ================================================

# Cached network images
flutter pub add cached_network_image

# Image picker (camera/gallery)
flutter pub add image_picker

# File picker
flutter pub add file_picker

# Intl (internationalization & formatting)
flutter pub add intl

# ================================================
# TESTING
# ================================================

flutter pub add --dev mockito
flutter pub add --dev bloc_test

# ================================================
# LINTING
# ================================================

flutter pub add --dev flutter_lints
```

## Step 3: Run Code Generation

After adding dependencies, run code generation for Drift, Freezed, and Injectable:

```bash
# Generate Drift database code + Freezed unions + JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs

# For continuous generation during development:
# flutter pub run build_runner watch --delete-conflicting-outputs
```

## Step 4: Verify Installation

```bash
# Get dependencies
flutter pub get

# Verify no dependency conflicts
flutter pub outdated

# Run analyzer
flutter analyze

# Try a clean build (choose a platform)
flutter build apk --debug           # Android
flutter build ios --debug --no-codesign  # iOS
flutter build macos --debug         # macOS
flutter build web --debug           # Web
```

## Step 5: Platform-Specific Setup

### iOS/macOS
Ensure minimum deployment targets in platform-specific files:

**ios/Podfile:**
```ruby
platform :ios, '12.0'  # Minimum iOS 12
```

**macos/Podfile:**
```ruby
platform :osx, '10.14'  # Minimum macOS 10.14
```

### Android
Ensure minimum SDK version in `android/app/build.gradle`:

```gradle
android {
    defaultConfig {
        minSdkVersion 21  # Minimum Android 5.0
        targetSdkVersion 33
    }
}
```

### Web
Copy SQLite WASM files to web folder:

```bash
# Download sqlite3.wasm and drift_worker.js
# Place in web/ directory

# These files are provided by the sqlite3_web package
# You may need to manually copy them from:
# flutter pub cache (check package documentation)
```

For Web, add to `web/index.html` before closing `</body>`:

```html
<script src="sqlite3.wasm" defer></script>
<script src="drift_worker.js" defer></script>
```

### Windows
For Windows, ensure you have the Visual Studio Build Tools installed.

## Step 6: pubspec.yaml Final Check

Your `pubspec.yaml` should look like this (partial):

```yaml
name: construsync_pro
description: Offline-first construction management platform
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # Database
  drift: ^2.14.0
  drift_flutter: ^0.1.0
  sqlite3_flutter_libs: ^0.5.0
  sqlite3_web: ^0.1.0
  path_provider: ^2.1.0
  path: ^1.8.3
  
  # Backend
  supabase_flutter: ^2.0.0
  
  # State Management
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Code Generation
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  
  # Routing
  go_router: ^12.0.0
  
  # Dependency Injection
  get_it: ^7.6.4
  injectable: ^2.3.2
  
  # Utilities
  uuid: ^4.2.0
  crypto: ^3.0.3
  connectivity_plus: ^5.0.2
  http: ^1.1.0
  
  # UI
  cached_network_image: ^3.3.0
  image_picker: ^1.0.4
  file_picker: ^6.1.1
  intl: ^0.18.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  
  # Code Generation
  build_runner: ^2.4.6
  drift_dev: ^2.14.0
  freezed: ^2.4.5
  json_serializable: ^6.7.1
  injectable_generator: ^2.4.1
  
  # Testing
  mockito: ^5.4.3
  bloc_test: ^9.1.5

flutter:
  uses-material-design: true
  
  # Add assets if needed
  # assets:
  #   - assets/images/
  #   - assets/icons/
```

## Step 7: Initialize Git (if not already)

```bash
git init
git add .
git commit -m "Initial project setup with multiplatform support"
```

## Common Issues & Solutions

### Issue 1: "dart:io not found" on Web

**Solution:** Use conditional exports in `lib/core/database/connection/connection.dart`:
```dart
export 'native.dart' if (dart.library.html) 'web.dart';
```

### Issue 2: Build runner conflicts

**Solution:** Delete generated files and rebuild:
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue 3: Platform not enabled

**Solution:** Re-enable platforms:
```bash
flutter create --platforms=ios,android,web,macos,windows .
```

### Issue 4: Supabase initialization on Web

**Solution:** Ensure proper CORS configuration in Supabase project settings.

## Next Steps

1. Run `flutter pub get`
2. Run `flutter pub run build_runner build --delete-conflicting-outputs`
3. Create core database connection files (next section)
4. Initialize dependency injection
5. Verify builds on all platforms
