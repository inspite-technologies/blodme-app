import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isSmallScreen = width < 360;
    final isLargeScreen = width > 600;

    // Responsive values
    final bottomMargin = isSmallScreen 
        ? width * 0.025 
        : isLargeScreen 
            ? 12.0 
            : width * 0.03;
    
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
    
    final iconContainerPadding = isSmallScreen 
        ? width * 0.02 
        : isLargeScreen 
            ? 12.0 
            : width * 0.025;
    
    final iconContainerRadius = isSmallScreen 
        ? width * 0.02 
        : isLargeScreen 
            ? 12.0 
            : width * 0.025;
    
    final iconSize = isSmallScreen 
        ? width * 0.055 
        : isLargeScreen 
            ? 28.0 
            : width * 0.06;
    
    final horizontalSpacing = isSmallScreen 
        ? width * 0.03 
        : width * 0.04;
    
    final labelFontSize = isSmallScreen 
        ? width * 0.028 
        : isLargeScreen 
            ? 14.0 
            : width * 0.03;
    
    final valueFontSize = isSmallScreen 
        ? width * 0.038 
        : isLargeScreen 
            ? 18.0 
            : width * 0.04;
    
    final verticalSpacing = isSmallScreen 
        ? width * 0.008 
        : width * 0.01;

    return Container(
      margin: EdgeInsets.only(bottom: bottomMargin),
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
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(iconContainerPadding),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(iconContainerRadius),
            ),
            child: Icon(
              icon, 
              size: iconSize, 
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: horizontalSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: labelFontSize,
                    color: Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                SizedBox(height: verticalSpacing),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}