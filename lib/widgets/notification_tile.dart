import 'package:flutter/material.dart';

class NotificationTile extends StatelessWidget {
  final String title;
  final String message;
  final String timestamp;
  final String type;
  final bool isRead;
  final VoidCallback? onTap;

  const NotificationTile({
    super.key,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.onTap,
  });

  IconData getIconForType() {
    switch (type.toLowerCase()) {
      case 'request':
        return Icons.bloodtype;
      case 'donation':
        return Icons.volunteer_activism_outlined;
      case 'organization':
        return Icons.apartment_outlined;
      case 'alert':
        return Icons.warning_amber_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color getIconColor() {
    switch (type.toLowerCase()) {
      case 'request':
        return Colors.red.shade600;
      case 'donation':
        return Colors.pink.shade500;
      case 'organization':
        return Colors.blue.shade600;
      case 'alert':
        return Colors.orange.shade700;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isSmallScreen = width < 360;
    final isLargeScreen = width > 600;

    // Responsive values
    final verticalMargin = isSmallScreen ? 4.0 : 6.0;
    final horizontalMargin = isSmallScreen ? 8.0 : isLargeScreen ? 16.0 : 12.0;
    
    final cardPadding = isSmallScreen 
        ? 10.0 
        : isLargeScreen 
            ? 16.0 
            : 12.0;
    
    final borderRadius = isSmallScreen ? 10.0 : 12.0;
    
    final avatarRadius = isSmallScreen ? 18.0 : isLargeScreen ? 22.0 : 20.0;
    final iconSize = isSmallScreen ? 20.0 : 22.0;
    
    final horizontalSpacing = isSmallScreen ? 10.0 : 12.0;
    
    final titleFontSize = isSmallScreen ? 14.0 : isLargeScreen ? 16.0 : 15.0;
    final messageFontSize = isSmallScreen ? 12.5 : 13.5;
    final timestampFontSize = isSmallScreen ? 11.0 : 12.0;
    
    final contentSpacing = isSmallScreen ? 3.0 : 4.0;
    final timestampSpacing = isSmallScreen ? 5.0 : 6.0;
    
    final unreadDotSize = isSmallScreen ? 8.0 : 10.0;
    final unreadDotPadding = isSmallScreen ? 4.0 : 6.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(
          vertical: verticalMargin, 
          horizontal: horizontalMargin,
        ),
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: isRead ? Colors.grey[100] : Colors.red.shade50,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: isRead ? Colors.grey.shade300 : Colors.red.shade200,
            width: 0.6,
          ),
          boxShadow: [
            if (!isRead)
              BoxShadow(
                color: Colors.red.shade100.withOpacity(0.4),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: getIconColor().withOpacity(0.1),
              child: Icon(
                getIconForType(), 
                color: getIconColor(), 
                size: iconSize,
              ),
            ),
            SizedBox(width: horizontalSpacing),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: contentSpacing),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: messageFontSize,
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: timestampSpacing),
                  Text(
                    timestamp,
                    style: TextStyle(
                      fontSize: timestampFontSize,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            if (!isRead)
              Padding(
                padding: EdgeInsets.only(left: unreadDotPadding, top: 4),
                child: Icon(
                  Icons.circle, 
                  color: Colors.red, 
                  size: unreadDotSize,
                ),
              ),
          ],
        ),
      ),
    );
  }
}