import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Firebase CLI generated file
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/buyer_home.dart';
import 'screens/seller_home.dart';
import 'screens/admin_home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase (make sure this finishes before runApp)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Initialize AuthService once
  final authService = AuthService();

  runApp(MyApp(authService: authService));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  const MyApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService),
        ),
      ],
      child: MaterialApp(
        title: 'My App',
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        home: const EntryPoint(),
      ),
    );
  }
}

class EntryPoint extends StatelessWidget {
  const EntryPoint({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // ✅ Safe loading handling
        if (auth.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ Navigate based on login and role
        if (auth.isLoggedIn) {
          switch (auth.getRole()) {
            case "ADMIN":
              return const AdminHome();
            case "SELLER":
              return const SellerHome();
            case "BUYER":
              return const BuyerHome();
            default:
              return const BuyerHome();
          }
        }

        // ✅ Not logged in → show login screen
        return const LoginScreen();
      },
    );
  }
}
