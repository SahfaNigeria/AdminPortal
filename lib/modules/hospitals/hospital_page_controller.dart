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

  late TextEditingController searchController;
  final updatingHospitalIds = <String>{}.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _hospitalsSubscription;
  final _hospitalsCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  Worker? _accessWorker;
  AdminModel? _currentAdmin;
  int _scopeGeneration = 0;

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
          admin?.country == _currentAdmin?.country &&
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
            _currentAdmin!.accessibleCountries.isEmpty)) {
      allHospitals.clear();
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
      countries: _currentAdmin!.accessibleCountries,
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
