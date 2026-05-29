import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_menu_screen.dart';
import 'screens/admin_dashboard_screen.dart';
// ✅ ELIMINADA: import 'screens/test_permissions.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '☕ Cafetería',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.adminTheme,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeMenuScreen(),
        '/admin': (_) => const AdminDashboardScreen(),
        // ✅ ELIMINADA: '/test_permissions': (_) => TestPermissionsScreen(),
      },
    );
  }
}