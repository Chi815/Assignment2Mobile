import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/config/app_config.dart';
import 'core/services/supabase_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/fcm_service.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/cart_provider.dart';
import 'core/constants/app_constants.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_wrapper.dart';
import 'screens/customer_home.dart';
import 'screens/customer_profile.dart';
import 'screens/product_detail.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/my_orders.dart';
import 'screens/notifications_screen.dart';
import 'screens/owner_home.dart';
import 'screens/owner_order_management.dart';
import 'screens/stock_management.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuration is loaded from AppConfig constants (works on all platforms incl. web).
  // No asset file loading required.

  // Initialize Firebase.
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: AppConfig.firebaseApiKey,
      authDomain: AppConfig.firebaseAuthDomain,
      projectId: AppConfig.firebaseProjectId,
      storageBucket: AppConfig.firebaseStorageBucket,
      messagingSenderId: AppConfig.firebaseMessagingSenderId,
      appId: AppConfig.firebaseAppId,
      measurementId: AppConfig.firebaseMeasurementId,
    ),
  );

  // Initialize Supabase client.
  await SupabaseService().initialize();

  // Initialize Supabase Storage buckets.
  await StorageService().initializeBuckets();

  // Set up FCM background message handler (top-level, isolated).
  FirebaseMessaging.onBackgroundMessage(FcmService.backgroundHandler);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const DoughMateApp(),
    ),
  );
}

class DoughMateApp extends StatelessWidget {
  const DoughMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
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
        AppConstants.customerProfile: (context) => const CustomerProfileScreen(),
        AppConstants.productDetail: (context) => const ProductDetailScreen(),
        AppConstants.cart: (context) => const CartScreen(),
        AppConstants.checkout: (context) => const CheckoutScreen(),
        AppConstants.myOrders: (context) => const MyOrdersScreen(),
        AppConstants.orderManagement: (context) => const OwnerOrderManagement(),
        AppConstants.stockManagement: (context) => const StockManagementScreen(),
        AppConstants.ownerProfile: (context) => const OwnerProfilePage(),
        AppConstants.notifications: (context) => const NotificationsScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle product detail with arguments
        if (settings.name == AppConstants.productDetail) {
          return MaterialPageRoute(
            builder: (context) => const ProductDetailScreen(),
            settings: settings,
          );
        }
        return null;
      },
    );
  }
}
