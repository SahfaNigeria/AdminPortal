import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:material_ui/material_ui.dart';

class HospitalPageController extends GetxController {
  final allHospitals = <HospitalModel>[].obs;
  final filteredHospitals = <HospitalModel>[].obs;
  final isSearchActive = false.obs;
  final isSearchLoading = false.obs;
  final isLoadingStats = false.obs;
  final selectedStatusFilter = 'All'.obs; // 'All', 'Approved', 'Pending'

  late TextEditingController searchController;
  final updatingHospitalIds = <String>{}.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _hospitalsSubscription;

  // Stats getters from Firestore data
  int get totalHospitals => allHospitals.length;
  int get approvedHospitals => allHospitals.where((h) => h.status).length;
  int get pendingHospitals => allHospitals.where((h) => !h.status).length;

  @override
  void onInit() {
    searchController = TextEditingController();
    _subscribeToHospitals();
    super.onInit();
  }

  @override
  void onClose() {
    _hospitalsSubscription?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// Real-time subscription to hospitals collection in Firestore
  void _subscribeToHospitals() {
    isLoadingStats.value = true;
    _hospitalsSubscription = FirebaseReference.hospitals.snapshots().listen(
      (snapshot) {
        final hospitals = snapshot.docs
            .map((doc) => HospitalModel.fromFirestore(doc))
            .toList();
        allHospitals.assignAll(hospitals);
        isLoadingStats.value = false;

        // Re-apply filter if active to keep search/filter list in sync
        if (isSearchActive.value) {
          filterHospitals();
        }
      },
      onError: (error) {
        isLoadingStats.value = false;
        FirebaseError.handle(error);
      },
    );
  }

  /// Sets status filter ('All', 'Approved', 'Pending') and updates results
  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
    filterHospitals();
  }

  /// Filters hospitals based on search query and status filter
  void filterHospitals([String? query]) {
    final searchQuery = (query ?? searchController.text).trim().toLowerCase();
    final statusFilter = selectedStatusFilter.value;

    if (searchQuery.isEmpty && statusFilter == 'All') {
      filteredHospitals.clear();
      isSearchActive.value = false;
      return;
    }

    final results = allHospitals.where((hospital) {
      final matchesStatus = statusFilter == 'All' ||
          (statusFilter == 'Approved' && hospital.status) ||
          (statusFilter == 'Pending' && !hospital.status);

      final matchesQuery = searchQuery.isEmpty ||
          hospital.name.toLowerCase().contains(searchQuery) ||
          hospital.type.toLowerCase().contains(searchQuery) ||
          hospital.district.toLowerCase().contains(searchQuery) ||
          hospital.address.toLowerCase().contains(searchQuery) ||
          hospital.phoneNumber.toLowerCase().contains(searchQuery);

      return matchesStatus && matchesQuery;
    }).toList();

    filteredHospitals.assignAll(results);
    isSearchActive.value = true;
  }

  Future<void> searchHospitals([String? query]) async {
    filterHospitals(query);
  }

  void clearSearch() {
    searchController.clear();
    selectedStatusFilter.value = 'All';
    filteredHospitals.clear();
    isSearchActive.value = false;
  }

  Future<bool> updateApproval(bool approve, String hospitalId) async {
    try {
      updatingHospitalIds.add(hospitalId);
      final updateData = <String, dynamic>{
        'status': approve,
      };
      if (approve) {
        updateData['verifiedAt'] = FieldValue.serverTimestamp();
      }
      await FirebaseReference.hospitals.doc(hospitalId).update(updateData);

      final index = filteredHospitals.indexWhere(
        (hospital) => hospital.id == hospitalId,
      );
      if (index != -1) {
        filteredHospitals[index] = filteredHospitals[index].copyWith(
          status: approve,
          verifiedAt: approve
              ? DateTime.now()
              : filteredHospitals[index].verifiedAt,
        );
      }

      return true;
    } catch (e) {
      FirebaseError.handle(e);
      return false;
    } finally {
      updatingHospitalIds.remove(hospitalId);
    }
  }
}

