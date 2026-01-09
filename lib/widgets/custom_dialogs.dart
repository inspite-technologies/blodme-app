import 'package:flutter/material.dart';
import '../config/theme.dart';

class CustomDialogs {
  // Helper method to get responsive values
  static Map<String, dynamic> _getResponsiveValues(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isSmallScreen = width < 600;
    final isMediumScreen = width >= 600 && width < 900;
    final isLargeScreen = width >= 900;

    return {
      'isSmall': isSmallScreen,
      'isMedium': isMediumScreen,
      'isLarge': isLargeScreen,
      'dialogWidth': isLargeScreen ? 500.0 : (isMediumScreen ? 450.0 : width * 0.9),
      'borderRadius': isLargeScreen ? 20.0 : (isMediumScreen ? 16.0 : 12.0),
      'iconSize': isLargeScreen ? 32.0 : (isMediumScreen ? 28.0 : 24.0),
      'titleFontSize': isLargeScreen ? 22.0 : (isMediumScreen ? 20.0 : 18.0),
      'contentFontSize': isLargeScreen ? 16.0 : (isMediumScreen ? 15.0 : 14.0),
      'subtextFontSize': isLargeScreen ? 14.0 : (isMediumScreen ? 13.5 : 13.0),
      'buttonFontSize': isLargeScreen ? 16.0 : (isMediumScreen ? 15.0 : 14.0),
      'spacing': isLargeScreen ? 16.0 : (isMediumScreen ? 14.0 : 12.0),
      'smallSpacing': isLargeScreen ? 10.0 : (isMediumScreen ? 9.0 : 8.0),
      'contentPadding': EdgeInsets.symmetric(
        horizontal: isLargeScreen ? 24.0 : (isMediumScreen ? 20.0 : 16.0),
        vertical: isLargeScreen ? 20.0 : (isMediumScreen ? 18.0 : 16.0),
      ),
      'actionsPadding': EdgeInsets.symmetric(
        horizontal: isLargeScreen ? 16.0 : (isMediumScreen ? 14.0 : 12.0),
        vertical: isLargeScreen ? 12.0 : (isMediumScreen ? 10.0 : 8.0),
      ),
    };
  }

  static Future<void> showLeaveOrgDialog(
    BuildContext context, {
    required Future<bool> Function() onLeave,
    String? error,
  }) async {
    final responsive = _getResponsiveValues(context);

    return showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(responsive['borderRadius']),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive['dialogWidth'],
          ),
          child: Padding(
            padding: responsive['contentPadding'],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.warningColor,
                      size: responsive['iconSize'],
                    ),
                    SizedBox(width: responsive['smallSpacing']),
                    Expanded(
                      child: Text(
                        'Leave Organization',
                        style: TextStyle(
                          fontSize: responsive['titleFontSize'],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: responsive['spacing']),
                
                // Content
                Text(
                  'Are you sure you want to leave your current organization?',
                  style: TextStyle(
                    fontSize: responsive['contentFontSize'],
                    height: 1.4,
                  ),
                ),
                
                SizedBox(height: responsive['smallSpacing']),
                
                Text(
                  'You will lose access to organization-specific features.',
                  style: TextStyle(
                    fontSize: responsive['subtextFontSize'],
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                
                // Error message
                if (error != null) ...[
                  SizedBox(height: responsive['spacing']),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(responsive['smallSpacing']),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(responsive['borderRadius'] / 2),
                      border: Border.all(
                        color: AppTheme.errorColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      error,
                      style: TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: responsive['subtextFontSize'],
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
                
                SizedBox(height: responsive['spacing'] * 1.5),
                
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive['spacing'],
                          vertical: responsive['smallSpacing'],
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: responsive['buttonFontSize'],
                        ),
                      ),
                    ),
                    SizedBox(width: responsive['smallSpacing']),
                    ElevatedButton(
                      onPressed: () async {
                        final success = await onLeave();
                        if (context.mounted) {
                          Navigator.pop(context);
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Successfully left organization'),
                                backgroundColor: AppTheme.successColor,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    responsive['borderRadius'] / 2,
                                  ),
                                ),
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.warningColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive['spacing'] * 1.5,
                          vertical: responsive['smallSpacing'],
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            responsive['borderRadius'] / 2,
                          ),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        'Leave',
                        style: TextStyle(
                          fontSize: responsive['buttonFontSize'],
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
    );
  }

  static Future<void> showLogoutDialog(
    BuildContext context, {
    required Future<void> Function() onLogout,
  }) async {
    final responsive = _getResponsiveValues(context);

    return showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(responsive['borderRadius']),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive['dialogWidth'],
          ),
          child: Padding(
            padding: responsive['contentPadding'],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: AppTheme.errorColor,
                      size: responsive['iconSize'],
                    ),
                    SizedBox(width: responsive['smallSpacing']),
                    Expanded(
                      child: Text(
                        'Confirm Logout',
                        style: TextStyle(
                          fontSize: responsive['titleFontSize'],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: responsive['spacing']),
                
                // Content
                Text(
                  'Are you sure you want to logout?',
                  style: TextStyle(
                    fontSize: responsive['contentFontSize'],
                    height: 1.4,
                  ),
                ),
                
                SizedBox(height: responsive['spacing'] * 1.5),
                
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive['spacing'],
                          vertical: responsive['smallSpacing'],
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: responsive['buttonFontSize'],
                        ),
                      ),
                    ),
                    SizedBox(width: responsive['smallSpacing']),
                    ElevatedButton(
                      onPressed: () async {
                        await onLogout();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.errorColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive['spacing'] * 1.5,
                          vertical: responsive['smallSpacing'],
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            responsive['borderRadius'] / 2,
                          ),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: responsive['buttonFontSize'],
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
    );
  }
}