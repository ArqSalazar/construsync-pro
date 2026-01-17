import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'core/platform/device_info_service_impl.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize configuration from FLAVOR environment variable
  final config = AppConfig.fromEnvironment();

  // Initialize device info service and get device_id
  final deviceInfoService = DeviceInfoServiceImpl();
  final deviceId = await deviceInfoService.getDeviceId();

  debugPrint('=================================');
  debugPrint('ConstrusyncPro Initializing...');
  debugPrint('Environment: ${config.environment}');
  debugPrint('App Name: ${config.appName}');
  debugPrint('Device ID: $deviceId');
  debugPrint('Platform: ${deviceInfoService.getPlatformName()}');
  debugPrint('Debug Mode: ${deviceInfoService.isDebugMode()}');
  debugPrint('=================================');

  // TODO Phase 2: Initialize Supabase
  // await Supabase.initialize(
  //   url: config.supabaseUrl,
  //   anonKey: config.supabaseAnonKey,
  // );

  // TODO Phase 4: Initialize local database
  // final db = AppDatabase();

  // TODO Phase 3: Set up dependency injection
  // await configureDependencies();

  runApp(ConstrusyncProApp(config: config));
}

class ConstrusyncProApp extends StatelessWidget {
  final AppConfig config;

  const ConstrusyncProApp({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.isDevelopment,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
