import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/auth_provider.dart';
import '../route/app_routers.dart';
import '../utils/app_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
   requestNotificationPermission();
   getDeviceToken();
   listenToForegroundMessages();
  }
  void listenToForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Foreground Message: ${message.notification?.title}");

      // optional - show local notification here
    });
  }
   void requestNotificationPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print('Permission: ${settings.authorizationStatus}');
}

 void getDeviceToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $token");

    /// Save this token to your MongoDB via your API
  }

  void listenNotifications() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Message received: ${message.notification?.title}");
    });
  }

  Future<void> _initializeApp() async {
    try {
      // Show splash for at least 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted) return;

      // Check authentication status
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.checkAuthStatus();
      
      if (!mounted) return;

      // Navigate based on authentication and user type
      if (authProvider.isAuthenticated && authProvider.user != null) {
        final user = authProvider.user!;
        
        print('SplashScreen: User authenticated');
        print('SplashScreen: User type: ${user.type}');
        print('SplashScreen: User name: ${user.name}');
        
        // Navigate to appropriate home screen based on user type
        if (user.type == 'organization' || user.isOrganization) {
          print('SplashScreen: Navigating to organization home');
          Navigator.pushReplacementNamed(context, '/org-home');
        } else {
          print('SplashScreen: Navigating to person home');
          Navigator.pushReplacementNamed(context, '/person-home');
        }
      } else {
        // Not authenticated, go to login
        print('SplashScreen: User not authenticated, navigating to login');
        Navigator.pushReplacementNamed(context, loginRoute);
      }
    } catch (e) {
      print('SplashScreen: Error during initialization: $e');
      
      if (!mounted) return;
      
      // On error, navigate to login screen
      Navigator.pushReplacementNamed(context, loginRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Your app logo
            Image.asset(
              'assets/images/bloodme.png',
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 30),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: 20),
            // Optional: App name or tagline
            const Text(
              'BloodMe',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}