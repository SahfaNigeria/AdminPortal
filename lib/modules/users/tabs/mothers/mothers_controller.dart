import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:jambomama_nigeria_admin_portal/modules/profile/access/admin_access_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/model/mothers_model.dart';

class MothersController extends GetxController {
  final allMothers = <MothersModel>[].obs;
  final filteredMothers = <MothersModel>[].obs;
  final isSearchActive = false.obs;
  final isSearchLoading = false.obs;
  final isLoadingStats = true.obs;
  final loadError = RxnString();
  final sendingPasswordResetIds = <String>{}.obs;
  final selectedCountry = RxnString();
  final selectedHospitalFilter = 'All'.obs; // 'All', 'Assigned', 'Unassigned'

  late TextEditingController searchController;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _mothersSubscription;
  Worker? _accessWorker;
  AdminModel? _currentAdmin;
  int _scopeGeneration = 0;
  Map<String, int> _cachedCountryCounts = {};
  int _countryCountsMothersLength = -1;
  int _statsMothersLength = -1;
  int _cachedTotalMothers = 0;
  int _cachedMothersWithHospital = 0;
  int _cachedMothersWithEmail = 0;
  int _cachedTotalCountries = 0;

  bool get _isSuperAdmin => _currentAdmin?.isSuperAdmin ?? false;

  // Stats getters from Firestore data
  void _ensureCachedStats() {
    if (_statsMothersLength != allMothers.length) {
      _updateCachedData();
    }
  }

  int get totalMothers {
    _ensureCachedStats();
    return _cachedTotalMothers;
  }

  int get mothersWithHospital {
    _ensureCachedStats();
    return _cachedMothersWithHospital;
  }

  int get mothersWithEmail {
    _ensureCachedStats();
    return _cachedMothersWithEmail;
  }

  int get totalCountries {
    _ensureCachedStats();
    return _cachedTotalCountries;
  }

  Map<String, int> get countryCounts {
    if (_countryCountsMothersLength != allMothers.length) {
      _updateCountryCounts();
    }
    return _cachedCountryCounts;
  }

  @override
  void onInit() {
    searchController = TextEditingController();
    super.onInit();
    unawaited(_initializeCountryAccess());
  }

  @override
  void onClose() {
    _mothersSubscription?.cancel();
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
    _subscribeToMothers();

    _accessWorker = ever<AdminModel?>(access.admin, (admin) {
      if (admin?.id == _currentAdmin?.id &&
          admin?.updatedAt == _currentAdmin?.updatedAt &&
          admin?.assignedCountries.join('|') ==
              _currentAdmin?.assignedCountries.join('|') &&
          admin?.country == _currentAdmin?.country &&
          admin?.accountType == _currentAdmin?.accountType &&
          admin?.isApproved == _currentAdmin?.isApproved) {
        return;
      }
      _currentAdmin = admin;
      _subscribeToMothers();
    });
  }

