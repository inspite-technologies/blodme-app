import 'package:flutter/material.dart';

class RequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final VoidCallback? onRespond;
  final VoidCallback? onCall;
  final VoidCallback? onDonated;
  final VoidCallback? onTap;

  const RequestCard({
    super.key,
    required this.request,
    this.onRespond,
    this.onCall,
    this.onDonated,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isSmallScreen = width < 360;
    final isLargeScreen = width > 600;

    // Extract data safely from Map with multiple key fallbacks
    final String urgency = (request['urgency'] ?? request['priority'] ?? 'normal').toString();
    final String bloodType = (request['bloodType'] ?? request['bloodGroup'] ?? '?').toString();
    final String name = (request['patientName'] ?? request['hospital'] ?? request['hospitalName'] ?? 'Unknown').toString();
    final String location = (request['location'] ?? 'Unknown location').toString();
    final String units = (request['units'] ?? request['unitsNeeded'] ?? '1').toString();
    final String createdAtStr = (request['createdAt'] ?? request['date'] ?? '').toString();
    
    // Handle distance and location display
    String distanceText = '';
    final bool isCoordinates = RegExp(r'^-?\d+(\.\d+)?,\s*-?\d+(\.\d+)?$').hasMatch(location);

    if (request['distance'] != null) {
      distanceText = "${request['distance']} km";
      if (!isCoordinates && location != 'Unknown location') {
        distanceText += " • $location";
      }
    } else {
      if (!isCoordinates) {
        distanceText = location;
      } else {
        distanceText = "Location shared";
      }
    }

    Color urgencyColor;
    Color urgencyBg;

    switch (urgency.toLowerCase()) {
      case "critical":
        urgencyColor = Colors.red.shade700;
        urgencyBg = Colors.red.shade50;
        break;
      case "urgent":
        urgencyColor = Colors.orange.shade700;
        urgencyBg = Colors.orange.shade50;
        break;
      default:
        urgencyColor = Colors.amber.shade700;
        urgencyBg = Colors.amber.shade50;
    }

    // Format time
    String timeString = "Just now";
    if (createdAtStr.isNotEmpty) {
      try {
        final dateTime = DateTime.parse(createdAtStr);
        timeString = _formatTime(dateTime);
      } catch (e) {
        timeString = createdAtStr;
      }
    }

    // Responsive values
    final bottomMargin = isSmallScreen ? width * 0.025 : width * 0.03;
    final cardPadding = isSmallScreen 
        ? width * 0.03 
        : isLargeScreen 
            ? 16.0 
            : width * 0.04;
    
    final borderRadius = isSmallScreen 
        ? width * 0.03 
        : isLargeScreen 
            ? 16.0 
            : width * 0.04;
    
    final urgencyHorizontalPadding = isSmallScreen ? width * 0.025 : width * 0.03;
    final urgencyVerticalPadding = isSmallScreen ? width * 0.012 : width * 0.015;
    final urgencyBorderRadius = isSmallScreen ? width * 0.015 : width * 0.02;
    final urgencyFontSize = isSmallScreen ? width * 0.028 : isLargeScreen ? 12.0 : width * 0.03;
    
    final bloodTypePadding = isSmallScreen ? width * 0.018 : width * 0.02;
    final bloodTypeFontSize = isSmallScreen ? width * 0.032 : isLargeScreen ? 16.0 : width * 0.035;
    
    final topSpacing = isSmallScreen ? width * 0.025 : width * 0.03;
    final nameFontSize = isSmallScreen ? width * 0.042 : isLargeScreen ? 20.0 : width * 0.045;
    final midSpacing = isSmallScreen ? width * 0.015 : width * 0.02;
    
    final iconSize = isSmallScreen ? width * 0.038 : isLargeScreen ? 18.0 : width * 0.04;
    final iconSpacing = isSmallScreen ? width * 0.008 : width * 0.01;
    final unitsFontSize = isSmallScreen ? width * 0.032 : isLargeScreen ? 14.0 : width * 0.035;
    
    final notesPadding = isSmallScreen ? width * 0.018 : width * 0.02;
    final notesBorderRadius = isSmallScreen ? width * 0.015 : width * 0.02;
    final notesIconSize = isSmallScreen ? width * 0.038 : width * 0.04;
    final notesIconSpacing = isSmallScreen ? width * 0.015 : width * 0.02;
    final notesFontSize = isSmallScreen ? width * 0.03 : isLargeScreen ? 13.0 : width * 0.033;
    
    final bottomSpacing = isSmallScreen ? width * 0.025 : width * 0.03;
    final timeFontSize = isSmallScreen ? width * 0.028 : isLargeScreen ? 12.0 : width * 0.03;
    
    final phoneIconSize = isSmallScreen ? 18.0 : 20.0;
    final phoneFontSize = isSmallScreen ? width * 0.032 : isLargeScreen ? 14.0 : width * 0.035;
    final phoneButtonPadding = isSmallScreen 
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 6);
    
    final donateButtonHorizontalPadding = isSmallScreen ? width * 0.04 : width * 0.05;
    final donateButtonVerticalPadding = isSmallScreen ? width * 0.018 : width * 0.02;
    final donateButtonRadius = isSmallScreen ? width * 0.025 : width * 0.03;
    final donateButtonFontSize = isSmallScreen ? width * 0.032 : isLargeScreen ? 14.0 : width * 0.035;
    
    final buttonSpacing = isSmallScreen ? 4.0 : 8.0;

    return InkWell(
      onTap: onTap ?? onRespond,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: bottomMargin / 2),
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: urgencyHorizontalPadding,
                    vertical: urgencyVerticalPadding,
                  ),
                  decoration: BoxDecoration(
                    color: urgencyBg,
                    borderRadius: BorderRadius.circular(urgencyBorderRadius),
                    border: Border.all(color: urgencyColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    urgency.toUpperCase(),
                    style: TextStyle(
                      color: urgencyColor,
                      fontWeight: FontWeight.bold,
                      fontSize: urgencyFontSize,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.all(bloodTypePadding),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    bloodType,
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: bloodTypeFontSize,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: topSpacing),
            Text(
              name,
              style: TextStyle(
                fontSize: nameFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: midSpacing),
            Row(
              children: [
                Icon(
                  Icons.water_drop,
                  size: iconSize,
                  color: Colors.grey.shade600,
                ),
                SizedBox(width: iconSpacing),
                Expanded(
                  child: Text(
                    "$units units needed",
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: unitsFontSize,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if ((request['notes'] ?? '').toString().isNotEmpty) ...[
              SizedBox(height: midSpacing),
              Container(
                padding: EdgeInsets.all(notesPadding),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(notesBorderRadius),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.note,
                      size: notesIconSize,
                      color: Colors.grey.shade500,
                    ),
                    SizedBox(width: notesIconSpacing),
                    Expanded(
                      child: Text(
                        (request['notes'] ?? '').toString(),
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: notesFontSize,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: bottomSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    timeString,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: timeFontSize,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: buttonSpacing),
                Wrap(
                  spacing: buttonSpacing,
                  runSpacing: buttonSpacing,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if ((request['phoneNumber'] ?? request['contactNumber'] ?? '').toString().isNotEmpty)
                      TextButton.icon(
                        onPressed: onCall,
                        icon: Icon(
                          Icons.phone,
                          color: Colors.green.shade700,
                          size: phoneIconSize,
                        ),
                        label: Text(
                          (request['phoneNumber'] ?? request['contactNumber'] ?? '').toString(),
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: phoneFontSize,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: phoneButtonPadding,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ElevatedButton(
                      onPressed: onDonated ?? onRespond ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: donateButtonHorizontalPadding,
                          vertical: donateButtonVerticalPadding,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(donateButtonRadius),
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Donate",
                        style: TextStyle(fontSize: donateButtonFontSize),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return "${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago";
    } else if (difference.inHours > 0) {
      return "${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago";
    } else if (difference.inMinutes > 0) {
      return "${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago";
    } else {
      return "Just now";
    }
  }
}