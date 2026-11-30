import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/emergency_assessment_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:material_ui/material_ui.dart';

class EmergencyAssessmentsController extends GetxController {
  static const List<String> statuses = [
    'pending_review',
    'in_progress',
    'resolved',
  ];

  final assessments = <EmergencyAssessmentModel>[].obs;
  final userProfiles = <String, MothersModel>{}.obs;
  final updatingIds = <String>{}.obs;
  final isLoading = true.obs;
  final loadError = RxnString();
  final searchQuery = ''.obs;
  final selectedStatusFilter = 'All'.obs;
  final TextEditingController searchController = TextEditingController();

  final Set<String> _loadedUserIds = {};
  final Set<String> _fetchingUserIds = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  int get totalCount => assessments.length;

  int get urgentCount =>
      assessments.where((assessment) => assessment.isEmergency == true).length;

  int get pendingCount => assessments
      .where((assessment) => _statusOf(assessment) == 'pending_review')
      .length;

  int get resolvedCount => assessments
      .where((assessment) => _statusOf(assessment) == 'resolved')
      .length;

  List<EmergencyAssessmentModel> get filteredAssessments {
    final query = searchQuery.value.trim().toLowerCase();
    final statusFilter = selectedStatusFilter.value;

    return assessments.where((assessment) {
      final status = _statusOf(assessment);
      if (statusFilter != 'All' && status != statusFilter) return false;

      final profile =
          assessment.userId == null ? null : userProfiles[assessment.userId];
      if (query.isEmpty) return true;

      return (assessment.patientName ?? '').toLowerCase().contains(query) ||
          (assessment.userId ?? '').toLowerCase().contains(query) ||
          assessment.id.toLowerCase().contains(query) ||
          (assessment.otherConcerns ?? '').toLowerCase().contains(query) ||
          (profile?.fullName ?? '').toLowerCase().contains(query) ||
          (profile?.email ?? '').toLowerCase().contains(query) ||
          (profile?.phoneNumber ?? '').toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    _subscribeToAssessments();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  MothersModel? userFor(EmergencyAssessmentModel assessment) {
    final userId = assessment.userId;
    return userId == null ? null : userProfiles[userId];
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
  }

  void retryLoading() {
    _subscription?.cancel();
    _subscribeToAssessments();
  }

  Future<void> updateStatus(
    EmergencyAssessmentModel assessment,
    String status,
  ) async {
    if (!statuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Unsupported status');
    }
    if (updatingIds.contains(assessment.id)) return;

    updatingIds.add(assessment.id);
    try {
      await FirebaseReference.emergencyAssessments
          .doc(assessment.id)
          .update({'status': status});
      AppToast.success('Emergency status updated.');
    } catch (error) {
      FirebaseError.handle(error);
    } finally {
      updatingIds.remove(assessment.id);
    }
  }

  void _subscribeToAssessments() {
    isLoading.value = true;
    loadError.value = null;
    _subscription = FirebaseReference.emergencyAssessments.snapshots().listen(
      (snapshot) {
        final items =
            snapshot.docs.map(EmergencyAssessmentModel.fromFirestore).toList()
              ..sort((a, b) {
                final aTime = a.timestamp;
                final bTime = b.timestamp;
                if (aTime == null) return bTime == null ? 0 : 1;
                if (bTime == null) return -1;
                return bTime.compareTo(aTime);
              });

        assessments.assignAll(items);
        isLoading.value = false;
        _loadMissingUsers(items);
      },
      onError: (Object error) {
        isLoading.value = false;
        loadError.value = FirebaseError.handle(error);
      },
    );
  }

  void _loadMissingUsers(List<EmergencyAssessmentModel> items) {
    final userIds = items
        .map((assessment) => assessment.userId)
        .whereType<String>()
        .where((id) =>
            id.isNotEmpty &&
            !_loadedUserIds.contains(id) &&
            !_fetchingUserIds.contains(id))
        .toSet()
        .toList(growable: false);

    for (var start = 0; start < userIds.length; start += 30) {
      final end = start + 30 < userIds.length ? start + 30 : userIds.length;
      final batch = userIds.sublist(start, end);
      _fetchingUserIds.addAll(batch);
      _loadUserBatch(batch);
    }
  }

  Future<void> _loadUserBatch(List<String> userIds) async {
    try {
      final snapshot = await FirebaseReference.mothers
          .where(FieldPath.documentId, whereIn: userIds)
          .get();
      final profiles = <String, MothersModel>{};
      for (final document in snapshot.docs) {
        profiles[document.id] = MothersModel.fromFirestore(document);
      }

      userProfiles.addAll(profiles);
      _loadedUserIds.addAll(userIds);
    } catch (error) {
      FirebaseError.handle(error);
    } finally {
      _fetchingUserIds.removeAll(userIds);
    }
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending_review':
        return 'Pending review';
      case 'in_progress':
        return 'In progress';
      case 'resolved':
        return 'Resolved';
      default:
        return status
            .split('_')
            .map((word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}')
            .join(' ');
    }
  }

  String _statusOf(EmergencyAssessmentModel assessment) {
    final status = assessment.status?.trim();
    return status == null || status.isEmpty ? 'pending_review' : status;
  }
}
