/// Platform-agnostic interface for device information
///
/// This service provides persistent device identification across app restarts.
/// The device_id is critical for event sourcing and sync tracking.
abstract class DeviceInfoService {
  /// Get or create a unique, persistent device identifier
  ///
  /// This ID:
  /// - Persists across app restarts
  /// - Is unique per device installation
  /// - Is used in event envelopes for traceability
  /// - Helps with conflict resolution in offline-first scenarios
  Future<String> getDeviceId();

  /// Get device platform name (iOS, Android, Web, macOS, Windows)
  String getPlatformName();

  /// Get device model/version information
  Future<String> getDeviceModel();

  /// Check if device is running in debug mode
  bool isDebugMode();
}
