import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_wrapper.dart';
import 'screens/customer_home.dart';
import 'screens/owner_home.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file.
  await dotenv.load(fileName: '.env');

  runApp(const DoughMateApp());
}

class DoughMateApp extends StatelessWidget {
  const DoughMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppConstants.splash,
      routes: {
        AppConstants.splash: (context) => const SplashScreen(),
        AppConstants.authWrapper: (context) => const AuthWrapper(),
        AppConstants.login: (context) => const LoginScreen(),
        AppConstants.register: (context) => const RegisterScreen(),
        AppConstants.customerHome: (context) => const CustomerHomeScreen(),
        AppConstants.ownerHome: (context) => const OwnerHomeScreen(),
      },
    );
  }
}
