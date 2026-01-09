import 'package:flutter/material.dart';
import '../config/theme.dart';

class DetailsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const DetailsCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isSmallScreen = width < 360;
    final isLargeScreen = width > 600;

    // Responsive values
    final cardPadding = isSmallScreen 
        ? width * 0.03 
        : isLargeScreen 
            ? width * 0.025 
            : width * 0.04;
    
    final borderRadius = isSmallScreen 
        ? width * 0.025 
        : isLargeScreen 
            ? 16.0 
            : width * 0.03;
    
    final iconSize = isSmallScreen 
        ? width * 0.055 
        : isLargeScreen 
            ? 28.0 
            : width * 0.06;
    
    final titleFontSize = isSmallScreen 
        ? width * 0.04 
        : isLargeScreen 
            ? 20.0 
            : width * 0.045;
    
    final iconTitleSpacing = isSmallScreen 
        ? width * 0.015 
        : width * 0.02;
    
    final verticalSpacing = isSmallScreen 
        ? width * 0.025 
        : width * 0.03;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon, 
                color: AppTheme.primaryColor, 
                size: iconSize,
              ),
              SizedBox(width: iconTitleSpacing),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          SizedBox(height: verticalSpacing),
          Column(children: children),
        ],
      ),
    );
  }
}