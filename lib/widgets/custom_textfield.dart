import 'package:flutter/material.dart';
import '../utils/app_styles.dart';

class BloodMeTextField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData prefixIcon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final bool readOnly;
  final VoidCallback? onTap;

  const BloodMeTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    
    // Enhanced mobile breakpoints
    final isExtraSmallMobile = width < 360;  // Small phones (iPhone SE, old Androids)
    final isSmallMobile = width >= 360 && width < 400;  // Standard small phones
    final isMediumMobile = width >= 400 && width < 600;  // Large phones
    final isTablet = width >= 600 && width < 900;  // Tablets
    final isDesktop = width >= 900;  // Desktop

    // Responsive border radius
    double getBorderRadius() {
      if (isDesktop) return 14.0;
      if (isTablet) return 12.0;
      if (isMediumMobile) return 11.0;
      if (isSmallMobile) return 10.0;
      return 9.0;  // Extra small
    }

    // Responsive content padding
    EdgeInsets getContentPadding() {
      if (isDesktop) return const EdgeInsets.symmetric(horizontal: 20, vertical: 18);
      if (isTablet) return const EdgeInsets.symmetric(horizontal: 18, vertical: 16);
      if (isMediumMobile) return const EdgeInsets.symmetric(horizontal: 16, vertical: 14);
      if (isSmallMobile) return const EdgeInsets.symmetric(horizontal: 14, vertical: 12);
      return const EdgeInsets.symmetric(horizontal: 12, vertical: 12);  // Extra small
    }

    // Responsive icon size
    double getIconSize() {
      if (isDesktop) return 24.0;
      if (isTablet) return 22.0;
      if (isMediumMobile) return 21.0;
      if (isSmallMobile) return 20.0;
      return 19.0;  // Extra small
    }

    // Responsive label spacing
    double getLabelBottomSpacing() {
      if (isDesktop) return 10.0;
      if (isTablet) return 9.0;
      if (isMediumMobile || isSmallMobile) return 8.0;
      return 7.0;  // Extra small
    }

    // Responsive label padding
    double getLabelLeftPadding() {
      if (isDesktop) return 6.0;
      if (isTablet) return 5.0;
      return 4.0;  // All mobile sizes
    }

    // Responsive font sizes
    TextStyle getLabelStyle() {
      final baseStyle = AppTextStyles.body2(context).copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textMedium,
      );
      if (isDesktop) {
        return baseStyle.copyWith(fontSize: 15);
      }
      if (isTablet) {
        return baseStyle.copyWith(fontSize: 14.5);
      }
      if (isMediumMobile) {
        return baseStyle.copyWith(fontSize: 14);
      }
      if (isSmallMobile) {
        return baseStyle.copyWith(fontSize: 13.5);
      }
      return baseStyle.copyWith(fontSize: 13);  // Extra small
    }

    TextStyle getHintStyle() {
      if (isDesktop) {
        return TextStyle(color: AppColors.textLight, fontSize: 16);
      }
      if (isTablet) {
        return TextStyle(color: AppColors.textLight, fontSize: 15);
      }
      if (isMediumMobile) {
        return TextStyle(color: AppColors.textLight, fontSize: 14);
      }
      if (isSmallMobile) {
        return TextStyle(color: AppColors.textLight, fontSize: 13.5);
      }
      return TextStyle(color: AppColors.textLight, fontSize: 13);  // Extra small
    }

    TextStyle getInputStyle() {
      if (isDesktop) {
        return const TextStyle(fontSize: 16);
      }
      if (isTablet) {
        return const TextStyle(fontSize: 15);
      }
      if (isMediumMobile) {
        return const TextStyle(fontSize: 14);
      }
      if (isSmallMobile) {
        return const TextStyle(fontSize: 13.5);
      }
      return const TextStyle(fontSize: 13);  // Extra small
    }

    // Responsive border widths
    double getFocusedBorderWidth() {
      if (isDesktop || isTablet) return 2.5;
      return 2.0;  // All mobile sizes
    }

    // Responsive error text size
    double getErrorTextSize() {
      if (isDesktop) return 13.0;
      if (isTablet) return 12.5;
      if (isMediumMobile || isSmallMobile) return 12.0;
      return 11.5;  // Extra small
    }

    final borderRadius = getBorderRadius();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: getLabelLeftPadding(),
            bottom: getLabelBottomSpacing(),
          ),
          child: Text(
            label,
            style: getLabelStyle(),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          onTap: onTap,
          style: getInputStyle(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: getHintStyle(),
            prefixIcon: Icon(
              prefixIcon,
              color: AppColors.primary,
              size: getIconSize(),
            ),
            suffixIcon: suffixIcon != null
                ? IconTheme(
                    data: IconThemeData(size: getIconSize()),
                    child: suffixIcon!,
                  )
                : null,
            filled: true,
            fillColor: AppColors.white,
            // Ensure the field is accessible on small screens
            isDense: isExtraSmallMobile ? true : false,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: AppColors.primary,
                width: getFocusedBorderWidth(),
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: AppColors.primaryDark,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: AppColors.primaryDark,
                width: getFocusedBorderWidth(),
              ),
            ),
            contentPadding: getContentPadding(),
            errorStyle: TextStyle(
              fontSize: getErrorTextSize(),
              height: 1.2,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}