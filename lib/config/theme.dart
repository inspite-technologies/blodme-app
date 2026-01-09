// lib/config/theme.dart

import 'package:flutter/material.dart';
import '../utils/app_styles.dart';

class AppTheme {
  // ============ COLORS ============
  
  // Primary Colors - Dark Blood Red Theme
  static const Color primaryColor = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color primaryDark = AppColors.primaryDark;
  
  // Secondary Colors - Complementary Deep Tones
  static const Color secondaryColor = Color(0xFF1A237E); // Deep Indigo Blue
  static const Color secondaryLight = Color(0xFF534BAE); // Lighter Indigo
  static const Color secondaryDark = Color(0xFF000051); // Very Dark Indigo
  
  // Status Colors
  static const Color successColor = AppColors.success;
  static const Color warningColor = AppColors.warning;
  static const Color errorColor = AppColors.error; // Assuming AppColors has error
  static const Color infoColor = AppColors.info;
  
  // Background & Surface Colors
  static const Color backgroundColor = AppColors.backgroundLight;
  static const Color surfaceColor = AppColors.white;
  static const Color cardColor = AppColors.white;
  static const Color scaffoldBackgroundColor = AppColors.backgroundLight;
  
  // Text Colors
  static const Color textPrimaryColor = AppColors.textDark;
  static const Color textSecondaryColor = AppColors.textMedium;
  static const Color textHintColor = AppColors.textLight;
  static const Color textDisabledColor = AppColors.textLight;
  
  // Border & Divider Colors
  static const Color dividerColor = Color(0xFFE0E0E0); // Light Gray
  static const Color borderColor = Color(0xFFE0E0E0); // Light Gray
  
  // Blood Type Colors - Dark Blood Theme
  static const Map<String, Color> bloodTypeColors = {
    'A+': Color(0xFF7F0000), // Dark Blood Red
    'A-': Color(0xFF5C0000), // Very Dark Blood Red
    'B+': Color(0xFF1A237E), // Deep Blue
    'B-': Color(0xFF000051), // Very Dark Blue
    'AB+': Color(0xFF4A148C), // Deep Purple
    'AB-': Color(0xFF311B92), // Very Dark Purple
    'O+': Color(0xFF1B5E20), // Deep Green
    'O-': Color(0xFF0D3F14), // Very Dark Green
  };
  
  // Urgency Colors - Dark Blood Theme
  static const Map<String, Color> urgencyColors = {
    'critical': Color(0xFF7F0000), // Dark Blood Red
    'urgent': Color(0xFFE65100), // Deep Orange
    'normal': Color(0xFF1A237E), // Deep Blue
  };
  
  // Gradient Colors - Dark Blood Theme
  static const LinearGradient primaryGradient = AppColors.primaryGradient;
  
  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryColor, secondaryDark],
  );

  // ============ LIGHT THEME ============
  
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    
    // Color Scheme
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      primaryContainer: primaryDark,
      secondary: secondaryColor,
      secondaryContainer: secondaryDark,
      surface: surfaceColor,
      error: errorColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textPrimaryColor,
      onError: Colors.white,
      brightness: Brightness.light,
    ),
    
    // Scaffold
    scaffoldBackgroundColor: scaffoldBackgroundColor,
    
    // Card Theme,
    // cardTheme: CardTheme(
    //   color: cardColor,
    //   elevation: 2,
    //   shape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.circular(12),
    //   ),
    //   margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    // ),
    
    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.5,
      ),
      iconTheme: IconThemeData(
        color: Colors.white,
        size: 24,
      ),
      actionsIconTheme: IconThemeData(
        color: Colors.white,
        size: 24,
      ),
    ),
    
    // Card
    // cardTheme: CardTheme(
    //   elevation: 2,
    //   shape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.circular(12),
    //   ),
    //   color: surfaceColor,
    //   margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    // ),
    
    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        minimumSize: const Size(88, 48),
      ),
    ),
    
    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: const BorderSide(color: primaryColor, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        minimumSize: const Size(88, 48),
      ),
    ),
    
    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    
    // Input Decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      
      // Border styles
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor.withOpacity(0.5), width: 1.5),
      ),
      
      // Icon theme
      prefixIconColor: textSecondaryColor,
      suffixIconColor: textSecondaryColor,
      
      // Label style
      labelStyle: const TextStyle(
        color: textSecondaryColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      floatingLabelStyle: const TextStyle(
        color: primaryColor,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      
      // Hint style
      hintStyle: const TextStyle(
        color: textHintColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      
      // Error style
      errorStyle: const TextStyle(
        color: errorColor,
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
      errorMaxLines: 2,
      
      // Filled color
      // Constraints
      isDense: true,
    ),
    
    // Floating Action Button
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 4,
      hoverElevation: 6,
      focusElevation: 6,
      highlightElevation: 8,
      disabledElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      extendedPadding: const EdgeInsets.all(16),
      iconSize: 24,
    ),
    
    // Bottom Navigation Bar
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceColor,
      selectedItemColor: primaryColor,
      unselectedItemColor: textSecondaryColor,
      selectedLabelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.5,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      selectedIconTheme: IconThemeData(
        size: 24,
        color: primaryColor,
      ),
      unselectedIconTheme: IconThemeData(
        size: 24,
        color: textSecondaryColor,
      ),
    ),
    
    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: Colors.grey.shade100,
      selectedColor: primaryColor.withOpacity(0.1),
      disabledColor: Colors.grey.shade200,
      labelStyle: const TextStyle(
        color: textPrimaryColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.transparent),
      ),
      selectedShadowColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      checkmarkColor: primaryColor,
      side: BorderSide.none,
    ),
    
    // Dialog
    // dialogTheme: DialogTheme(
    //   backgroundColor: surfaceColor,
    //   elevation: 8,
    //   shape: RoundedRectangleBorder(
    //     borderRadius: BorderRadius.circular(16),
    //   ),
    //   titleTextStyle: TextStyle(
    //     fontSize: 20,
    //     fontWeight: FontWeight.w600,
    //     color: textPrimaryColor,
    //   ),
    //   contentTextStyle: TextStyle(
    //     fontSize: 14,
    //     color: textSecondaryColor,
    //   ),
    // ),
    
    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF323232), // Dark gray
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      actionTextColor: primaryLight,
      disabledActionTextColor: Colors.grey.shade400,
      elevation: 6,
      width: 400,
    ),
    
    // Progress Indicator
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: primaryColor,
    ),
    
    // Divider
    dividerTheme: const DividerThemeData(
      color: dividerColor,
      thickness: 1,
      space: 16,
    ),
    
    // Icon
    iconTheme: const IconThemeData(
      color: textSecondaryColor,
      size: 24,
    ),
    
    // Text Theme
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textPrimaryColor,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimaryColor,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: textPrimaryColor,
      ),
      headlineLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      titleLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      titleMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
      ),
      titleSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimaryColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textPrimaryColor,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textSecondaryColor,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textPrimaryColor,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textPrimaryColor,
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: textSecondaryColor,
      ),
    ),
  );
  
  // ============ HELPER METHODS ============
  
  /// Get color by blood type
  static Color getBloodTypeColor(String bloodType) {
    return bloodTypeColors[bloodType] ?? primaryColor;
  }
  
  /// Get color by urgency level
  static Color getUrgencyColor(String urgency) {
    return urgencyColors[urgency.toLowerCase()] ?? infoColor;
  }
}