import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/modules/profile/access/admin_access_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/emergency_assessment_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:jambomama_nigeria_admin_portal/modules/users/tabs/mothers/mothers_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';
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
  final selectedCountry = RxnString();
  final TextEditingController searchController = TextEditingController();

  final Set<String> _loadedUserIds = {};
  final Set<String> _fetchingUserIds = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  final _countrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  Worker? _accessWorker;
  AdminModel? _currentAdmin;
  int _scopeGeneration = 0;
  String _filteredSignature = '';
  List<EmergencyAssessmentModel> _filteredCache = const [];
  String _statsSignature = '';
  int _cachedTotal = 0;
  int _cachedUrgent = 0;
  int _cachedPending = 0;
  int _cachedResolved = 0;

  void _ensureCachedStats() {
    final signature = assessments
        .map((assessment) =>
            '${assessment.id}|${assessment.isEmergency == true}|${_statusOf(assessment)}')
        .join('~');
    if (_statsSignature == signature) return;
    _statsSignature = signature;
    _cachedTotal = assessments.length;
    _cachedUrgent = assessments
        .where((assessment) => assessment.isEmergency == true)
        .length;
    _cachedPending = assessments
        .where((assessment) => _statusOf(assessment) == 'pending_review')
        .length;
    _cachedResolved = assessments
        .where((assessment) => _statusOf(assessment) == 'resolved')
        .length;
  }

  int get totalCount {
    _ensureCachedStats();
    return _cachedTotal;
  }

  int get urgentCount {
    _ensureCachedStats();
    return _cachedUrgent;
  }

  int get pendingCount {
    _ensureCachedStats();
    return _cachedPending;
  }

  int get resolvedCount {
    _ensureCachedStats();
    return _cachedResolved;
  }

  Map<String, int> get countryCounts {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final assessment in assessments) {
      final country = _countryOf(assessment)?.trim() ?? '';
      if (country.isEmpty) continue;

      final key = AdminModel.normalizeCountryName(country);
      countryNames.putIfAbsent(key, () => country);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    return Map.fromEntries(
      entries.map((entry) => MapEntry(countryNames[entry.key]!, entry.value)),
    );
  }

  List<EmergencyAssessmentModel> get filteredAssessments {
    final query = searchQuery.value.trim().toLowerCase();
    final statusFilter = selectedStatusFilter.value;
    final countryFilter = selectedCountry.value;
    final sourceSignature = assessments
        .map((assessment) =>
            '${assessment.id}|${assessment.status}|${assessment.patientName}|${assessment.userId}|${assessment.otherConcerns}|${assessment.countryValue}')
        .join('|');
    final profileSignature = userProfiles.values
        .map((profile) =>
            '${profile.motherId}|${profile.fullName}|${profile.email}|${profile.phoneNumber}|${profile.countryValue}')
        .join('|');
    final signature =
        '$sourceSignature|$profileSignature|$query|$statusFilter|$countryFilter';
    if (_filteredSignature == signature) return _filteredCache;

    final results = assessments.where((assessment) {
      final status = _statusOf(assessment);
      if (statusFilter != 'All' && status != statusFilter) return false;
      if (countryFilter != null &&
          !AdminModel.countryMatches(_countryOf(assessment), countryFilter)) {
        return false;
      }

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
    _filteredSignature = signature;
    _filteredCache = results;
    return results;
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(_initializeCountryAccess());
  }

  @override
  void onClose() {
    _subscription?.cancel();
    for (final subscription in _countrySubscriptions) {
      subscription.cancel();
    }
    _accessWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  MothersModel? userFor(EmergencyAssessmentModel assessment) {
    final userId = assessment.userId;
    return userId == null ? null : userProfiles[userId];
  }

  String? _countryOf(EmergencyAssessmentModel assessment) {
    final assessmentCountry = assessment.countryValue?.trim() ?? '';
    return assessmentCountry.isNotEmpty
        ? assessmentCountry
        : userFor(assessment)?.countryValue;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
  }

  void setSelectedCountry(String? country) {
    selectedCountry.value = country;
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
    selectedCountry.value = null;
  }

  void retryLoading() {
    _subscription?.cancel();
    _subscribeToAssessments();
  }

  Future<void> _initializeCountryAccess() async {
    final access = Get.isRegistered<AdminAccessController>()
        ? Get.find<AdminAccessController>()
        : Get.put(AdminAccessController());
    await access.refreshCurrentAdmin();
    _currentAdmin = access.admin.value;
    _subscribeToAssessments();
    _accessWorker = ever<AdminModel?>(access.admin, (admin) {
      if (admin?.id == _currentAdmin?.id &&
          admin?.updatedAt == _currentAdmin?.updatedAt &&
          admin?.assignedCountries.join('|') ==
              _currentAdmin?.assignedCountries.join('|') &&
          admin?.accountType == _currentAdmin?.accountType &&
          admin?.isApproved == _currentAdmin?.isApproved) {
        return;
      }
      _currentAdmin = admin;
      _subscribeToAssessments();
    });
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
      if (!isClosed) AppToast.success('Emergency status updated.');
    } catch (error) {
      if (!isClosed) FirebaseError.handle(error);
    } finally {
      if (!isClosed) updatingIds.remove(assessment.id);
    }
  }

  void _subscribeToAssessments() {
    final generation = ++_scopeGeneration;
    isLoading.value = true;
    loadError.value = null;
    _subscription?.cancel();
    _subscription = null;
    for (final subscription in _countrySubscriptions) {
      subscription.cancel();
    }
    _countrySubscriptions.clear();

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_currentAdmin!.isSuperAdmin &&
            _currentAdmin!.assignedCountries.isEmpty)) {
      assessments.clear();
      userProfiles.clear();
      _loadedUserIds.clear();
      _fetchingUserIds.clear();
      isLoading.value = false;
      return;
    }

    userProfiles.clear();
    _loadedUserIds.clear();
    _fetchingUserIds.clear();
    _subscription = FirebaseReference.emergencyAssessments.snapshots().listen(
      (snapshot) {
        unawaited(_processAssessmentSnapshot(snapshot, generation));
      },
      onError: (Object error) {
        if (generation != _scopeGeneration || isClosed) return;
        isLoading.value = false;
        loadError.value = FirebaseError.handle(error);
      },
    );
  }

  Future<void> _processAssessmentSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    int generation,
  ) async {
    if (generation != _scopeGeneration || isClosed) return;

    if (Get.isRegistered<MothersController>()) {
      final mothersCtrl = Get.find<MothersController>();
      for (final mother in mothersCtrl.allMothers) {
        userProfiles[mother.motherId] = mother;
      }
    }

    final rawItems =
        snapshot.docs.map(EmergencyAssessmentModel.fromFirestore).toList();

    final missingUserIds = rawItems
        .map((a) => a.userId)
        .whereType<String>()
        .where((id) => id.trim().isNotEmpty && !userProfiles.containsKey(id))
        .toSet()
        .toList();

    if (missingUserIds.isNotEmpty) {
      await _fetchUserProfilesBatch(missingUserIds);
    }

    if (generation != _scopeGeneration || isClosed) return;

    final items = rawItems.where((assessment) {
      return CountryAccessQuery.documentMatchesAccess(
        admin: _currentAdmin,
        country: _countryOf(assessment),
      );
    }).toList()
      ..sort((a, b) {
        final aTime = a.timestamp;
        final bTime = b.timestamp;
        if (aTime == null) return bTime == null ? 0 : 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

    assessments.assignAll(items);
    isLoading.value = false;
  }

  Future<void> _fetchUserProfilesBatch(List<String> userIds) async {
    final pendingIds = userIds
        .where((id) =>
            !_loadedUserIds.contains(id) && !_fetchingUserIds.contains(id))
        .toList();
    _fetchingUserIds.addAll(pendingIds);
    for (var start = 0; start < pendingIds.length; start += 30) {
      final end =
          start + 30 < pendingIds.length ? start + 30 : pendingIds.length;
      final batch = pendingIds.sublist(start, end);
      try {
        final snapshot = await FirebaseReference.mothers
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        for (final doc in snapshot.docs) {
          userProfiles[doc.id] = MothersModel.fromFirestore(doc);
          _loadedUserIds.add(doc.id);
        }
      } catch (error) {
        if (!isClosed) FirebaseError.handle(error);
      }
    }
    _fetchingUserIds.removeAll(pendingIds);
  }

  String statusLabel(String status) {
    switch (status) {
      case 'pending_review':
        return 'Pending';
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
