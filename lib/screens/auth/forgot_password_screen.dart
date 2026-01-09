import 'package:bloodme/widgets/custom_button.dart';
import 'package:bloodme/widgets/custom_textfield.dart';
import 'package:bloodme/services/api_service.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = ApiService();
      final response = await apiService.forgotPassword(_emailController.text.trim());

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Theme.of(context).colorScheme.onPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  response['message'] ?? 'Password reset link sent to your email!',
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 4),
        ),
      );

      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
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
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;
    final isMediumScreen = size.width >= 600 && size.width < 900;
    final isLargeScreen = size.width >= 900;

    // Responsive padding
    final horizontalPadding = isLargeScreen ? 48.0 : (isMediumScreen ? 32.0 : 24.0);
    final verticalPadding = isLargeScreen ? 32.0 : 24.0;

    // Responsive spacing
    final logoSize = isLargeScreen ? 80.0 : (isMediumScreen ? 70.0 : 60.0);
    final logoBottomSpacing = isLargeScreen ? 32.0 : (isMediumScreen ? 28.0 : 24.0);
    final titleBottomSpacing = isLargeScreen ? 16.0 : 12.0;
    final subtitleBottomSpacing = isLargeScreen ? 56.0 : 48.0;
    final fieldBottomSpacing = isLargeScreen ? 32.0 : 24.0;
    final buttonBottomSpacing = isLargeScreen ? 32.0 : 24.0;

    // Max width for content on large screens
    final maxWidth = isLargeScreen ? 500.0 : (isMediumScreen ? 450.0 : double.infinity);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo
                      Center(
                        child: Container(
                          padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                          decoration: BoxDecoration(
                            gradient: theme.brightness == Brightness.light
                                ? const LinearGradient(
                                    colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : const LinearGradient(
                                    colors: [Color(0xFFB71C1C), Color(0xFF7F0000)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.lock_reset,
                            size: logoSize,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                      
                      SizedBox(height: logoBottomSpacing),
                      
                      // Title
                      Text(
                        'Forgot Password?',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontSize: isLargeScreen ? 28 : (isMediumScreen ? 26 : null),
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      
                      SizedBox(height: titleBottomSpacing),
                      
                      // Subtitle
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 0 : 16,
                        ),
                        child: Text(
                          'Don\'t worry! Enter your email and we\'ll send you a link to reset your password.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            fontSize: isLargeScreen ? 16 : (isMediumScreen ? 15 : null),
                            color: theme.hintColor,
                            height: 1.5,
                          ),
                        ),
                      ),
                      
                      SizedBox(height: subtitleBottomSpacing),
                      
                      // Email Field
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
                      
                      SizedBox(height: fieldBottomSpacing),
                      
                      // Reset Password Button
                      BloodMeButton(
                        text: 'Send Reset Link',
                        onPressed: _handleResetPassword,
                        isLoading: _isLoading,
                      ),
                      
                      SizedBox(height: buttonBottomSpacing),
                      
                      // Back to Login Link
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Remember your password? ',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: isLargeScreen ? 15 : null,
                              color: theme.hintColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              'Login',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: isLargeScreen ? 15 : null,
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}