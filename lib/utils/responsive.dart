import 'package:flutter/material.dart';

/// Responsive utility class for adaptive layouts
class Responsive {
  /// Get screen width
  static double screenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height
  static double screenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get safe area padding
  static EdgeInsets safeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Check if mobile (width < 600)
  static bool isMobile(BuildContext context) {
    return screenWidth(context) < 600;
  }

  /// Check if tablet (600 <= width < 1200)
  static bool isTablet(BuildContext context) {
    final width = screenWidth(context);
    return width >= 600 && width < 1200;
  }

  /// Check if desktop (width >= 1200)
  static bool isDesktop(BuildContext context) {
    return screenWidth(context) >= 1200;
  }

  /// Responsive value based on screen size
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }

  /// Responsive padding (scales with screen size)
  static double padding(BuildContext context, double base) {
    final width = screenWidth(context);
    if (width >= 1200) return base * 1.5; // Desktop
    if (width >= 600) return base * 1.2; // Tablet
    return base; // Mobile
  }

  /// Responsive font size
  static double fontSize(BuildContext context, double base) {
    final width = screenWidth(context);
    if (width >= 1200) return base * 1.1; // Desktop
    if (width >= 600) return base * 1.05; // Tablet
    return base; // Mobile
  }

  /// Responsive icon size
  static double iconSize(BuildContext context, double base) {
    final width = screenWidth(context);
    if (width >= 1200) return base * 1.2; // Desktop
    if (width >= 600) return base * 1.1; // Tablet
    return base; // Mobile
  }

  /// Responsive horizontal padding
  static EdgeInsets horizontalPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: value(
        context,
        mobile: 16.0,
        tablet: 32.0,
        desktop: 64.0,
      ),
    );
  }

  /// Responsive vertical padding
  static EdgeInsets verticalPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      vertical: value(
        context,
        mobile: 16.0,
        tablet: 24.0,
        desktop: 32.0,
      ),
    );
  }

  /// Safe area with responsive padding
  static Widget safeScaffold({
    required BuildContext context,
    PreferredSizeWidget? appBar,
    required Widget body,
    Widget? floatingActionButton,
    Widget? bottomNavigationBar,
    Color? backgroundColor,
  }) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: body,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }

  /// Responsive container with max width
  static Widget centeredContainer({
    required BuildContext context,
    required Widget child,
    double? maxWidth,
  }) {
    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? value(
            context,
            mobile: double.infinity,
            tablet: 600,
            desktop: 800,
          ),
        ),
        child: child,
      ),
    );
  }

  /// Responsive button padding
  static EdgeInsets buttonPadding(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: value(context, mobile: 24, tablet: 32, desktop: 40),
      vertical: value(context, mobile: 14, tablet: 16, desktop: 18),
    );
  }

  /// Responsive button font size
  static double buttonFontSize(BuildContext context) {
    return value(context, mobile: 16, tablet: 17, desktop: 18);
  }

  /// Safe bottom padding (for buttons)
  static double safeBottomPadding(BuildContext context) {
    final padding = MediaQuery.of(context).padding.bottom;
    return padding > 0 ? padding + 16 : 16;
  }

  /// Responsive grid columns
  static int gridColumns(BuildContext context) {
    return value(context, mobile: 2, tablet: 3, desktop: 4);
  }

  /// Responsive gap/spacing
  static double gap(BuildContext context, double base) {
    return value(
      context,
      mobile: base,
      tablet: base * 1.2,
      desktop: base * 1.5,
    );
  }
}
