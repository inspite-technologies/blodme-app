import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Services
import 'services/storage_service.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/requests_provider.dart';
import 'providers/fcm_provider.dart';

// Config
import 'config/theme.dart';
import 'route/app_routers.dart';

// Screens
import 'screens/splash_screen.dart' as splash;
import 'screens/auth/login_screen.dart' as auth_screens;
import 'screens/auth/person_register_screen.dart' as auth_screens;
import 'screens/auth/forgot_password_screen.dart' as auth_screens;
import 'screens/auth/reset_password_screen.dart' as auth_screens;
import 'screens/auth/org_register_screen.dart' as auth_screens;
import 'screens/auth/otp_verification_screen.dart' as auth_screens;
import 'screens/user/person_home_screen.dart';
import 'screens/organization/org_home_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/organization/add_donars_screen.dart';
import 'screens/organization/org_donors_list_screen.dart';
import 'screens/donor_response_screen.dart';
import 'screens/donation_confirmation_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// 🔥 Required background handler
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('╔════════════════════════════════════════╗');
  print('║   BACKGROUND NOTIFICATION RECEIVED     ║');
  print('╚════════════════════════════════════════╝');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Data: ${message.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await StorageService.init();

  // Setup background messaging
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final FCMProvider fcmProvider;
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    fcmProvider = FCMProvider();
    fcmProvider.init(); // Initialize FCM once
    _initDeepLinkListener();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinkListener() async {
    _appLinks = AppLinks();

    // Handle Cold Start (App was terminated)
    try {
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        print('Main: Cold start deep link received: $initialUri');
        // We delay slightly to ensure the navigator is ready if needed, 
        // though usually onGenerateRoute catches intent based launches.
        // But AppLinks is reliable.
        WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleDeepLink(initialUri);
        });
      }
    } catch (e) {
      print('Main: Error getting initial app link: $e');
    }

    // Handle Warm Start (Background/Foreground)
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
           print('Main: Stream deep link received: $uri');
           _handleDeepLink(uri);
        }
      },
      onError: (err) {
        print('Main: Deep link stream error: $err');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    print('Main: Processing deep link: $uri');
    
    // Check for "bloodme://join-org?org_id=..." or "join-org?orgId=..."
    // Normalizing parameters: "org_id" vs "orgId"
    String? orgId = uri.queryParameters['org_id'] ?? uri.queryParameters['orgId'];
    
    // Check for "bloodme://join-org?org_id=..." or "bloodme://register?org_id=..."
    bool isJoinOrg = uri.host == 'join-org' || uri.path.contains('join-org') || 
                     uri.host == 'register' || uri.path.contains('register');
    
    // Password Reset: "bloodme://reset-password?token=..."
    bool isResetPassword = uri.host == 'reset-password' || uri.path.contains('reset-password');

    if (isJoinOrg && orgId != null) {
      print('Main: Navigating to RegisterScreen with orgId: $orgId');
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => auth_screens.RegisterScreen(orgId: orgId),
        ),
      );
    } else if (isResetPassword) {
      final token = uri.queryParameters['token'];
      if (token != null) {
         print('Main: Navigating to ResetPasswordScreen');
         navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => auth_screens.ResetPasswordScreen(token: token),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RequestsProvider()),
        ChangeNotifierProvider.value(value: fcmProvider), // Use .value for existing instance
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Blood Donation',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // Initial Screen
        home: const splash.SplashScreen(),

        routes: {
          loginRoute: (context) => const auth_screens.LoginScreen(),
          registerRoute: (context) => const auth_screens.RegisterScreen(),
          registerPersonRoute: (ctx) => const auth_screens.RegisterScreen(),
          registerOrgRoute: (ctx) => const auth_screens.OrganizationRegisterScreen(),
          otpVerifyRoute: (ctx) {
            final email = ModalRoute.of(ctx)!.settings.arguments as String;
            return auth_screens.OtpVerificationScreen(email: email);
          },
          '/forgot-password': (context) =>
              const auth_screens.ForgotPasswordScreen(),
          '/reset-password': (ctx) {
            final token = ModalRoute.of(ctx)!.settings.arguments as String;
            return auth_screens.ResetPasswordScreen(token: token);
          },

          // Home Screens
          '/person-home': (context) => const PersonHomeScreen(),
          '/org-home': (context) => const OrganizationHomeScreen(),

          // Organization Screens
          organizationRoute: (context) => const OrganizationHomeScreen(),
          adddonarRoute: (context) => const AddDonorScreen(),
          orgDonorsListRoute: (context) => const OrgDonorsListScreen(),

          // Notifications
          notificationRoute: (context) => const NotificationsScreen(),

          // Donor Response (when notification is tapped)
          donorResponseRoute: (context) {
            final donorData =
                ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return DonorResponseScreen(donorData: donorData);
          },

          // Placeholder for request details navigation
          '/request-details': (context) =>
              const Scaffold(body: Center(child: Text('Request Details'))),
        },
        onGenerateRoute: (settings) {
          // Handle deep links
          if (settings.name != null) {
            final uri = Uri.parse(settings.name!);
            
            // Handle password reset deep link: bloodme://reset-password?token=xxx
            if (uri.path == '/reset-password' || settings.name!.startsWith('bloodme://reset-password')) {
              final token = uri.queryParameters['token'];
              if (token != null && token.isNotEmpty) {
                print('Main: Deep link received for reset-password with token');
                return MaterialPageRoute(
                  builder: (context) => auth_screens.ResetPasswordScreen(token: token),
                );
              }
            }
            
            // Handle /join-org?orgId=...
            if (uri.path == '/join-org' || settings.name!.startsWith('bloodme://join-org')) {
              final orgId = uri.queryParameters['orgId'];
              print('Main: Deep link received for join-org with ID: $orgId');
              return MaterialPageRoute(
                builder: (context) => auth_screens.RegisterScreen(orgId: orgId),
              );
            }
          }
          return null;
        },
      ),
    );
  }
}
