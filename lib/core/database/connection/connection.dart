// ================================================
// Conditional Export for Database Connection
// Exports native.dart for native platforms (iOS/Android/macOS/Windows)
// Exports web.dart for web platform
// ================================================

export 'native.dart' if (dart.library.html) 'web.dart';
