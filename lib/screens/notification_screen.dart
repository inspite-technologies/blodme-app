import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/fcm_provider.dart';
import '../models/notification_model.dart';
import '../utils/app_styles.dart';
import 'request_details_screen.dart';

import 'donation_confirmation_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _selectedNotifications = {};
  bool _isSelectionMode = false;

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      _selectedNotifications.clear();
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedNotifications.contains(id)) {
        _selectedNotifications.remove(id);
        if (_selectedNotifications.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedNotifications.add(id);
      }
    });
  }

  void _deleteSelected() {
    final provider = Provider.of<FCMProvider>(context, listen: false);
    for (var id in _selectedNotifications) {
      provider.removeNotification(id);
    }
    setState(() {
      _selectedNotifications.clear();
      _isSelectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectionMode 
            ? '${_selectedNotifications.length} Selected' 
            : 'Notifications',
          style: AppTextStyles.h2(context).copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _toggleSelectionMode,
              )
            : null,
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelected,
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: () {
                Provider.of<FCMProvider>(context, listen: false).markAllAsRead();
              },
              tooltip: 'Mark all as read',
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                Provider.of<FCMProvider>(context, listen: false).clearAll();
              },
              tooltip: 'Clear all',
            ),
          ],
        ],
      ),
      body: Consumer<FCMProvider>(
        builder: (context, provider, child) {
          if (provider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off, size: width * 0.16, color: AppColors.textLight),
                  SizedBox(height: width * 0.04),
                  Text(
                    'No notifications yet',
                    style: AppTextStyles.body1(context).copyWith(color: AppColors.textLight),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.notifications.length,
            itemBuilder: (context, index) {
              final notification = provider.notifications[index];
              final isSelected = _selectedNotifications.contains(notification.id);
              
              return _buildNotificationCard(
                context, 
                notification, 
                width, 
                isSelected,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context, 
    NotificationModel notification, 
    double width,
    bool isSelected,
  ) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: width * 0.015),
      elevation: notification.isRead ? 0 : 2,
      color: isSelected 
          ? AppColors.primary.withOpacity(0.1) 
          : (notification.isRead ? AppColors.white : AppColors.primary.withOpacity(0.05)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: isSelected 
            ? BorderSide(color: AppColors.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onLongPress: () {
          setState(() {
            _isSelectionMode = true;
            _toggleSelection(notification.id);
          });
        },
        onTap: () {
          if (_isSelectionMode) {
            _toggleSelection(notification.id);
            return;
          }

          // Mark as read
          Provider.of<FCMProvider>(context, listen: false).markAsRead(notification.id);
          
          // Navigate based on notification type
          if (notification.type == 'donation_confirmation' || 
              notification.type == 'donation_claim' ||
              (notification.title.toLowerCase().contains('donated') && 
               notification.body.toLowerCase().contains('confirm'))) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DonationConfirmationScreen(
                  data: notification.data ?? {},
                ),
              ),
            );
          } else if (notification.requestId != null) {
            final donorId = notification.data?['donorId'] ?? notification.data?['_id'];
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RequestDetailsScreen(
                  requestId: notification.requestId!,
                  donorId: donorId,
                  requestData: notification.data,
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(width * 0.03),
          child: Row(
            children: [
              if (_isSelectionMode)
                Padding(
                  padding: EdgeInsets.only(right: width * 0.03),
                  child: Icon(
                    isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isSelected ? AppColors.primary : AppColors.textLight,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTextStyles.h3(context).copyWith(
                              fontSize: width * 0.04,
                              color: notification.isRead ? AppColors.textDark : AppColors.primaryDark,
                            ),
                          ),
                        ),
                        Text(
                          DateFormat('MMM d, h:mm a').format(notification.timestamp),
                          style: AppTextStyles.caption(context),
                        ),
                      ],
                    ),
                    SizedBox(height: width * 0.02),
                    Text(
                      notification.body,
                      style: AppTextStyles.body2(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}