import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/providers/chat_provider.dart';
import 'package:messsge/providers/user_provider.dart';
import 'package:messsge/core/theme/app_theme.dart';
import 'package:messsge/auth/phone_auth_screen.dart';
import 'package:messsge/screens/chat_list/chat_list_screen.dart';
import 'package:messsge/widgets/loading_indicator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Messsge',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Show loading while checking auth state
        if (authProvider.firebaseUser == null && authProvider.isLoading) {
          return const Scaffold(body: LoadingIndicator(message: 'Loading...'));
        }

        // Show login screen if not authenticated
        if (!authProvider.isAuthenticated) {
          return const PhoneAuthScreen();
        }

        // Show loading while user profile is being fetched
        if (authProvider.userModel == null) {
          return const Scaffold(
            body: LoadingIndicator(message: 'Loading profile...'),
          );
        }

        // Show chat list if authenticated and profile exists
        return const ChatListScreen();
      },
    );
  }
}
