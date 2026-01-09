import 'package:flutter/material.dart';

/// App-wide color constants following the UI Style Guide
class AppColors {
  // Primary - Blood Red Theme
  static const Color primaryDark = Color(0xFFB71C1C);
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryLight = Color(0xFFEF5350);
  static const Color primaryVeryLight = Color(0xFFFFEBEE);
  
  // Supporting Colors
  static const Color success = Color(0xFF43A047);
  static const Color successLight = Color(0xFF66BB6A);
  static const Color info = Color(0xFF1976D2);
  static const Color infoLight = Color(0xFF42A5F5);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFEF5350);
  
  // Grey Scale
  static const Color textDark = Color(0xFF212121);
  static const Color textMedium = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
  
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [successLight, success],
  );
  
  static const LinearGradient infoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [infoLight, info],
  );
}

/// Responsive sizing utilities
class AppSizing {
  // Button Heights
  static double primaryButtonHeight(double height) => height * 0.065;
  static double secondaryButtonHeight(double height) => height * 0.055;
  static double smallButtonHeight(double height) => height * 0.045;
  
  // Font Sizes
  static double h1(double width) => width * 0.07;  // Page titles
  static double h2(double width) => width * 0.06;  // Section headers
  static double h3(double width) => width * 0.05;  // Card titles
  static double body1(double width) => width * 0.04;   // Main content
  static double body2(double width) => width * 0.035;  // Secondary content
  static double caption(double width) => width * 0.03; // Labels, hints
  static double button(double width) => width * 0.045; // Button text
  
  // Icon Sizes
  static double iconLarge(double width) => width * 0.08;   // ~32px
  static double iconMedium(double width) => width * 0.06;  // ~24px
  static double iconSmall(double width) => width * 0.045;  // ~18px
  static double iconTiny(double width) => width * 0.03;    // ~12px
  
  // Border Radius
  static double radiusLarge(double width) => width * 0.04;   // ~16px
  static double radiusMedium(double width) => width * 0.03;  // ~12px
  static double radiusSmall(double width) => width * 0.02;   // ~8px
  
  // Spacing - Vertical
  static double vSpaceXL(double height) => height * 0.04;  // ~32px
  static double vSpaceL(double height) => height * 0.03;   // ~24px
  static double vSpaceM(double height) => height * 0.02;   // ~16px
  static double vSpaceS(double height) => height * 0.01;   // ~8px
  
  // Spacing - Horizontal
  static double hSpaceXL(double width) => width * 0.06;  // ~24px
  static double hSpaceL(double width) => width * 0.05;   // ~20px
  static double hSpaceM(double width) => width * 0.04;   // ~16px
  static double hSpaceS(double width) => width * 0.02;   // ~8px
  
  // Padding
  static EdgeInsets paddingAll(double width) => EdgeInsets.all(width * 0.04);
  static EdgeInsets paddingCard(double width) => EdgeInsets.all(width * 0.04);
  static EdgeInsets paddingButton(double width, double height) => EdgeInsets.symmetric(
    horizontal: width * 0.06,
    vertical: height * 0.02,
  );
}

/// Reusable button styles
class AppButtonStyles {
  static ButtonStyle primary(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
      elevation: 3,
      shadowColor: AppColors.primary.withOpacity(0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
      ),
      padding: AppSizing.paddingButton(width, height),
      minimumSize: Size(double.infinity, AppSizing.primaryButtonHeight(height)),
    );
  }
  
  static ButtonStyle secondary(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary, width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.05,
        vertical: height * 0.015,
      ),
      minimumSize: Size(double.infinity, AppSizing.secondaryButtonHeight(height)),
    );
  }
  
  static ButtonStyle text(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    return TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.01,
      ),
    );
  }
  
  static ButtonStyle success(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.success,
      foregroundColor: AppColors.white,
      elevation: 3,
      shadowColor: AppColors.success.withOpacity(0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
      ),
      padding: AppSizing.paddingButton(width, height),
      minimumSize: Size(double.infinity, AppSizing.primaryButtonHeight(height)),
    );
  }
}

/// Reusable card decorations
class AppCardStyles {
  static BoxDecoration standard(double width) {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSizing.radiusLarge(width)),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withOpacity(0.08),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
  
  static BoxDecoration bordered(double width) {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSizing.radiusLarge(width)),
      border: Border.all(
        color: AppColors.primaryVeryLight,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withOpacity(0.05),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }
  
  static BoxDecoration gradient(double width) {
    return BoxDecoration(
      gradient: AppColors.primaryGradient,
      borderRadius: BorderRadius.circular(AppSizing.radiusLarge(width)),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
  
  static BoxDecoration info(double width) {
    return BoxDecoration(
      color: AppColors.primaryVeryLight,
      borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
      border: Border.all(
        color: AppColors.primary.withOpacity(0.3),
        width: 1,
      ),
    );
  }
}

/// Text styles
class AppTextStyles {
  static TextStyle h1(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.h1(width),
      fontWeight: FontWeight.bold,
      color: AppColors.textDark,
    );
  }
  
  static TextStyle h2(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.h2(width),
      fontWeight: FontWeight.bold,
      color: AppColors.textDark,
    );
  }
  
  static TextStyle h3(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.h3(width),
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    );
  }
  
  static TextStyle body1(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.body1(width),
      color: AppColors.textDark,
    );
  }
  
  static TextStyle body2(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.body2(width),
      color: AppColors.textMedium,
    );
  }
  
  static TextStyle caption(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.caption(width),
      color: AppColors.textLight,
    );
  }
  
  static TextStyle button(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return TextStyle(
      fontSize: AppSizing.button(width),
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
    );
  }
}
