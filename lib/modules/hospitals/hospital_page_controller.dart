import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:material_ui/material_ui.dart';

class HospitalPageController extends GetxController {
  final allHospitals = <HospitalModel>[].obs;
  final searchQuery = ''.obs;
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

  bool get isSearchActive =>
      searchQuery.value.isNotEmpty || selectedStatusFilter.value != 'All';

  /// Reactive getter for displayed hospitals matching search and status filters
  List<HospitalModel> get displayHospitals {
    final query = searchQuery.value.toLowerCase();
    final statusFilter = selectedStatusFilter.value;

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

      return matchesStatus && matchesQuery;
    }).toList();
  }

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
  }

  /// Filters hospitals based on search query
  void filterHospitals([String? query]) {
    searchQuery.value = (query ?? searchController.text).trim();
  }

  Future<void> searchHospitals([String? query]) async {
    filterHospitals(query);
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
  }

  Future<bool> updateApproval(bool approve, String hospitalId) async {
    try {
      updatingHospitalIds.add(hospitalId);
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
      }

      AppToast.success(
        approve
            ? 'Hospital approved successfully!'
            : 'Hospital status changed to pending.',
      );

      return true;
    } catch (e) {
      FirebaseError.handle(e);
      return false;
    } finally {
      updatingHospitalIds.remove(hospitalId);
    }
  }
}
