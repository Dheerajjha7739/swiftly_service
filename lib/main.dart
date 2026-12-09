import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swiftly_service/firebase_options.dart';
import 'package:swiftly_service/screens/documentupload_screen.dart';
import 'package:swiftly_service/screens/homescreen.dart';
import 'package:swiftly_service/screens/signin_screen.dart';
import 'package:swiftly_service/screens/pending_approval_screen.dart';
import 'package:swiftly_service/screens/signup_screen.dart';
import 'package:swiftly_service/screens/welcome_screen.dart';
import 'package:swiftly_service/theme/theme.dart';
import 'package:swiftly_service/theme/theme_provider.dart';
import 'package:swiftly_service/screens/upload_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SwiftlyServiceProviderApp());
}

class SwiftlyServiceProviderApp extends StatelessWidget {
  const SwiftlyServiceProviderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UploadProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Swiftly Worker',
            theme: lightMode,
            darkTheme: darkMode,
            themeMode: themeProvider.themeMode,
            home: const AuthWrapper(),
            routes: {
              '/home': (context) => const HomeScreen(),
              '/login': (context) => const SignInScreen(),
              '/register': (context) => const SignInScreen(),
              '/documentUpload': (context) => const DocumentUploadScreen(serviceType: 'default'),
              '/pendingApproval': (context) => const PendingApprovalScreen(),
            },
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (snapshot.hasData) {
          return const HomeScreen();
        }
        return const WelcomeScreen();
      },
    );
  }
}
