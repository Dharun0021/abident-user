import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:abident_application/core/services/notification_service.dart';
import 'package:abident_application/core/theme/app_colors.dart';
import 'package:abident_application/core/theme/app_text_styles.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => NotificationService.clearAll(),
            child: const Text('Clear All'),
          ),
        ],
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: NotificationService.notificationsNotifier,
        builder: (context, notifications, child) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 80,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notifications yet',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final DateTime timestamp = DateTime.parse(notification['timestamp']);
              final bool isRead = notification['isRead'] ?? false;

              return ListTile(
                onTap: () {
                  NotificationService.markAsRead(notification['id']);
                  // Optionally navigate based on notification data
                  final data = notification['data'];
                  if (data != null && data['bookingId'] != null) {
                    debugPrint('Navigate to booking: ${data['bookingId']}');
                  }
                },
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isRead 
                        ? AppColors.border.withValues(alpha: 0.3) 
                        : AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    color: isRead ? AppColors.textSecondary : AppColors.primary,
                    size: 24,
                  ),
                ),
                title: Text(
                  notification['title'] ?? 'Update',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      notification['body'] ?? '',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM d, h:mm a').format(timestamp),
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                trailing: !isRead 
                    ? Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              );
            },
          );
        },
      ),
    );
  }
}
