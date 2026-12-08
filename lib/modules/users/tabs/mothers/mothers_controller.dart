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
  final isLoadingStats = false.obs;
  final sendingPasswordResetIds = <String>{}.obs;
  final selectedCountry = RxnString();
  final countryCounts = <String, int>{}.obs;
  final selectedHospitalFilter = 'All'.obs; // 'All', 'Assigned', 'Unassigned'

  late TextEditingController searchController;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _mothersSubscription;
  final _mothersSubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  Worker? _accessWorker;
  AdminModel? _currentAdmin;
  int _scopeGeneration = 0;

  bool get _isSuperAdmin => _currentAdmin?.isSuperAdmin ?? false;

  // Stats getters from Firestore data
  int get totalMothers => allMothers.length;
  int get mothersWithHospital =>
      allMothers.where((m) => m.hospital.trim().isNotEmpty).length;
  int get mothersWithEmail =>
      allMothers.where((m) => m.email.trim().isNotEmpty).length;
  int get totalCountries => allMothers
      .map((m) => m.countryValue.trim())
      .where((c) => c.isNotEmpty)
      .toSet()
      .length;

  @override
  void onInit() {
    searchController = TextEditingController();
    super.onInit();
    unawaited(_initializeCountryAccess());
  }

  @override
  void onClose() {
    _mothersSubscription?.cancel();
    for (final subscription in _mothersSubscriptions) {
      subscription.cancel();
    }
    _mothersSubscriptions.clear();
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
    _mothersSubscription?.cancel();
    _mothersSubscription = null;
    for (final subscription in _mothersSubscriptions) {
      subscription.cancel();
    }
    _mothersSubscriptions.clear();

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_isSuperAdmin && _currentAdmin!.accessibleCountries.isEmpty)) {
      allMothers.clear();
      filteredMothers.clear();
      _updateCountryCounts([]);
      isLoadingStats.value = false;
      return;
    }

    final chunkSnapshots =
        <Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>>[];
    final superAdminSnapshots =
        <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};

    void publish() {
      final mergedSnapshots =
          <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      mergedSnapshots.addAll(superAdminSnapshots);
      for (final chunk in chunkSnapshots) {
        mergedSnapshots.addAll(chunk);
      }
      final items = mergedSnapshots.values
          .map((doc) => MothersModel.fromFirestore(doc))
          .where((mother) => CountryAccessQuery.documentMatchesAccess(
                admin: _currentAdmin,
                country: mother.countryValue,
              ))
          .toList();
      allMothers.assignAll(items);
      _updateCountryCounts(items.map((mother) => mother.countryValue));
      isLoadingStats.value = false;
      if (isSearchActive.value) filterMothers();
    }

    if (_isSuperAdmin) {
      _mothersSubscription =
          FirebaseReference.mothers.snapshots().listen((snapshot) {
        if (generation != _scopeGeneration || isClosed) return;
        superAdminSnapshots
          ..clear()
          ..addEntries(snapshot.docs.map((doc) => MapEntry(doc.id, doc)));
        publish();
      }, onError: (error) {
        if (generation != _scopeGeneration || isClosed) return;
        isLoadingStats.value = false;
        FirebaseError.handle(error);
      });
      return;
    }

    final queries = CountryAccessQuery.buildCountryQueries(
      collection: FirebaseReference.mothers,
      countries: _currentAdmin!.accessibleCountries,
    );
    for (final query in queries) {
      final chunkSnapshot =
          <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      chunkSnapshots.add(chunkSnapshot);
      final subscription = query.snapshots().listen(
        (snapshot) {
          if (generation != _scopeGeneration || isClosed) return;
          chunkSnapshot
            ..clear()
            ..addEntries(snapshot.docs.map((doc) => MapEntry(doc.id, doc)));
          publish();
        },
        onError: (error) {
          if (generation != _scopeGeneration || isClosed) return;
          isLoadingStats.value = false;
          FirebaseError.handle(error);
        },
      );
      _mothersSubscriptions.add(subscription);
    }
  }

  void _updateCountryCounts(Iterable<String> countries) {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final value in countries) {
      final country = value.trim();
      if (country.isEmpty) continue;

      final key = AdminModel.normalizeCountryName(country);
      countryNames.putIfAbsent(key, () => country);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    countryCounts.assignAll(
      Map.fromEntries(
        entries.map(
          (entry) => MapEntry(countryNames[entry.key]!, entry.value),
        ),
      ),
    );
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
    filterMothers(query);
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
      AppToast.success('Password reset link sent to $resetEmail.');
    } catch (error) {
      FirebaseError.handle(error);
    } finally {
      sendingPasswordResetIds.remove(motherId);
    }
  }
}
