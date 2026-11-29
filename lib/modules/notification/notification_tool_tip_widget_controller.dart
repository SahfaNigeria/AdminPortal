import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final FaIconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final bool isUnread;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.isUnread,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? timeAgo,
    FaIconData? icon,
    Color? iconBgColor,
    Color? iconColor,
    bool? isUnread,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      icon: icon ?? this.icon,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      iconColor: iconColor ?? this.iconColor,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

class NotificationToolTipWidgetController extends GetxController {
  final notifications = <NotificationModel>[].obs;

  int get unreadCount => notifications.where((item) => item.isUnread).length;

  @override
  void onInit() {
    super.onInit();
    _loadDummyNotifications();
  }

  void _loadDummyNotifications() {
    notifications.assignAll([
      const NotificationModel(
        id: '1',
        title: 'New Hospital Registration',
        message: 'St. Mary General Hospital submitted verification request.',
        timeAgo: '10m ago',
        icon: FontAwesomeIcons.hospital,
        iconBgColor: Color(0xFFEEF2FF),
        iconColor: AppColors.primary,
        isUnread: true,
      ),
      const NotificationModel(
        id: '2',
        title: 'Emergency Assessment Alert',
        message: 'High risk triage assessment reported in Kano district.',
        timeAgo: '25m ago',
        icon: FontAwesomeIcons.triangleExclamation,
        iconBgColor: Color(0xFFFEF2F2),
        iconColor: Color(0xFFEF4444),
        isUnread: true,
      ),
      const NotificationModel(
        id: '3',
        title: 'Health Professional Verified',
        message: 'Dr. Sarah Johnson account verified as Midwife.',
        timeAgo: '1h ago',
        icon: FontAwesomeIcons.userDoctor,
        iconBgColor: Color(0xFFECFDF5),
        iconColor: Color(0xFF10B981),
        isUnread: true,
      ),
      const NotificationModel(
        id: '4',
        title: 'System Maintenance',
        message: 'Platform maintenance scheduled for 12:00 AM UTC.',
        timeAgo: '3h ago',
        icon: FontAwesomeIcons.gear,
        iconBgColor: Color(0xFFFFF7ED),
        iconColor: Color(0xFFF59E0B),
        isUnread: false,
      ),
    ]);
  }

  void markAllAsRead() {
    notifications.assignAll(
      notifications.map((item) => item.copyWith(isUnread: false)).toList(),
    );
  }

  void toggleNotificationRead(String id) {
    notifications.assignAll(
      notifications.map((item) {
        if (item.id == id) {
          return item.copyWith(isUnread: !item.isUnread);
        }
        return item;
      }).toList(),
    );
  }
}
