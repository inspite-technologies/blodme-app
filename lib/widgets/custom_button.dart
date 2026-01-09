import 'package:flutter/material.dart';
import '../utils/app_styles.dart';

class BloodMeButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;

  const BloodMeButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    // Responsive breakpoints
    final isSmallScreen = width < 600;
    final isMediumScreen = width >= 600 && width < 900;
    final isLargeScreen = width >= 900;

    // Responsive button height
    double getButtonHeight() {
      if (isLargeScreen) return 56.0;
      if (isMediumScreen) return 52.0;
      return AppSizing.primaryButtonHeight(height);
    }

    // Responsive border radius
    double getBorderRadius() {
      if (isLargeScreen) return 14.0;
      if (isMediumScreen) return 12.0;
      return AppSizing.radiusMedium(width);
    }

    // Responsive icon size
    double getIconSize() {
      if (isLargeScreen) return 22.0;
      if (isMediumScreen) return 20.0;
      return AppSizing.iconSmall(width);
    }

    // Responsive spacing
    double getIconSpacing() {
      if (isLargeScreen) return 10.0;
      if (isMediumScreen) return 9.0;
      return 8.0;
    }

    // Responsive loading indicator size
    double getLoadingSize() {
      if (isLargeScreen) return 26.0;
      if (isMediumScreen) return 25.0;
      return 24.0;
    }

    // Responsive shadow blur
    double getShadowBlur() {
      if (isLargeScreen) return 12.0;
      if (isMediumScreen) return 10.0;
      return 8.0;
    }

    // Responsive text style
    TextStyle getTextStyle() {
      final baseStyle = AppTextStyles.button(context);
      if (isLargeScreen) {
        return baseStyle.copyWith(fontSize: 17, letterSpacing: 0.5);
      }
      if (isMediumScreen) {
        return baseStyle.copyWith(fontSize: 16, letterSpacing: 0.4);
      }
      return baseStyle;
    }

    final buttonHeight = getButtonHeight();
    final borderRadius = getBorderRadius();

    return Container(
      width: double.infinity,
      height: buttonHeight,
      decoration: BoxDecoration(
        gradient: isOutlined ? null : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: isOutlined 
            ? Border.all(
                color: AppColors.primary, 
                width: isMediumScreen || isLargeScreen ? 2.5 : 2,
              ) 
            : null,
        boxShadow: isOutlined
            ? []
            : [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: getShadowBlur(),
                  offset: Offset(0, isLargeScreen ? 5 : 4),
                ),
              ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: isOutlined ? AppColors.primary : AppColors.white,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(
            horizontal: isLargeScreen ? 32 : (isMediumScreen ? 24 : 16),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: getLoadingSize(),
                width: getLoadingSize(),
                child: CircularProgressIndicator(
                  strokeWidth: isMediumScreen || isLargeScreen ? 3.0 : 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isOutlined ? AppColors.primary : AppColors.white,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: getIconSize()),
                    SizedBox(width: getIconSpacing()),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: getTextStyle(),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}