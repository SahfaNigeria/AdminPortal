import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';
import 'package:material_ui/material_ui.dart';

class AdminsController extends GetxController {
  final admins = <AdminModel>[].obs;
  final isLoading = false.obs;
  final canManageAdmins = false.obs;
  final loadError = RxnString();
  final searchQuery = ''.obs;
  final isSearchActive = false.obs;
  final selectedStatusFilter = 'All'.obs; // 'All', 'Approved', 'Pending'
  final selectedRoleFilter = 'All'.obs; // 'All', 'Super Admin', 'Admin'
  final selectedCountry = RxnString();
  final updatingAdminIds = <String>{}.obs;
  final sendingPasswordResetIds = <String>{}.obs;

  final draftAccountType = AccountType.admin.obs;
  final draftIsApproved = false.obs;
  final selectedTabs = <AdminTab>[].obs;
  final draftAssignedCountries = <String>[].obs;

  late final TextEditingController searchController;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _adminsSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
      _currentAdminSubscription;
  final _adminCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  AdminModel? _currentAdmin;
  String? _currentAdminId;
  Map<String, int> _cachedCountryCounts = {};
  int _countryCountsAdminLength = -1;

  String? get currentAdminId => _currentAdminId;

  // Stats getters from Firestore data
  int get totalAdmins => admins.length;
  int get approvedAdmins => admins.where((a) => a.isApproved).length;
  int get pendingAdmins => admins.where((a) => !a.isApproved).length;
  int get superAdminsCount => admins.where((a) => a.isSuperAdmin).length;
  Map<String, int> get countryCounts {
    if (_countryCountsAdminLength != admins.length) {
      _updateCountryCounts();
    }
    return _cachedCountryCounts;
  }

  void _updateCountryCounts() {
    final countryNames = <String, String>{};
    final counts = <String, int>{};
    for (final admin in admins) {
      final country = admin.country?.trim() ?? '';
      if (country.isNotEmpty) {
        final countryKey = AdminModel.normalizeCountryName(country);
        countryNames.putIfAbsent(countryKey, () => country);
        counts[countryKey] = (counts[countryKey] ?? 0) + 1;
      }
    }
    final entries = counts.entries.toList()
      ..sort((first, second) => first.key.compareTo(second.key));
    _cachedCountryCounts = Map.fromEntries(
      entries.map(
        (entry) => MapEntry(countryNames[entry.key]!, entry.value),
      ),
    );
    _countryCountsAdminLength = admins.length;
  }

  List<AdminModel> get filteredAdmins {
    final query = searchQuery.value.toLowerCase();
    final statusFilter = selectedStatusFilter.value;
    final roleFilter = selectedRoleFilter.value;
    final countryFilter = selectedCountry.value?.trim().toLowerCase() ?? '';

    return admins.where((admin) {
      final matchesQuery = query.isEmpty ||
          admin.username.toLowerCase().contains(query) ||
          admin.email.toLowerCase().contains(query) ||
          admin.id.toLowerCase().contains(query) ||
          admin.accountType.displayName.toLowerCase().contains(query);

      final matchesStatus = statusFilter == 'All' ||
          (statusFilter == 'Approved' && admin.isApproved) ||
          (statusFilter == 'Pending' && !admin.isApproved);

      final matchesRole = roleFilter == 'All' ||
          (roleFilter == 'Super Admin' && admin.isSuperAdmin) ||
          (roleFilter == 'Admin' && !admin.isSuperAdmin);

      final matchesCountry = countryFilter.isEmpty ||
          AdminModel.countryMatches(admin.country, selectedCountry.value);

      return matchesQuery && matchesStatus && matchesRole && matchesCountry;
    }).toList();
  }

  void setSelectedCountry(String? country) {
    if (country != null &&
        _currentAdmin != null &&
        !_currentAdmin!.isSuperAdmin &&
        !_currentAdmin!.assignedCountries.any(
          (accessible) => AdminModel.countryMatches(accessible, country),
        )) {
      selectedCountry.value = null;
    } else {
      selectedCountry.value = country;
    }
    searchAdmins(searchQuery.value);
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
    searchAdmins();
  }

  void setRoleFilter(String role) {
    selectedRoleFilter.value = role;
    searchAdmins();
  }

  @override
  void onInit() {
    searchController = TextEditingController();
    super.onInit();
    loadAdmins();
  }

