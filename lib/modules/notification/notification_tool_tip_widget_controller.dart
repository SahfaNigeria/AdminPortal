import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_notification_history_model.dart';
import 'package:go_router/go_router.dart';

class NotificationToolTipWidgetController extends GetxController {
  final notifications = <AdminNotificationHistoryModel>[].obs;
  final isLoading = true.obs;
  final loadError = RxnString();
  final RxString filter = 'All'.obs;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static const int _pageSize = 25;

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  @override
  void onInit() {
    super.onInit();
    _subscribe();
    _subscribeForegroundMessages();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _foregroundSubscription?.cancel();
    super.onClose();
  }

  void setFilter(String value) {
    filter.value = value;
  }

  List<AdminNotificationHistoryModel> get filteredNotifications {
    switch (filter.value) {
      case 'Unread':
        return notifications.where((item) => !item.isRead).toList();
      case 'Read':
        return notifications.where((item) => item.isRead).toList();
      case 'Emergency':
        return notifications
            .where((item) => item.priority == 'emergency')
            .toList();
      case 'Registrations':
        return notifications
            .where((item) => item.category == 'registration')
            .toList();
      case 'Approvals':
        return notifications
            .where((item) => item.category == 'approval')
            .toList();
      default:
        return notifications.toList();
    }
  }

  void _subscribe() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      loadError.value = 'Sign in to view notifications.';
      return;
    }

    final query = FirebaseFirestore.instance
        .collection('admin_notification')
        .where('recipientId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(_pageSize);

    _subscription = query.snapshots().listen(
      (snapshot) {
        notifications.assignAll(
          snapshot.docs
              .map(AdminNotificationHistoryModel.fromFirestore)
              .toList(),
        );
        isLoading.value = false;
        loadError.value = null;
      },
      onError: (Object error) {
        isLoading.value = false;
        loadError.value = error.toString();
      },
    );
  }

  void _subscribeForegroundMessages() {
    _foregroundSubscription =
        FirebaseMessaging.onMessage.listen((message) async {
      final title = message.notification?.title ??
          message.data['title']?.toString() ??
          'JamboMama notification';
      final body =
          message.notification?.body ?? message.data['body']?.toString() ?? '';
      final isEmergency = message.data['priority']?.toString() == 'emergency';
      Get.snackbar(
        title,
        body,
        snackPosition: SnackPosition.TOP,
        backgroundColor:
            isEmergency ? const Color(0xFFFFF1F2) : const Color(0xFFFFFFFF),
        colorText:
            isEmergency ? const Color(0xFF991B1B) : const Color(0xFF111827),
        duration: isEmergency
            ? const Duration(seconds: 8)
            : const Duration(seconds: 4),
      );
    });
  }

  Future<void> markAsRead(String id, {bool read = true}) async {
    await FirebaseFirestore.instance
        .collection('admin_notification')
        .doc(id)
        .update({
      'isRead': read,
      'readAt': read ? FieldValue.serverTimestamp() : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleNotificationRead(String id) async {
    final item = notifications.firstWhere((item) => item.id == id);
    await markAsRead(id, read: !item.isRead);
  }

  Future<void> markAllAsRead() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final item in notifications.where((item) => !item.isRead)) {
      batch.update(
        FirebaseFirestore.instance
            .collection('admin_notification')
            .doc(item.id),
        {
          'isRead': true,
          'readAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    }
    await batch.commit();
  }

  Future<void> openNotification(
    AdminNotificationHistoryModel item,
  ) async {
    await markAsRead(item.id);
    final destination = item.navigationDestination?.trim();
    if (destination != null && destination.isNotEmpty) {
      Get.context?.go(destination);
    }
  }
}
