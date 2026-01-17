/// Application configuration with environment support
class AppConfig {
  final String environment;
  final String appName;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final bool debugMode;

  const AppConfig({
    required this.environment,
    required this.appName,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.debugMode,
  });

  /// Factory constructor for development environment
  factory AppConfig.development() {
    return AppConfig(
      environment: 'dev',
      appName: 'ConstrusyncPro DEV',
      supabaseUrl: const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://placeholder-dev.supabase.co',
      ),
      supabaseAnonKey: const String.fromEnvironment(
        'SUPABASE_ANON_KEY',
        defaultValue:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.placeholder-dev-key',
      ),
      debugMode: true,
    );
  }

  /// Factory constructor for staging environment
  factory AppConfig.staging() {
    return AppConfig(
      environment: 'staging',
      appName: 'ConstrusyncPro STAGING',
      supabaseUrl: const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://placeholder-staging.supabase.co',
      ),
      supabaseAnonKey: const String.fromEnvironment(
        'SUPABASE_ANON_KEY',
        defaultValue:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.placeholder-staging-key',
      ),
      debugMode: true,
    );
  }

  /// Factory constructor for production environment
  factory AppConfig.production() {
    return AppConfig(
      environment: 'prod',
      appName: 'ConstrusyncPro',
      supabaseUrl: const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://placeholder-prod.supabase.co',
      ),
      supabaseAnonKey: const String.fromEnvironment(
        'SUPABASE_ANON_KEY',
        defaultValue:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.placeholder-prod-key',
      ),
      debugMode: false,
    );
  }

  /// Get config based on FLAVOR environment variable
  factory AppConfig.fromEnvironment() {
    const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');

    switch (flavor) {
      case 'prod':
      case 'production':
        return AppConfig.production();
      case 'staging':
        return AppConfig.staging();
      case 'dev':
      case 'development':
      default:
        return AppConfig.development();
    }
  }

  bool get isDevelopment => environment == 'dev';
  bool get isStaging => environment == 'staging';
  bool get isProduction => environment == 'prod';

  /// Check if using placeholder credentials (not configured yet)
  bool get isUsingPlaceholders =>
      supabaseUrl.contains('placeholder') ||
      supabaseAnonKey.contains('placeholder');
}
