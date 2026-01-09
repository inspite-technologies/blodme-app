

class AppConfig {
  // API Configuration
  static const String baseUrl = 'http://10.0.2.2:3000'; // Use 10.0.2.2 for Android emulator to access localhost
  
  // App Information
  static const String appName = 'BloodMe';
  static const String appVersion = '1.0.0';
  
  // Blood Types
  static const List<String> bloodTypes = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
  
  // Urgency Levels
  static const Map<String, String> urgencyLevels = {
    'critical': 'Critical',
    'urgent': 'Urgent',
    'normal': 'Normal',
  };
  
  // Request Status
  static const Map<String, String> requestStatus = {
    'active': 'Active',
    'fulfilled': 'Fulfilled',
    'expired': 'Expired',
  };
  
  // Notification Radius (in km)
  static const double notificationRadius = 50.0;
  
  // Minimum days between donations
  static const int minDaysBetweenDonations = 90;
  
  // Pagination
  static const int itemsPerPage = 20;
}
