import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/core/services/notification/firebase_notification_service.dart';
import 'package:jambomama_nigeria_admin_portal/modules/profile/access/admin_access_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/emergency_assessment_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';

import '../../shared/model/health_professionals.dart';
import '../../shared/widgets/country_distribution_chart.dart';
import '../../shared/widgets/new_users_chart.dart';

class AdminAnalyticsController extends GetxController {
  final admins = <AdminModel>[].obs;

  final healthProfessionals = <HealthProfessionalsModel>[].obs;

  final mothers = <MothersModel>[].obs;

  final hospitals = <HospitalModel>[].obs;

  final emergencyAssessments = <EmergencyAssessmentModel>[].obs;
  final isCountryDataLoading = true.obs;
  final countryDataLoadError = RxnString();

  // EMERGENCY ASSESSMENTS
  int get currentEmergencies => getCurrentMonthCount(emergencyAssessments);

  int get previousEmergencies => getPreviousMonthCount(emergencyAssessments);

  // HOSPITALS
  int get currentHospitals => getCurrentMonthCount(hospitals);

  int get previousHospitals => getPreviousMonthCount(hospitals);

// ADMINS
  int get currentAdmins => getCurrentMonthCount(admins);

  int get previousAdmins => getPreviousMonthCount(admins);

// HEALTH PROFESSIONALS
  int get currentHealthProfessionals =>
      getCurrentMonthCount(healthProfessionals);

  int get previousHealthProfessionals =>
      getPreviousMonthCount(healthProfessionals);
  String calculateTrend({
    required int current,
    required int previous,
  }) {
    if (previous == 0) {
      return current > 0 ? '+100%' : '0%';
    }

    final percentage = ((current - previous) / previous) * 100;

    return '${percentage >= 0 ? '+' : ''}${percentage.toStringAsFixed(1)}%';
  }

  int getCurrentMonthCount(List<dynamic> records) {
    final now = DateTime.now();

    return records.where((record) {
      final date = record.createdAt;

      return date != null && date.year == now.year && date.month == now.month;
    }).length;
  }

  int getPreviousMonthCount(List<dynamic> records) {
    final now = DateTime.now();

    final previousMonth = DateTime(now.year, now.month - 1, 1);

    return records.where((record) {
      final date = record.createdAt;

      return date != null &&
          date.year == previousMonth.year &&
          date.month == previousMonth.month;
    }).length;
  }

  String get hospitalsTrend => calculateTrend(
        current: currentHospitals,
        previous: previousHospitals,
      );

  String get emergenciesTrend => calculateTrend(
        current: currentEmergencies,
        previous: previousEmergencies,
      );

  String get adminsTrend => calculateTrend(
        current: currentAdmins,
        previous: previousAdmins,
      );

  String get healthProfessionalsTrend => calculateTrend(
        current: currentHealthProfessionals,
        previous: previousHealthProfessionals,
      );

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _mothersSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _adminsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _healthProfessionalsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _hospitalsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _emergencyAssessmentsSubscription;

