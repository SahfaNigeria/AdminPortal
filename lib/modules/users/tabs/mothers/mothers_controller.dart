import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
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
    _subscribeToMothers();
    super.onInit();
  }

  @override
  void onClose() {
    _mothersSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Real-time subscription to mothers collection in Firestore
  void _subscribeToMothers() {
    isLoadingStats.value = true;
    _mothersSubscription = FirebaseReference.mothers.snapshots().listen(
      (snapshot) {
        final items = snapshot.docs
            .map((doc) => MothersModel.fromFirestore(doc))
            .toList();
        allMothers.assignAll(items);
        _updateCountryCounts(items.map((mother) => mother.countryValue));
        isLoadingStats.value = false;

        if (isSearchActive.value) {
          filterMothers();
        }
      },
      onError: (error) {
        isLoadingStats.value = false;
        FirebaseError.handle(error);
      },
    );
  }

  void _updateCountryCounts(Iterable<String> countries) {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final value in countries) {
      final country = value.trim();
      if (country.isEmpty) continue;

      final key = country.toLowerCase();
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
    selectedCountry.value = country;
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
          mother.countryValue.trim().toLowerCase() == countryQuery;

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
