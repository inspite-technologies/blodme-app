import 'package:bloodme/providers/auth_provider.dart';
import 'package:bloodme/widgets/custom_button.dart';
import 'package:bloodme/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../providers/fcm_provider.dart';
import '../../utils/app_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  String _selectedUserType = 'Person';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> requestNotificationPermission() async {
    NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print("Permission: ${settings.authorizationStatus}");
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Call the appropriate login method based on user type
    final bool success;
    if (_selectedUserType == 'Organization') {
      success = await authProvider.loginOrganization(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } else {
      success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
        userType: _selectedUserType,
      );
    }

    if (!mounted) return;

    if (success) {
      // 🔥 NEW PART — Fetch full user data (name, blood group, phone…)
      // Removed redundant checkAuthStatus() as login() already handles user fetching
      // await authProvider.checkAuthStatus();

      // 🔔 Request notification permission after successful login
      await requestNotificationPermission();

      // 🔥 Save FCM token to backend
      try {
        if (mounted) {
          final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
          await fcmProvider.init();
          print('LoginScreen: FCM token saved successfully');
        }
      } catch (e) {
        print('LoginScreen: Error saving FCM token: $e');
        // Don't block login if FCM token save fails
      }

      if (!mounted) return;

      try {
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: theme.colorScheme.onPrimary),
                const SizedBox(width: 12),
                Text(
                  'Login Successful!',
                  style: TextStyle(color: theme.colorScheme.onPrimary),
                ),
              ],
            ),
            backgroundColor: theme.colorScheme.secondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } catch (e) {
        print('LoginScreen: Error showing snackbar: $e');
      }

      // 🔥 Navigate AFTER loading profile
      if (!mounted) return;
      if (_selectedUserType == 'Person') {
        Navigator.pushReplacementNamed(context, '/person-home');
      } else {
        Navigator.pushReplacementNamed(context, '/org-home');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onError),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  authProvider.error ?? 'Login failed. Please try again.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Theme.of(context).colorScheme.onError),
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 900;
    final isDesktop = size.width >= 900;

    final horizontalPadding = isDesktop ? size.width * 0.25 : (isTablet ? 80.0 : 24.0);
    final verticalPadding = isSmallScreen ? 24.0 : 40.0;

    final logoSize = isSmallScreen ? 48.0 : (isTablet ? 56.0 : 64.0);

    final spacing = isSmallScreen ? 20.0 : (isTablet ? 24.0 : 28.0);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 500 : (isTablet ? 450 : double.infinity),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 20.0 : 24.0),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.bloodtype_rounded,
                            size: logoSize,
                            color: AppColors.white,
                          ),
                        ),
                        SizedBox(height: spacing),
                        Text(
                          'Welcome Back!',
                          style: AppTextStyles.h1(context),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sign in to continue',
                          style: AppTextStyles.body2(context),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing),

                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: theme.dividerColor.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedUserType = 'Person'),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: isSmallScreen ? 12 : 14,
                                  horizontal: isSmallScreen ? 12 : 16,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedUserType == 'Person'
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: _selectedUserType == 'Person'
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary.withOpacity(0.2),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    'Person',
                                    style: AppTextStyles.body1(context).copyWith(
                                      color: _selectedUserType == 'Person'
                                          ? AppColors.white
                                          : AppColors.textDark,
                                      fontWeight: _selectedUserType == 'Person'
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedUserType = 'Organization'),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: isSmallScreen ? 12 : 14,
                                  horizontal: isSmallScreen ? 12 : 16,
                                ),
                                decoration: BoxDecoration(
                                  color: _selectedUserType == 'Organization'
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: _selectedUserType == 'Organization'
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary.withOpacity(0.2),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    'Organization',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: _selectedUserType == 'Organization'
                                          ? colorScheme.onPrimary
                                          : textTheme.bodyLarge?.color,
                                      fontWeight: _selectedUserType == 'Organization'
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: isSmallScreen ? 14 : 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: spacing + 8),

                    BloodMeTextField(
                      label: 'Email',
                      hint: 'Enter your email',
                      prefixIcon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: spacing),

                    BloodMeTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      prefixIcon: Icons.lock_outlined,
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/forgot-password');
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        ),
                        child: Text(
                          'Forgot Password?',
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            fontSize: isSmallScreen ? 13 : 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 20),

                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return BloodMeButton(
                          text: 'Login',
                          onPressed: _handleLogin,
                          isLoading: authProvider.isLoading,
                        );
                      },
                    ),

                    SizedBox(height: spacing),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isSmallScreen ? 13 : 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            if (_selectedUserType == 'Person') {
                              Navigator.pushNamed(context, '/register-person');
                            } else {
                              Navigator.pushNamed(context, '/register-org');
                            }
                          },
                          child: Text(
                            'Sign Up',
                            style: TextStyle(
                              color: const Color(0xFFD32F2F),
                              fontSize: isSmallScreen ? 13 : 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

