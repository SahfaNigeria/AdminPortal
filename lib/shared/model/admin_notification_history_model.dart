import 'package:cloud_firestore/cloud_firestore.dart';

class AdminNotificationHistoryModel {
  final String id;
  final String title;
  final String body;
  final String type;
  final String category;
  final String priority;
  final String recipientId;
  final String? targetNationality;
  final String? referenceId;
  final String? referenceCollection;
  final String? navigationDestination;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final String deliveryStatus;
  final String? deliveryError;

  const AdminNotificationHistoryModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.category,
    required this.priority,
    required this.recipientId,
    this.targetNationality,
    this.referenceId,
    this.referenceCollection,
    this.navigationDestination,
    required this.isRead,
    this.readAt,
    this.createdAt,
    required this.deliveryStatus,
    this.deliveryError,
  });

  factory AdminNotificationHistoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    DateTime? timestamp(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return AdminNotificationHistoryModel(
      id: doc.id,
      title: data['title']?.toString() ?? '',
      body: data['body']?.toString() ?? '',
      type: data['type']?.toString() ?? 'system',
      category: data['category']?.toString() ?? 'system',
      priority: data['priority']?.toString() ?? 'normal',
      recipientId: data['recipientId']?.toString() ?? '',
      targetNationality: data['targetNationality']?.toString(),
      referenceId: data['referenceId']?.toString(),
      referenceCollection: data['referenceCollection']?.toString(),
      navigationDestination: data['navigationDestination']?.toString(),
      isRead: data['isRead'] == true,
      readAt: timestamp(data['readAt']),
      createdAt: timestamp(data['createdAt']),
      deliveryStatus: data['deliveryStatus']?.toString() ?? 'pending',
      deliveryError: data['deliveryError']?.toString(),
    );
  }
}
