import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/health_professionals.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:material_ui/material_ui.dart';

class HealthProfessionalController extends GetxController {
  final allHealthProfessionals = <HealthProfessionalsModel>[].obs;
  final filteredHealthProfessionals = <HealthProfessionalsModel>[].obs;
  final isSearchActive = false.obs;
  final isSearchLoading = false.obs;
  final isLoadingStats = false.obs;
  final sendingPasswordResetIds = <String>{}.obs;
  final selectedCountry = RxnString();
  final selectedStatusFilter = 'All'.obs; // 'All', 'Approved', 'Pending'

  late TextEditingController searchController;
  final updatingProfessionalIds = <String>{}.obs;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _professionalsSubscription;
  Map<String, int> _cachedCountryCounts = {};
  int _countryCountsProfessionalLength = -1;

  // Stats getters from Firestore data
  int get totalProfessionals => allHealthProfessionals.length;
  int get approvedProfessionals =>
      allHealthProfessionals.where((hp) => hp.approved).length;
  int get pendingProfessionals =>
      allHealthProfessionals.where((hp) => !hp.approved).length;
  int get totalFacilities => allHealthProfessionals
      .map((hp) => hp.healthFacility.trim())
      .where((f) => f.isNotEmpty)
      .toSet()
      .length;
  Map<String, int> get countryCounts {
    if (_countryCountsProfessionalLength != allHealthProfessionals.length) {
      _updateCountryCounts();
    }
    return _cachedCountryCounts;
  }

  void _updateCountryCounts() {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final professional in allHealthProfessionals) {
      final country = professional.countryValue.trim();
      if (country.isEmpty) {
        continue;
      }

      final countryKey = country.toLowerCase();
      countryNames.putIfAbsent(countryKey, () => country);
      counts[countryKey] = (counts[countryKey] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    _cachedCountryCounts = Map.fromEntries(
      entries.map((entry) => MapEntry(countryNames[entry.key]!, entry.value)),
    );
    _countryCountsProfessionalLength = allHealthProfessionals.length;
  }

  @override
  void onInit() {
    searchController = TextEditingController();
    _subscribeToProfessionals();
    super.onInit();
  }

  @override
  void onClose() {
    _professionalsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Real-time subscription to healthProfessionals collection in Firestore
  void _subscribeToProfessionals() {
    isLoadingStats.value = true;
    _professionalsSubscription =
        FirebaseReference.healthProfessionals.snapshots().listen(
      (snapshot) {
        final items = snapshot.docs
            .map((doc) => HealthProfessionalsModel.fromFirestore(doc))
            .toList();
        allHealthProfessionals.assignAll(items);
        _updateCountryCounts();
        isLoadingStats.value = false;

        if (isSearchActive.value) {
          filterHealthProfessionals();
        }
      },
      onError: (error) {
        isLoadingStats.value = false;
        FirebaseError.handle(error);
      },
    );
  }

  void setSelectedCountry(String? country) {
    selectedCountry.value = country;
    filterHealthProfessionals();
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
    filterHealthProfessionals();
  }

  void filterHealthProfessionals([String? query]) {
    final searchQuery = (query ?? searchController.text).trim().toLowerCase();
    final countryQuery = selectedCountry.value?.trim().toLowerCase() ?? '';
    final statusFilter = selectedStatusFilter.value;

    if (searchQuery.isEmpty && countryQuery.isEmpty && statusFilter == 'All') {
      filteredHealthProfessionals.clear();
      isSearchActive.value = false;
      return;
    }

    final results = allHealthProfessionals.where((professional) {
      final matchesSearch = searchQuery.isEmpty ||
          professional.fullName.toLowerCase().contains(searchQuery) ||
          professional.qualificationNumber
              .toLowerCase()
              .contains(searchQuery) ||
          professional.email.toLowerCase().contains(searchQuery) ||
          professional.phoneNumber.toLowerCase().contains(searchQuery) ||
          professional.healthFacility.toLowerCase().contains(searchQuery) ||
          professional.professional.toLowerCase().contains(searchQuery);

      final matchesCountry = countryQuery.isEmpty ||
          professional.countryValue.trim().toLowerCase() == countryQuery;

      final matchesStatus = statusFilter == 'All' ||
          (statusFilter == 'Approved' && professional.approved) ||
          (statusFilter == 'Pending' && !professional.approved);

      return matchesSearch && matchesCountry && matchesStatus;
    }).toList();

    filteredHealthProfessionals.assignAll(results);
    isSearchActive.value = true;
  }

  Future<void> searchHealthProfessionals([String? query]) async {
    filterHealthProfessionals(query);
  }

  void clearFilter() {
    searchController.clear();
    selectedCountry.value = null;
    selectedStatusFilter.value = 'All';
    filteredHealthProfessionals.clear();
    isSearchActive.value = false;
  }

  Future<bool> updateApproval(bool approve, String midwifeId) async {
    try {
      updatingProfessionalIds.add(midwifeId);
      await FirebaseReference.healthProfessionals.doc(midwifeId).update({
        'approved': approve,
      });

      final index = filteredHealthProfessionals.indexWhere(
        (professional) => professional.midWifeId == midwifeId,
      );
      if (index != -1) {
        filteredHealthProfessionals[index] =
            filteredHealthProfessionals[index].copyWith(approved: approve);
      }

      return true;
    } catch (e) {
      FirebaseError.handle(e);
      return false;
    } finally {
      updatingProfessionalIds.remove(midwifeId);
    }
  }

  Future<void> sendPasswordResetLink(
    String professionalId,
    String email,
  ) async {
    final resetEmail = email.trim();
    if (resetEmail.isEmpty) {
      AppToast.error('This user does not have an email address.');
      return;
    }
    if (sendingPasswordResetIds.contains(professionalId)) {
      return;
    }

    sendingPasswordResetIds.add(professionalId);
    try {
      await FirebaseReference.firebaseAuth
          .sendPasswordResetEmail(email: resetEmail);
      AppToast.success('Password reset link sent to $resetEmail.');
    } catch (error) {
      FirebaseError.handle(error);
    } finally {
      sendingPasswordResetIds.remove(professionalId);
    }
  }
}