  Future<void> loadAdmins() async {
    isLoading.value = true;
    loadError.value = null;
    canManageAdmins.value = false;
    var listeningForAdmins = false;

    try {
      await _adminsSubscription?.cancel();
      _adminsSubscription = null;
      admins.clear();

      final currentUser = FirebaseReference.firebaseAuth.currentUser;
      if (currentUser == null) {
        loadError.value = 'Sign in to manage administrator accounts.';
        return;
      }

      _currentAdminId = currentUser.uid;
      final currentAdminSnapshot =
          await FirebaseReference.admins.doc(currentUser.uid).get();
      final currentAdmin = currentAdminSnapshot.data() == null
          ? null
          : AdminModel.fromMap(
              currentAdminSnapshot.data()!,
              id: currentAdminSnapshot.id,
            );

      if (currentAdmin == null || !currentAdmin.isApproved) {
        return;
      }

      _currentAdmin = currentAdmin;
      canManageAdmins.value = currentAdmin.isSuperAdmin;

      await _currentAdminSubscription?.cancel();
      _currentAdminSubscription =
          FirebaseReference.admins.doc(currentUser.uid).snapshots().listen(
        (snapshot) {
          final data = snapshot.data();
          if (data == null) return;
          final updated = AdminModel.fromMap(data, id: snapshot.id);
          final assignmentsChanged = updated.assignedCountries.join('|') !=
              _currentAdmin?.assignedCountries.join('|');
          final approvalChanged =
              updated.isApproved != _currentAdmin?.isApproved;
          if (assignmentsChanged || approvalChanged) {
            unawaited(loadAdmins());
          }
        },
        onError: (Object error) {
          loadError.value = FirebaseError.handle(error);
          isLoading.value = false;
        },
      );

      for (final subscription in _adminCountrySubscriptions) {
        subscription.cancel();
      }
      _adminCountrySubscriptions.clear();

      void publish(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
        final loadedAdmins = docs
            .map(
          (document) => AdminModel.fromMap(
            document.data(),
            id: document.id,
          ),
        )
            .where((admin) {
          if (admin.isSuperAdmin) return currentAdmin.isSuperAdmin;
          return CountryAccessQuery.documentMatchesAccess(
            admin: currentAdmin,
            country: admin.country,
          );
        }).toList()
          ..sort(
            (first, second) => first.username
                .toLowerCase()
                .compareTo(second.username.toLowerCase()),
          );
        admins.assignAll(loadedAdmins);
        _updateCountryCounts();
        isLoading.value = false;
        loadError.value = null;
      }

      if (currentAdmin.isSuperAdmin) {
        _adminsSubscription =
            FirebaseReference.admins.snapshots().listen((snapshot) {
          publish(snapshot.docs);
        }, onError: (Object error) {
          loadError.value = FirebaseError.handle(error);
          isLoading.value = false;
        });
      } else {
        final chunks = CountryAccessQuery.buildWhereInChunks(
          currentAdmin.assignedCountries,
        );
        if (chunks.isEmpty) {
          publish([]);
        } else {
          final subscriptionSnapshots =
              <Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>>[];
          for (final chunk in chunks) {
            for (final field in ['country', 'countryValue']) {
              final subscriptionSnapshot =
                  <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
              subscriptionSnapshots.add(subscriptionSnapshot);
              final subscription = FirebaseReference.admins
                  .where(field, whereIn: chunk)
                  .snapshots()
                  .listen((snapshot) {
                subscriptionSnapshot
                  ..clear()
                  ..addEntries(
                    snapshot.docs.map((doc) => MapEntry(doc.id, doc)),
                  );
                final merged =
                    <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
                for (final map in subscriptionSnapshots) {
                  merged.addAll(map);
                }
                publish(merged.values.toList());
              }, onError: (Object error) {
                loadError.value = FirebaseError.handle(error);
                isLoading.value = false;
              });
              _adminCountrySubscriptions.add(subscription);
            }
          }
        }
      }
      listeningForAdmins = true;
    } catch (error) {
      loadError.value = FirebaseError.handle(error);
    } finally {
      if (!listeningForAdmins) {
        isLoading.value = false;
      }
    }
  }

  void searchAdmins([String? value]) {
    final query = (value ?? searchController.text).trim().toLowerCase();
    searchQuery.value = query;
    isSearchActive.value = query.isNotEmpty ||
        selectedStatusFilter.value != 'All' ||
        selectedRoleFilter.value != 'All' ||
        selectedCountry.value != null;
  }

  void clearAdminSearch() {
    searchController.clear();
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
    selectedRoleFilter.value = 'All';
    selectedCountry.value = null;
    isSearchActive.value = false;
  }

  Future<void> sendPasswordResetLink(String adminId, String email) async {
    final resetEmail = email.trim();
    if (resetEmail.isEmpty) {
      AppToast.error('This user does not have an email address.');
      return;
    }
    if (sendingPasswordResetIds.contains(adminId)) {
      return;
    }

    sendingPasswordResetIds.add(adminId);
    try {
      await FirebaseReference.firebaseAuth
          .sendPasswordResetEmail(email: resetEmail);
      AppToast.success('Password reset link sent to $resetEmail.');
    } catch (error) {
      FirebaseError.handle(error);
    } finally {
      sendingPasswordResetIds.remove(adminId);
    }
  }

  void prepareAccessReview(AdminModel admin) {
    draftAccountType.value = admin.accountType;
    draftIsApproved.value = admin.isApproved;
    selectedTabs.assignAll(admin.accessibleTabs);
    draftAssignedCountries.assignAll(admin.assignedCountries);

    final defaultCountry = admin.country?.trim() ?? '';
    if (!admin.isSuperAdmin &&
        defaultCountry.isNotEmpty &&
        !draftAssignedCountries.any(
          (assigned) => AdminModel.countryMatches(assigned, defaultCountry),
        )) {
      draftAssignedCountries.add(defaultCountry);
    }
  }