  /// Real-time subscription to mothers collection in Firestore
  void _subscribeToMothers() {
    final generation = ++_scopeGeneration;
    isLoadingStats.value = true;
    loadError.value = null;
    _mothersSubscription?.cancel();
    _mothersSubscription = null;

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_isSuperAdmin && _currentAdmin!.accessibleCountries.isEmpty)) {
      allMothers.clear();
      filteredMothers.clear();
      _updateCachedData();
      isLoadingStats.value = false;
      loadError.value = null;
      return;
    }

    _mothersSubscription =
        FirebaseReference.mothers.snapshots().listen((snapshot) {
      if (generation != _scopeGeneration || isClosed) return;
      final items = snapshot.docs
          .map((doc) => MothersModel.fromFirestore(doc))
          .where((mother) => CountryAccessQuery.documentMatchesAccess(
                admin: _currentAdmin,
                country: mother.countryValue,
              ))
          .toList();
      allMothers.assignAll(items);
      _updateCachedData();
      isLoadingStats.value = false;
      loadError.value = null;
      if (isSearchActive.value) filterMothers();
    }, onError: (error) {
      if (generation != _scopeGeneration || isClosed) return;
      isLoadingStats.value = false;
      loadError.value = FirebaseError.handle(error);
    });
  }

  void retryLoading() => _subscribeToMothers();

  void _updateCachedData() {
    _cachedTotalMothers = allMothers.length;
    _cachedMothersWithHospital =
        allMothers.where((mother) => mother.hospital.trim().isNotEmpty).length;
    _cachedMothersWithEmail =
        allMothers.where((mother) => mother.email.trim().isNotEmpty).length;
    _cachedTotalCountries = allMothers
        .map((mother) => mother.countryValue.trim())
        .where((country) => country.isNotEmpty)
        .map(AdminModel.normalizeCountryName)
        .toSet()
        .length;
    _statsMothersLength = allMothers.length;
    _updateCountryCounts();
  }

  void _updateCountryCounts() {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final mother in allMothers) {
      final country = mother.countryValue.trim();
      if (country.isEmpty) continue;

      final key = AdminModel.normalizeCountryName(country);
      countryNames.putIfAbsent(key, () => country);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    _cachedCountryCounts = Map.fromEntries(
      entries.map(
        (entry) => MapEntry(countryNames[entry.key]!, entry.value),
      ),
    );
    _countryCountsMothersLength = allMothers.length;
  }

  void setSelectedCountry(String? country) {
    if (country != null &&
        !_isSuperAdmin &&
        _currentAdmin != null &&
        !_currentAdmin!.accessibleCountries.any(
          (accessible) => AdminModel.countryMatches(accessible, country),
        )) {
      selectedCountry.value = null;
    } else {
      selectedCountry.value = country;
    }
    filterMothers();
  }

  void setHospitalFilter(String filter) {
    selectedHospitalFilter.value = filter;
    filterMothers();
  }

  void filterMothers([String? query]) {
    final searchQuery = (query ?? searchController.text).trim().toLowerCase();
    final countryQuery = selectedCountry.value?.trim().toLowerCase() ?? '';
    final hospitalFilter = selectedHospitalFilter.value;

    if (searchQuery.isEmpty &&
        countryQuery.isEmpty &&
        hospitalFilter == 'All') {
      filteredMothers.clear();
      isSearchActive.value = false;
      return;
    }

    final results = allMothers.where((mother) {
      final matchesSearch = searchQuery.isEmpty ||
          mother.fullName.toLowerCase().contains(searchQuery) ||
          mother.motherId.toLowerCase().contains(searchQuery) ||
          mother.email.toLowerCase().contains(searchQuery) ||
          mother.phoneNumber.toLowerCase().contains(searchQuery) ||
          mother.hospital.toLowerCase().contains(searchQuery);

      final matchesCountry = countryQuery.isEmpty ||
          AdminModel.countryMatches(
            mother.countryValue,
            selectedCountry.value,
          );

      final hasHospital = mother.hospital.trim().isNotEmpty;
      final matchesHospital = hospitalFilter == 'All' ||
          (hospitalFilter == 'Assigned' && hasHospital) ||
          (hospitalFilter == 'Unassigned' && !hasHospital);

      return matchesSearch && matchesCountry && matchesHospital;
    }).toList();

    filteredMothers.assignAll(results);
    isSearchActive.value = true;
  }

  Future<void> searchMothers([String? query]) async {
    if (isSearchLoading.value) return;
    isSearchLoading.value = true;
    try {
      await Future<void>.delayed(Duration.zero);
      if (!isClosed) filterMothers(query);
    } finally {
      if (!isClosed) isSearchLoading.value = false;
    }
  }

  void clearFilter() {
    searchController.clear();
    selectedCountry.value = null;
    selectedHospitalFilter.value = 'All';
    filteredMothers.clear();
    isSearchActive.value = false;
  }

  Future<void> sendPasswordResetLink(String motherId, String email) async {
    final resetEmail = email.trim();
    if (resetEmail.isEmpty) {
      AppToast.error('This user does not have an email address.');
      return;
    }
    if (sendingPasswordResetIds.contains(motherId)) {
      return;
    }

    sendingPasswordResetIds.add(motherId);
    try {
      await FirebaseReference.firebaseAuth
          .sendPasswordResetEmail(email: resetEmail);
      if (!isClosed) {
        AppToast.success('Password reset link sent to $resetEmail.');
      }
    } catch (error) {
      if (!isClosed) {
        FirebaseError.handle(error);
      }
    } finally {
      if (!isClosed) {
        sendingPasswordResetIds.remove(motherId);
      }
    }
  }
}
