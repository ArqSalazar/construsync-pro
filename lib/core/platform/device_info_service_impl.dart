import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'interfaces/device_info_service.dart';

/// Implementation of DeviceInfoService with persistent storage
///
/// Uses SharedPreferences for native platforms and LocalStorage for web
/// to ensure device_id persists across app restarts.
class DeviceInfoServiceImpl implements DeviceInfoService {
  static const String _deviceIdKey = 'construsync_device_id';
  static const _uuid = Uuid();

  String? _cachedDeviceId;

  @override
  Future<String> getDeviceId() async {
    // Return cached value if available
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    // Try to retrieve from storage
    final prefs = await SharedPreferences.getInstance();
    String? storedId = prefs.getString(_deviceIdKey);

    // Generate new ID if not found
    if (storedId == null || storedId.isEmpty) {
      storedId = _uuid.v4();
      await prefs.setString(_deviceIdKey, storedId);
    }

    _cachedDeviceId = storedId;
    return storedId;
  }

  @override
  String getPlatformName() {
    if (kIsWeb) {
      return 'Web';
    }

    if (Platform.isIOS) {
      return 'iOS';
    } else if (Platform.isAndroid) {
      return 'Android';
    } else if (Platform.isMacOS) {
      return 'macOS';
    } else if (Platform.isWindows) {
      return 'Windows';
    } else if (Platform.isLinux) {
      return 'Linux';
    }

    return 'Unknown';
  }

  @override
  Future<String> getDeviceModel() async {
    // For now, return platform name
    // TODO: Use device_info_plus package for detailed info
    return getPlatformName();
  }

  @override
  bool isDebugMode() {
    return kDebugMode;
  }
}
