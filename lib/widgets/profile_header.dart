import 'package:flutter/material.dart';
import '../config/theme.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String bloodType;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.bloodType,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isSmallScreen = width < 360;
    final isLargeScreen = width > 600;

    // Responsive values
    final expandedHeight = isSmallScreen 
        ? height * 0.30 
        : isLargeScreen 
            ? height * 0.28 
            : height * 0.35;
    
    final avatarRadius = isSmallScreen 
        ? width * 0.11 
        : isLargeScreen 
            ? 70.0 
            : width * 0.13;
    
    final avatarFontSize = isSmallScreen 
        ? width * 0.09 
        : isLargeScreen 
            ? 56.0 
            : width * 0.1;
    
    final topSpacing = isSmallScreen 
        ? height * 0.012 
        : height * 0.015;
    
    final nameFontSize = isSmallScreen 
        ? width * 0.055 
        : isLargeScreen 
            ? 28.0 
            : width * 0.06;
    
    final middleSpacing = isSmallScreen 
        ? height * 0.008 
        : height * 0.01;
    
    final badgeHorizontalPadding = isSmallScreen 
        ? width * 0.035 
        : isLargeScreen 
            ? 20.0 
            : width * 0.04;
    
    final badgeVerticalPadding = isSmallScreen 
        ? height * 0.006 
        : height * 0.008;
    
    final badgeBorderRadius = isSmallScreen 
        ? width * 0.04 
        : isLargeScreen 
            ? 20.0 
            : width * 0.05;
    
    final badgeIconSize = isSmallScreen 
        ? width * 0.038 
        : isLargeScreen 
            ? 18.0 
            : width * 0.04;
    
    final badgeIconSpacing = isSmallScreen 
        ? width * 0.015 
        : width * 0.02;
    
    final bloodTypeFontSize = isSmallScreen 
        ? width * 0.038 
        : isLargeScreen 
            ? 18.0 
            : width * 0.04;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      floating: false,
      pinned: true,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.primaryColor, AppTheme.primaryDark],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: Colors.white,
                  child: Text(
                    name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: avatarFontSize,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                SizedBox(height: topSpacing),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: middleSpacing),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: badgeHorizontalPadding,
                    vertical: badgeVerticalPadding,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(badgeBorderRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite,
                        size: badgeIconSize,
                        color: Colors.white,
                      ),
                      SizedBox(width: badgeIconSpacing),
                      Text(
                        bloodType,
                        style: TextStyle(
                          fontSize: bloodTypeFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}