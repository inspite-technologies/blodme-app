import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/notification_model.dart';
import '../main.dart'; // navigatorKey
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../screens/request_details_screen.dart';

import '../screens/donation_confirmation_screen.dart';

class FCMProvider extends ChangeNotifier {
  final List<NotificationModel> _notifications = [];
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  // Callback for when new blood request notification is received
  VoidCallback? _onNewBloodRequestCallback;

  List<NotificationModel> get notifications => List.unmodifiable(_notifications);
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Set callback for new blood request notifications
  void setOnNewBloodRequestCallback(VoidCallback? callback) {
    _onNewBloodRequestCallback = callback;
  }

  /// Initialize FCM provider
  Future<void> init() async {
    await _requestPermissions();
    await _initLocalNotifications();
    
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
    
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }
    
    await _initFcmToken();
  }

  /// Request user permissions for notifications
  Future<void> _requestPermissions() async {
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('FCMProvider: User granted notification permissions');
    } else {
      print('FCMProvider: Notification permissions denied');
    }
  }

  /// Initialize local notifications plugin
  Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        print('╔════════════════════════════════════════╗');
        print('║   LOCAL NOTIFICATION TAPPED            ║');
        print('╚════════════════════════════════════════╝');
        print('FCMProvider: Payload: ${response.payload}');
        
        if (response.payload != null) {
          try {
            // Try to decode JSON payload
            final Map<String, dynamic> data = jsonDecode(response.payload!);
            // We don't have the title here easily, but usually local notification tap implies we saw the notification.
            // We can try to infer title from data or just pass null and rely on data fields.
            _handleNotificationTap(data, null);
          } catch (e) {
            print('FCMProvider: ⚠️ Payload is not JSON, treating as ID string: $e');
            // Fallback for legacy simple ID payloads
            _navigateToRequest(response.payload!);
          }
        } else {
          navigatorKey.currentState?.pushNamed('/notifications');
        }
      },
    );
  }

  /// Initialize and register FCM token
  Future<void> _initFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await StorageService.saveFcmToken(token);
        print('FCMProvider: FCM token: ${token.substring(0, 20)}...');
        await ApiService().registerFcmToken(token);
        print('FCMProvider: Token registered on backend');
      }
    } catch (e) {
      print('FCMProvider: Error registering FCM token: $e');
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      print('FCMProvider: Token refreshed: ${newToken.substring(0, 20)}...');
      await StorageService.saveFcmToken(newToken);
      try {
        await ApiService().registerFcmToken(newToken);
        print('FCMProvider: Refreshed token registered on backend');
      } catch (e) {
        print('FCMProvider: Failed to register refreshed token: $e');
      }
    });
  }

  /// Handle foreground notifications
  void _handleForegroundMessage(RemoteMessage message) {
    print('FCMProvider: Foreground notification received');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    if (message.notification != null) {
      String? detectedType = message.data['type'];
      final title = message.notification!.title ?? 'No Title';
      
      // Smart detection of confirmation notifications if type is missing or generic
      if (detectedType == null || detectedType == 'blood_request' || detectedType == 'new_request') {
        if (title.toLowerCase().contains('confirmed') || title.toLowerCase().contains('completed')) {
          detectedType = 'donation_confirmed';
        }
      }

      final notification = NotificationModel(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: message.notification!.body ?? 'No Body',
        timestamp: DateTime.now(),
        requestId: message.data['requestId'],
        donorId: message.data['donorId'],
        type: detectedType,
        data: message.data,
      );

      addNotification(notification);
      _showLocalNotification(message);
      
      // Check if this is a new blood request notification (EXCLUDING confirmations)
      final lowerTitle = title.toLowerCase();
      final isConfirmation = detectedType == 'donation_confirmed' || 
                            detectedType == 'donation_confirmation' ||
                            lowerTitle.contains('confirmed') || 
                            lowerTitle.contains('completed');

      if (!isConfirmation && (detectedType == 'blood_request' || 
          detectedType == 'new_request' ||
          lowerTitle.contains('blood request') == true ||
          lowerTitle.contains('new request') == true)) {
        print('FCMProvider: ✅ New blood request detected! Triggering refresh callback...');
        _onNewBloodRequestCallback?.call();
      }
    }
  }

  /// Display local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'This channel is used for important notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );

    // Encode the entire data map as JSON string for the payload
    final String payload = jsonEncode(message.data);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      details,
      payload: payload,
    );
  }

  /// Handle messages when user taps notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    _handleNotificationTap(message.data, message.notification?.title);
  }

  /// Unified handler for notification taps (local and remote)
  void _handleNotificationTap(Map<String, dynamic> data, String? title) {
    print('╔════════════════════════════════════════╗');
    print('║   NOTIFICATION TAPPED                  ║');
    print('╚════════════════════════════════════════╝');
    print('FCMProvider: Data: $data');
    print('FCMProvider: Title: $title');
    
    // Normalize keys
    final donorId = data['donorId'] ?? data['donor_id'];
    final requestId = data['requestId'] ?? data['request_id'];
    final type = data['type'];
    
    // Check for Donation Confirmation (Receiver needs to confirm)
    // Backend sends title "Donation Completed" or we can check for donorName without donorId (if that's the case)
    if (title?.toLowerCase().contains('donation completed') == true || 
        title?.toLowerCase().contains('donation confirmed') == true ||
        type == 'donation_confirmation' ||
        type == 'donation_confirmed' ||
        (data.containsKey('donorName') && requestId != null && (title?.toLowerCase().contains('completed') == true || title == null))) {
      
      print('FCMProvider: ✅ Handling Donation Confirmation/Completed Notification');
      
      // If it's already confirmed (title contains 'confirmed' or type is 'donation_confirmed'),
      // we might want to go to a success screen or just request details.
      final isAlreadyConfirmed = title?.toLowerCase().contains('confirmed') == true || 
                                 type == 'donation_confirmed';

      if (isAlreadyConfirmed) {
         print('FCMProvider: Notification is a CONFIRMATION. Navigating to details.');
         if (requestId != null) {
           _navigateToRequest(requestId, data);
         } else {
           navigatorKey.currentState?.pushNamed('/notifications');
         }
         return;
      }

      print('FCMProvider: Navigating to Donation Confirmation Screen (Receiver action needed)');
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => DonationConfirmationScreen(
            data: data,
          ),
        ),
      );
      return;
    }
    
    if (requestId != null) {
      print('FCMProvider: ✅ Navigating to request details');
      _navigateToRequest(requestId, data);
    } else {
      print('FCMProvider: ⚠️ No ID found, navigating to notifications');
      navigatorKey.currentState?.pushNamed('/notifications');
    }
  }

  /// Navigate to specific request details
  void _navigateToRequest(String requestId, [Map<String, dynamic>? data]) {
    print('FCMProvider: Navigating to RequestDetailsScreen with ID: $requestId');
    
    final donorId = data?['donorId'] ?? data?['_id'];
    
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(
          requestId: requestId,
          donorId: donorId,
          requestData: data, // Pass full data
        ),
      ),
    );
  }

  /// Add notification to local list
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  /// Mark a notification as read
  void markAsRead(String id) {
    final i = _notifications.indexWhere((n) => n.id == id);
    if (i != -1) {
      _notifications[i].isRead = true;
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  /// Remove a specific notification
  void removeNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Clear all notifications
  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  /// Retrieve stored FCM token
  Future<String?> getStoredToken() async {
    return await StorageService.getFcmToken();
  }
}
