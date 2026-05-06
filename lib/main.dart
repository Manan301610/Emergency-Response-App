
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/incident_model.dart';
import 'models/admin_model.dart';
import 'providers/incident_provider.dart';
import 'providers/admin_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(IncidentAdapter());
  Hive.registerAdapter(AdminUserAdapter());

  await Hive.openBox<Incident>('incidents');
  await Hive.openBox<AdminUser>('admins');

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const SmartEmergencyApp());
}

class SmartEmergencyApp extends StatelessWidget {
  const SmartEmergencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<IncidentProvider>(
          create: (_) => IncidentProvider()..init(),
        ),
        ChangeNotifierProvider<AdminProvider>(
          create: (_) => AdminProvider()..init(),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Emergency Response',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