  final _mothersCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final _adminsCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final _healthProfessionalsCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final _hospitalsCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  final _emergencyCountrySubscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];

  AdminModel? _currentAdmin;
  Worker? _accessWorker;
  bool _isClosed = false;
  int _mothersListenerGeneration = 0;
  int _adminsListenerGeneration = 0;
  int _healthProfessionalsListenerGeneration = 0;
  int _hospitalsListenerGeneration = 0;
  int _emergencyAssessmentsListenerGeneration = 0;
  String _emergencySubscriptionScopeKey = '';
  final Set<String> _countryDataInitialSnapshots = {};

  @override
  void onInit() {
    super.onInit();
    _isClosed = false;
    unawaited(_updateCurrentUserFid());
    unawaited(_initializeCountryAccess());
  }

  Future<void> _initializeCountryAccess() async {
    final access = Get.isRegistered<AdminAccessController>()
        ? Get.find<AdminAccessController>()
        : Get.put(AdminAccessController());

    await access.refreshCurrentAdmin();
    _currentAdmin = access.admin.value;
    await _rebuildSubscriptions();

    _accessWorker = ever<AdminModel?>(access.admin, (admin) {
      final unchanged = admin?.id == _currentAdmin?.id &&
          admin?.updatedAt == _currentAdmin?.updatedAt &&
          admin?.assignedCountries.join('|') ==
              _currentAdmin?.assignedCountries.join('|') &&
          admin?.accountType == _currentAdmin?.accountType &&
          admin?.isApproved == _currentAdmin?.isApproved;
      if (unchanged) return;

      _currentAdmin = admin;
      unawaited(_rebuildSubscriptions());
    });
  }

  Future<void> _rebuildSubscriptions() async {
    if (_isClosed) return;

    _beginCountryDataLoad();
    await Future.wait([
      listenToMothers(),
      listenToAdmins(),
      listenToHealthProfessionals(),
      listenToHospitals(),
      listenToEmergencyAssessments(),
    ]);
  }

  void _beginCountryDataLoad() {
    _countryDataInitialSnapshots.clear();
    countryDataLoadError.value = null;
    isCountryDataLoading.value = true;
  }

  void _markCountryDataLoaded(String source) {
    _countryDataInitialSnapshots.add(source);
    if (_countryDataInitialSnapshots.length == 3) {
      isCountryDataLoading.value = false;
    }
  }

  void _handleCountryDataError(Object error) {
    countryDataLoadError.value = FirebaseError.handle(error);
    isCountryDataLoading.value = false;
  }

  void retryCountryData() {
    _beginCountryDataLoad();
    unawaited(
      Future.wait([
        listenToMothers(),
        listenToAdmins(),
        listenToHealthProfessionals(),
      ]),
    );
  }

  Future<void> _updateCurrentUserFid() async {
    final user = FirebaseReference.firebaseAuth.currentUser;
    if (user == null) return;

    try {
      await FirebaseNotificationService.registerInstallation(user.uid);
    } catch (error) {
      FirebaseError.handle(error);
    }
  }

  Future<void> listenToMothers() async {
    final generation = ++_mothersListenerGeneration;
    await _cancelMothersSubscriptions();
    if (_isClosed || generation != _mothersListenerGeneration) return;

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_currentAdmin!.isSuperAdmin &&
            _currentAdmin!.assignedCountries.isEmpty)) {
      mothers.clear();
      _markCountryDataLoaded('mothers');
      return;
    }

    _mothersSubscription =
        FirebaseReference.mothers.snapshots().listen((snapshot) {
      if (_isClosed || generation != _mothersListenerGeneration) return;
      mothers.value = snapshot.docs
          .map((doc) => MothersModel.fromJson(doc.data(), id: doc.id))
          .where((mother) => CountryAccessQuery.documentMatchesAccess(
                admin: _currentAdmin,
                country: mother.countryValue,
              ))
          .toList();
      _markCountryDataLoaded('mothers');
      unawaited(listenToEmergencyAssessments(force: false));
    }, onError: (error) {
      if (_isClosed || generation != _mothersListenerGeneration) return;
      _handleCountryDataError(error);
    });
  }

  Future<void> listenToAdmins() async {
    final generation = ++_adminsListenerGeneration;
    await _cancelAdminsSubscriptions();
    if (_isClosed || generation != _adminsListenerGeneration) return;

    if (_currentAdmin == null || !_currentAdmin!.isApproved) {
      admins.clear();
      _markCountryDataLoaded('admins');
      return;
    }

    if (!_currentAdmin!.isSuperAdmin &&
        _currentAdmin!.assignedCountries.isEmpty) {
      admins.assignAll([_currentAdmin!]);
      _markCountryDataLoaded('admins');
      return;
    }

    _adminsSubscription =
        FirebaseReference.admins.snapshots().listen((snapshot) {
      if (_isClosed || generation != _adminsListenerGeneration) return;
      admins.value = snapshot.docs
          .map((doc) => AdminModel.fromMap(doc.data(), id: doc.id))
          .where((admin) =>
              admin.id == _currentAdmin!.id ||
              (!admin.isSuperAdmin &&
                  CountryAccessQuery.documentMatchesAccess(
                    admin: _currentAdmin,
                    country: admin.country,
                  )))
          .toList();
      _markCountryDataLoaded('admins');
    }, onError: (error) {
      if (_isClosed || generation != _adminsListenerGeneration) return;
      _handleCountryDataError(error);
    });
  }

  Future<void> listenToHealthProfessionals() async {
    final generation = ++_healthProfessionalsListenerGeneration;
    await _cancelHealthProfessionalsSubscriptions();
    if (_isClosed || generation != _healthProfessionalsListenerGeneration) {
      return;
    }

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_currentAdmin!.isSuperAdmin &&
            _currentAdmin!.assignedCountries.isEmpty)) {
      healthProfessionals.clear();
      _markCountryDataLoaded('healthProfessionals');
      return;
    }

    _healthProfessionalsSubscription =
        FirebaseReference.healthProfessionals.snapshots().listen((snapshot) {
      if (_isClosed || generation != _healthProfessionalsListenerGeneration) {
        return;
      }
      healthProfessionals.value = snapshot.docs
          .map((doc) =>
              HealthProfessionalsModel.fromJson(doc.data(), id: doc.id))
          .where((professional) => CountryAccessQuery.documentMatchesAccess(
                admin: _currentAdmin,
                country: professional.countryValue,
              ))
          .toList();
      _markCountryDataLoaded('healthProfessionals');
    }, onError: (error) {
      if (_isClosed || generation != _healthProfessionalsListenerGeneration) {
        return;
      }
      _handleCountryDataError(error);
    });
  }

  List<NewUserDataPoint> get monthlyChartData {
    final now = DateTime.now();

    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final counts = List<int>.filled(12, 0);
    for (final date in _registrationDates()) {
      if (date.year == now.year) {
        counts[date.month - 1]++;
      }
    }

    return List.generate(12, (index) {
      final month = index + 1;

      return NewUserDataPoint(
        label: months[index],
        value: counts[index].toDouble(),
        month: month,
        year: now.year,
      );
    });
  }

  List<NewUserDataPoint> get yearlyChartData {
    final now = DateTime.now();
    final firstYear = now.year - 4;
    final counts = List<int>.filled(5, 0);
    for (final date in _registrationDates()) {
      if (date.year >= firstYear && date.year <= now.year) {
        counts[date.year - firstYear]++;
      }
    }

    return List.generate(5, (index) {
      final year = firstYear + index;

      return NewUserDataPoint(
        label: year.toString(),
        value: counts[index].toDouble(),
        year: year,
      );
    });
  }

  Iterable<DateTime> _registrationDates() sync* {
    for (final mother in mothers) {
      final createdAt = mother.createdAt;
      if (createdAt != null) yield createdAt;
    }
    for (final hospital in hospitals) {
      final createdAt = hospital.createdAt;
      if (createdAt != null) yield createdAt;
    }
    for (final admin in admins) {
      final createdAt = admin.createdAt;
      if (createdAt != null) yield createdAt;
    }
    for (final professional in healthProfessionals) {
      final createdAt = professional.createdAt;
      if (createdAt != null) yield createdAt;
    }
  }

  // COUNTRY DISTRIBUTION DATA
  List<CountryDataPoint> get allUsersCountryData {
    final allCountries = <String>[];
    allCountries.addAll(mothers.map((m) => m.countryValue));
    allCountries.addAll(healthProfessionals.map((hp) => hp.countryValue));
    allCountries.addAll(admins.map((a) => a.country ?? ''));
    return calculateCountryDistribution(allCountries);
  }

  List<CountryDataPoint> get mothersCountryData =>
      calculateCountryDistribution(mothers.map((m) => m.countryValue).toList());

  List<CountryDataPoint> get healthProfessionalsCountryData =>
      calculateCountryDistribution(
          healthProfessionals.map((hp) => hp.countryValue).toList());

  List<CountryDataPoint> get adminsCountryData =>
      calculateCountryDistribution(admins.map((a) => a.country ?? '').toList());

  List<CountryDataPoint> calculateCountryDistribution(
      List<String> rawCountries) {
    if (rawCountries.isEmpty) return [];

    final Map<String, int> countMap = {};
    final Map<String, String> flagMap = {};
    final Map<String, String> displayNameMap = {};

    final RegExp flagRegExp = RegExp(r'(\uD83C[\uDDE6-\uDDFF]{2})');

    for (final raw in rawCountries) {
      String trimmed = raw.trim();
      if (trimmed.isEmpty) {
        trimmed = "Unspecified";
      }

      String flag = "";
      String name = trimmed;

      final match = flagRegExp.firstMatch(trimmed);
      if (match != null) {
        flag = match.group(0)!;
        name = trimmed.replaceAll(flagRegExp, '').trim();
        if (name.isEmpty) name = trimmed;
      }

      if (name.isEmpty) {
        name = "Unspecified";
      }

      final normalizedKey = name.toLowerCase();

      if (!flagMap.containsKey(normalizedKey)) {
        if (flag.isNotEmpty) {
          flagMap[normalizedKey] = flag;
        } else {
          flagMap[normalizedKey] = _resolveFlagForCountry(name);
        }
        displayNameMap[normalizedKey] = _formatCountryName(name);
      }

      countMap[normalizedKey] = (countMap[normalizedKey] ?? 0) + 1;
    }

    final total = rawCountries.length.toDouble();
    final sortedEntries = countMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedEntries.map((entry) {
      final key = entry.key;
      final count = entry.value;
      final pct = total > 0 ? (count / total) * 100 : 0.0;
      return CountryDataPoint(
        rawCountry: key,
        countryName: displayNameMap[key] ?? key,
        flagEmoji: flagMap[key] ?? "🌐",
        count: count,
        percentage: pct,
      );
    }).toList();
  }

  String _formatCountryName(String name) {
    final RegExp flagRegExp = RegExp(r'(\uD83C[\uDDE6-\uDDFF]{2})');
    final cleaned = name.replaceAll(flagRegExp, '').trim();
    if (cleaned.isEmpty || cleaned.toLowerCase() == "unspecified")
      return "Unspecified";
    return cleaned.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  String _resolveFlagForCountry(String name) {
    final lower = name.toLowerCase().trim();
    if (lower.contains("nigeria")) return "🇳🇬";
    if (lower.contains("ghana")) return "🇬🇭";
    if (lower.contains("kenya")) return "🇰🇪";
    if (lower.contains("uganda")) return "🇺🇬";
    if (lower.contains("south africa")) return "🇿🇦";
    if (lower.contains("united states") || lower == "usa" || lower == "us")
      return "🇺🇸";
    if (lower.contains("united kingdom") || lower == "uk") return "🇬🇧";
    if (lower.contains("canada")) return "🇨🇦";
    if (lower.contains("cameroon")) return "🇨🇲";
    if (lower.contains("niger")) return "🇳🇪";
    if (lower.contains("benin")) return "🇧🇯";
    if (lower.contains("togo")) return "🇹🇬";
    if (lower.contains("senegal")) return "🇸🇳";
    if (lower.contains("rwanda")) return "🇷🇼";
    if (lower.contains("tanzania")) return "🇹🇿";
    if (lower.contains("ethiopia")) return "🇪🇹";
    if (lower == "unspecified") return "🌐";
    return "🌐";
  }

  Future<void> listenToHospitals() async {
    final generation = ++_hospitalsListenerGeneration;
    await _cancelSubscription(
      () => _hospitalsSubscription?.cancel() ?? Future.value(),
    );
    _hospitalsSubscription = null;
    await _cancelCountrySubscriptions(_hospitalsCountrySubscriptions);
    if (_isClosed || generation != _hospitalsListenerGeneration) return;

    if (_currentAdmin == null ||
        !_currentAdmin!.isApproved ||
        (!_currentAdmin!.isSuperAdmin &&
            _currentAdmin!.assignedCountries.isEmpty)) {
      hospitals.clear();
      return;
    }

    _hospitalsSubscription =
        FirebaseReference.hospitals.snapshots().listen((snapshot) {
      if (_isClosed || generation != _hospitalsListenerGeneration) return;
      hospitals.value = snapshot.docs
          .map((doc) => HospitalModel.fromJson(doc.data(), doc.id))
          .where((hospital) => CountryAccessQuery.documentMatchesAccess(
                admin: _currentAdmin,
                country: hospital.countryValue,
              ))
          .toList();
    }, onError: (error) {
      if (_isClosed || generation != _hospitalsListenerGeneration) return;
      FirebaseError.handle(error);
    });
  }

  Future<void> listenToEmergencyAssessments({bool force = true}) async {
    final admin = _currentAdmin;
    if (admin == null ||
        !admin.isApproved ||
        (!admin.isSuperAdmin && admin.assignedCountries.isEmpty)) {
      _emergencySubscriptionScopeKey = '';
      emergencyAssessments.clear();
      return;
    }

    final generation = ++_emergencyAssessmentsListenerGeneration;
    await _cancelSubscription(
      () => _emergencyAssessmentsSubscription?.cancel() ?? Future.value(),
    );
    _emergencyAssessmentsSubscription = null;
    await _cancelCountrySubscriptions(_emergencyCountrySubscriptions);
    if (_isClosed || generation != _emergencyAssessmentsListenerGeneration) {
      return;
    }

    final userIds = mothers
        .map((mother) => mother.motherId.trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    _emergencyAssessmentsSubscription =
        FirebaseReference.emergencyAssessments.snapshots().listen((snapshot) {
      if (_isClosed || generation != _emergencyAssessmentsListenerGeneration) {
        return;
      }
      emergencyAssessments.value = snapshot.docs
          .map((doc) => EmergencyAssessmentModel.fromJson(doc.data(), doc.id))
          .where((assessment) =>
              userIds.contains(assessment.userId) ||
              CountryAccessQuery.documentMatchesAccess(
                admin: admin,
                country: assessment.countryValue,
              ))
          .toList();
    }, onError: (error) {
      if (_isClosed || generation != _emergencyAssessmentsListenerGeneration) {
        return;
      }
      FirebaseError.handle(error);
    });
  }

  @override
  void onClose() {
    _isClosed = true;
    ++_mothersListenerGeneration;
    ++_adminsListenerGeneration;
    ++_healthProfessionalsListenerGeneration;
    ++_hospitalsListenerGeneration;
    ++_emergencyAssessmentsListenerGeneration;
    unawaited(_cancelAllSubscriptions());
    _accessWorker?.dispose();
    super.onClose();
  }

  Future<void> _cancelSubscription(
    Future<void> Function() cancel,
  ) async {
    await cancel();
  }

  Future<void> _cancelMothersSubscriptions() async {
    final subscription = _mothersSubscription;
    _mothersSubscription = null;
    await _cancelSubscription(() => subscription?.cancel() ?? Future.value());
    await Future.wait(
      _mothersCountrySubscriptions.map(
        (subscription) => subscription.cancel(),
      ),
    );
    _mothersCountrySubscriptions.clear();
  }

  Future<void> _cancelAdminsSubscriptions() async {
    final subscription = _adminsSubscription;
    _adminsSubscription = null;
    await _cancelSubscription(() => subscription?.cancel() ?? Future.value());
    await Future.wait(
      _adminsCountrySubscriptions.map(
        (subscription) => subscription.cancel(),
      ),
    );
    _adminsCountrySubscriptions.clear();
  }

  Future<void> _cancelHealthProfessionalsSubscriptions() async {
    final subscription = _healthProfessionalsSubscription;
    _healthProfessionalsSubscription = null;
    await _cancelSubscription(() => subscription?.cancel() ?? Future.value());
    await Future.wait(
      _healthProfessionalsCountrySubscriptions.map(
        (subscription) => subscription.cancel(),
      ),
    );
    _healthProfessionalsCountrySubscriptions.clear();
  }

  Future<void> _cancelAllSubscriptions() async {
    await Future.wait([
      _cancelMothersSubscriptions(),
      _cancelAdminsSubscriptions(),
      _cancelHealthProfessionalsSubscriptions(),
      _cancelCountrySubscriptions(_hospitalsCountrySubscriptions),
      _cancelCountrySubscriptions(_emergencyCountrySubscriptions),
    ]);

    await _cancelSubscription(
      () => _hospitalsSubscription?.cancel() ?? Future.value(),
    );
    _hospitalsSubscription = null;

    await _cancelSubscription(
      () => _emergencyAssessmentsSubscription?.cancel() ?? Future.value(),
    );
    _emergencyAssessmentsSubscription = null;
  }

  Future<void> _cancelCountrySubscriptions(
    List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> subscriptions,
  ) async {
    await Future.wait(
        subscriptions.map((subscription) => subscription.cancel()));
    subscriptions.clear();
  }
}
