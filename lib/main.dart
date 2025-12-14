import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/job_provider.dart';
import 'core/theme/theme.dart';
import 'features/splash/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'core/services/notification_service.dart';
import 'core/globals.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
    await Firebase.initializeApp();
    await NotificationService().initialize();
  } catch (e) {
    debugPrint("Firebase Initialization Failed: $e");
    debugPrint(
      "HINT: Ensure 'google-services.json' is present in 'android/app/' and is valid.",
    );
  }

  runApp(const Deliver4MeApp());
}

class Deliver4MeApp extends StatelessWidget {
  const Deliver4MeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Deliver4Me',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}
