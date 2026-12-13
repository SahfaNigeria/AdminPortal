import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/modules/profile/access/admin_access_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';
import 'package:material_ui/material_ui.dart';

class HospitalPageController extends GetxController {
  final allHospitals = <HospitalModel>[].obs;
  final searchQuery = ''.obs;
  final isSearchLoading = false.obs;
  final isLoadingStats = true.obs;
  final loadError = RxnString();
  final selectedStatusFilter = 'All'.obs; // 'All', 'Approved', 'Pending'
  final selectedCountry = RxnString();

  late TextEditingController searchController;
  final updatingHospitalIds = <String>{}.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _hospitalsSubscription;
  final _hospitalsCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  Worker? _accessWorker;
  AdminModel? _currentAdmin;
  int _scopeGeneration = 0;
  int _cachedHospitalsLength = -1;
  int _cachedApprovedHospitals = 0;
  int _cachedPendingHospitals = 0;

  // Stats getters from Firestore data
  void _ensureCachedStats() {
    if (_cachedHospitalsLength != allHospitals.length) {
      _cachedHospitalsLength = allHospitals.length;
      _cachedApprovedHospitals =
          allHospitals.where((hospital) => hospital.status).length;
      _cachedPendingHospitals =
          allHospitals.where((hospital) => !hospital.status).length;
    }
  }

  int get totalHospitals {
    _ensureCachedStats();
    return allHospitals.length;
  }

  int get approvedHospitals {
    _ensureCachedStats();
    return _cachedApprovedHospitals;
  }

  int get pendingHospitals {
    _ensureCachedStats();
    return _cachedPendingHospitals;
  }

  Map<String, int> get countryCounts {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final hospital in allHospitals) {
      final country = hospital.countryValue?.trim() ?? '';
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

  void _invalidateCachedStats() {
    _cachedHospitalsLength = -1;
  }

  bool get isSearchActive =>
      searchQuery.value.isNotEmpty ||
      selectedStatusFilter.value != 'All' ||
      selectedCountry.value != null;

  /// Reactive getter for displayed hospitals matching search and status filters
  List<HospitalModel> get displayHospitals {
    final query = searchQuery.value.toLowerCase();
    final statusFilter = selectedStatusFilter.value;
    final countryFilter = selectedCountry.value;

    return allHospitals.where((hospital) {
      final matchesStatus = statusFilter == 'All' ||
          (statusFilter == 'Approved' && hospital.status) ||
          (statusFilter == 'Pending' && !hospital.status);

      final matchesQuery = query.isEmpty ||
          hospital.name.toLowerCase().contains(query) ||
          hospital.type.toLowerCase().contains(query) ||
          hospital.district.toLowerCase().contains(query) ||
          hospital.address.toLowerCase().contains(query) ||
          hospital.phoneNumber.toLowerCase().contains(query);

      final matchesCountry = countryFilter == null ||
          AdminModel.countryMatches(hospital.countryValue, countryFilter);

      return matchesStatus && matchesQuery && matchesCountry;
    }).toList();
  }

  @override
  void onInit() {
    searchController = TextEditingController();
    super.onInit();
    unawaited(_initializeCountryAccess());
  }

  @override
  void onClose() {
    _hospitalsSubscription?.cancel();
    for (final subscription in _hospitalsCountrySubscriptions) {
      subscription.cancel();
    }
    _accessWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  Future<void> _initializeCountryAccess() async {
    final access = Get.isRegistered<AdminAccessController>()
        ? Get.find<AdminAccessController>()
        : Get.put(AdminAccessController());
    await access.refreshCurrentAdmin();
    _currentAdmin = access.admin.value;
    _subscribeToHospitals();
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
      _subscribeToHospitals();
    });
  }