  void setDraftApproval(bool approved) {
    draftIsApproved.value = approved;
    if (!approved) {
      draftAccountType.value = AccountType.admin;
      selectedTabs.clear();
    }
  }

  void setDraftAccountType(AccountType accountType) {
    draftAccountType.value = accountType;
  }

  void setTabAccess(AdminTab tab, bool hasAccess) {
    if (hasAccess && !selectedTabs.contains(tab)) {
      selectedTabs.add(tab);
    } else if (!hasAccess) {
      selectedTabs.remove(tab);
    }
  }

  void setCountryAssignment(String country, bool hasAccess) {
    if (hasAccess) {
      final alreadyAssigned = draftAssignedCountries.any(
        (assigned) => AdminModel.countryMatches(assigned, country),
      );
      if (!alreadyAssigned) {
        draftAssignedCountries.add(country);
      }
    } else {
      draftAssignedCountries.removeWhere(
        (assigned) => AdminModel.countryMatches(assigned, country),
      );
    }
  }

  void clearCountryAssignments() {
    draftAssignedCountries.clear();
  }

  bool hasDraftChanges(AdminModel admin) {
    final accountType =
        draftIsApproved.value ? draftAccountType.value : AccountType.admin;
    final accessibleTabs = accountType == AccountType.superAdmin
        ? <AdminTab>[]
        : selectedTabs.toSet().toList();

    return draftIsApproved.value != admin.isApproved ||
        accountType != admin.accountType ||
        !_sameValues(accessibleTabs, admin.accessibleTabs) ||
        (accountType == AccountType.admin &&
            !_sameCountries(draftAssignedCountries, admin.assignedCountries));
  }

  bool _sameCountries(List<String> first, List<String> second) {
    final firstNormalized = first
        .map(AdminModel.normalizeCountryName)
        .where((country) => country.isNotEmpty)
        .toSet();
    final secondNormalized = second
        .map(AdminModel.normalizeCountryName)
        .where((country) => country.isNotEmpty)
        .toSet();
    return _sameValues(firstNormalized, secondNormalized);
  }

  bool _sameValues<T>(Iterable<T> first, Iterable<T> second) {
    final firstSet = first.toSet();
    final secondSet = second.toSet();
    return firstSet.length == secondSet.length &&
        firstSet.containsAll(secondSet);
  }

  Future<bool> saveAdminAccess(AdminModel admin) async {
    final currentAdminId = _currentAdminId;
    if (currentAdminId == null || currentAdminId == admin.id) {
      AppToast.error('You cannot change your own administrator access.');
      return false;
    }

    updatingAdminIds.add(admin.id);
    try {
      final actorSnapshot =
          await FirebaseReference.admins.doc(currentAdminId).get();
      final actorData = actorSnapshot.data();
      final actor = actorData == null
          ? null
          : AdminModel.fromMap(actorData, id: actorSnapshot.id);
      if (actor == null || !actor.isSuperAdmin || !actor.isApproved) {
        canManageAdmins.value = false;
        AppToast.error(
            'Only an approved Super Admin can manage administrators.');
        return false;
      }

      final accountType =
          draftIsApproved.value ? draftAccountType.value : AccountType.admin;
      final accessibleTabs = accountType == AccountType.superAdmin
          ? <AdminTab>[]
          : selectedTabs.toSet().toList();

      final updateData = <String, dynamic>{
        'accountType': accountType.toValue(),
        'accessibleTabs': accessibleTabs.map((tab) => tab.toValue()).toList(),
        'isApproved': draftIsApproved.value,
        'approvedBySuperAdminId': draftIsApproved.value ? currentAdminId : '',
        'updatedAt': DateTime.now().toIso8601String(),
      };

      final assignmentsChanged = accountType == AccountType.admin &&
          !_sameCountries(draftAssignedCountries, admin.assignedCountries);
      Future<void> saveAssignments() async {
        await FirebaseFunctions.instanceFor(region: 'us-central1')
            .httpsCallable('manageAdminCountryAssignments')
            .call(<String, dynamic>{
          'targetAdminId': admin.id,
          'assignedCountries': draftAssignedCountries.toSet().toList(),
        });
      }

      if (assignmentsChanged && !admin.isSuperAdmin) {
        await saveAssignments();
      }

      await FirebaseReference.admins.doc(admin.id).update(updateData);

      if (assignmentsChanged && admin.isSuperAdmin) {
        await saveAssignments();
      }

      final message = draftIsApproved.value
          ? 'Administrator access updated.'
          : admin.isApproved
              ? 'Administrator approval revoked.'
              : 'Administrator changes saved; approval remains pending.';
      AppToast.success(message);
      return true;
    } catch (error) {
      FirebaseError.handle(error);
      return false;
    } finally {
      updatingAdminIds.remove(admin.id);
    }
  }

  @override
  void onClose() {
    _adminsSubscription?.cancel();
    _currentAdminSubscription?.cancel();
    for (final subscription in _adminCountrySubscriptions) {
      subscription.cancel();
    }
    _adminCountrySubscriptions.clear();
    searchController.dispose();
    super.onClose();
  }
}