  /// Real-time subscription to hospitals collection in Firestore
  void _subscribeToHospitals() {
    final generation = ++_scopeGeneration;
    isLoadingStats.value = true;
    loadError.value = null;
    _hospitalsSubscription?.cancel();
    _hospitalsSubscription = null;
    for (final subscription in _hospitalsCountrySubscriptions) {
      subscription.cancel();
    }
    _hospitalsCountrySubscriptions.clear();

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_currentAdmin!.isSuperAdmin &&
            _currentAdmin!.assignedCountries.isEmpty)) {
      allHospitals.clear();
      _invalidateCachedStats();
      isLoadingStats.value = false;
      loadError.value = null;
      return;
    }

    if (_currentAdmin!.isSuperAdmin) {
      _hospitalsSubscription = FirebaseReference.hospitals.snapshots().listen(
        (snapshot) {
          if (generation != _scopeGeneration || isClosed) return;
          final hospitals = snapshot.docs
              .map((doc) => HospitalModel.fromFirestore(doc))
              .toList();
          allHospitals.assignAll(hospitals);
          _invalidateCachedStats();
          isLoadingStats.value = false;
        },
        onError: (error) {
          if (generation != _scopeGeneration || isClosed) return;
          isLoadingStats.value = false;
          loadError.value = FirebaseError.handle(error);
        },
      );
      return;
    }

    final queries = CountryAccessQuery.buildCountryQueries(
      collection: FirebaseReference.hospitals,
      countries: _currentAdmin!.assignedCountries,
    );
    if (queries.isEmpty) {
      isLoadingStats.value = false;
      return;
    }

    final snapshots =
        <Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>>[];
    var pendingInitialSnapshots = queries.length;
    for (final query in queries) {
      final chunk = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      var receivedInitialSnapshot = false;
      snapshots.add(chunk);
      final subscription = query.snapshots().listen((snapshot) {
        if (generation != _scopeGeneration || isClosed) return;
        chunk
          ..clear()
          ..addEntries(snapshot.docs.map((doc) => MapEntry(doc.id, doc)));
        final merged = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
        for (final map in snapshots) {
          merged.addAll(map);
        }
        allHospitals.assignAll(
          merged.values
              .map((doc) => HospitalModel.fromFirestore(doc))
              .where((hospital) => CountryAccessQuery.documentMatchesAccess(
                    admin: _currentAdmin,
                    country: hospital.countryValue,
                  ))
              .toList(),
        );
        _invalidateCachedStats();
        if (!receivedInitialSnapshot) {
          receivedInitialSnapshot = true;
          pendingInitialSnapshots--;
          if (pendingInitialSnapshots == 0) {
            isLoadingStats.value = false;
          }
        }
      }, onError: (error) {
        if (generation != _scopeGeneration || isClosed) return;
        isLoadingStats.value = false;
        loadError.value = FirebaseError.handle(error);
      });
      _hospitalsCountrySubscriptions.add(subscription);
    }
  }

  void retryLoading() => _subscribeToHospitals();

  /// Sets status filter ('All', 'Approved', 'Pending') and updates results
  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
  }

  void setSelectedCountry(String? country) {
    selectedCountry.value = country;
  }

  /// Filters hospitals based on search query
  void filterHospitals([String? query]) {
    searchQuery.value = (query ?? searchController.text).trim();
  }

  Future<void> searchHospitals([String? query]) async {
    if (isSearchLoading.value) return;
    isSearchLoading.value = true;
    try {
      await Future<void>.delayed(Duration.zero);
      if (!isClosed) filterHospitals(query);
    } finally {
      if (!isClosed) isSearchLoading.value = false;
    }
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
    selectedCountry.value = null;
  }

  Future<bool> updateApproval(bool approve, String hospitalId) async {
    try {
      if (!isClosed) updatingHospitalIds.add(hospitalId);
      final updateData = <String, dynamic>{
        'status': approve,
        'verifiedAt': approve ? FieldValue.serverTimestamp() : null,
      };
      await FirebaseReference.hospitals.doc(hospitalId).update(updateData);

      // Optimistic local update to instantly reflect in UI
      final index = allHospitals.indexWhere((h) => h.id == hospitalId);
      if (index != -1) {
        allHospitals[index] = allHospitals[index].copyWith(
          status: approve,
          verifiedAt: approve ? DateTime.now() : null,
        );
        _invalidateCachedStats();
      }

      if (!isClosed) {
        AppToast.success(
          approve
              ? 'Hospital approved successfully!'
              : 'Hospital status changed to pending.',
        );
      }

      return true;
    } catch (e) {
      if (!isClosed) FirebaseError.handle(e);
      return false;
    } finally {
      if (!isClosed) updatingHospitalIds.remove(hospitalId);
    }
  }
}
