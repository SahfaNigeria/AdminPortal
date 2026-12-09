import 'package:country_picker/country_picker.dart';
import '../utils/country_format.dart';

enum AccountType {
  superAdmin,
  admin;

  String get displayName {
    switch (this) {
      case AccountType.superAdmin:
        return "Super Admin";
      case AccountType.admin:
        return "Admin";
    }
  }

  String toValue() {
    switch (this) {
      case AccountType.superAdmin:
        return "super_admin";
      case AccountType.admin:
        return "admin";
    }
  }

  static AccountType fromValue(String? value) {
    switch (value?.trim().toLowerCase()) {
      case "super_admin":
      case "superadmin":
      case "super admin":
        return AccountType.superAdmin;
      case "admin":
      default:
        return AccountType.admin;
    }
  }
}

enum AdminTab {
  analytics,
  users,
  hospital,
  approval,
  contents;

  String get displayName {
    switch (this) {
      case AdminTab.analytics:
        return "Analytics";
      case AdminTab.users:
        return "Users";
      case AdminTab.hospital:
        return "Hospitals";
      case AdminTab.approval:
        return "Emergencies";
      case AdminTab.contents:
        return "Contents";
    }
  }

  String toValue() {
    switch (this) {
      case AdminTab.analytics:
        return "analytics";
      case AdminTab.users:
        return "users";
      case AdminTab.hospital:
        return "hospital";
      case AdminTab.approval:
        return "approval";
      case AdminTab.contents:
        return "contents";
    }
  }

  static AdminTab? fromValue(String? value) {
    switch (value?.toLowerCase()) {
      case "analytics":
        return AdminTab.analytics;
      case "users":
        return AdminTab.users;
      case "hospital":
        return AdminTab.hospital;
      case "approval":
        return AdminTab.approval;
      case "contents":
        return AdminTab.contents;
      default:
        return null;
    }
  }
}

class AdminModel {
  final String id;
  final String username;
  final String email;
  final String? displayPhoto;
  final AccountType accountType;
  final List<AdminTab> accessibleTabs;
  final List<String> assignedCountries;
  final String? approvedBySuperAdminId;
  final bool isApproved;
  final String? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminModel({
    required this.id,
    required this.username,
    required this.email,
    this.displayPhoto,
    this.accountType = AccountType.admin,
    this.accessibleTabs = const [],
    List<String> assignedCountries = const [],
    List<String>? assignedCountry,
    this.approvedBySuperAdminId = "",
    this.isApproved = false,
    String? country,
    String? defaultCountry,
    this.createdAt,
    this.updatedAt,
  })  : assignedCountries = assignedCountry ?? assignedCountries,
        country = defaultCountry ?? country;

  /// Returns true if this user is a Super Admin
  bool get isSuperAdmin => accountType == AccountType.superAdmin;

  /// Backward-compatible aliases for stored or incoming country fields.
  List<String> get assignedCountry => assignedCountries;
  String? get defaultCountry => country;

  /// Returns true if this user is a regular Admin
  bool get isAdmin => accountType == AccountType.admin;

  /// Countries whose records this admin may access.
  ///
  /// An empty result for a Super Admin means unrestricted access. For a
  /// regular admin, an empty result means that no country has been resolved.
  List<String> get accessibleCountries {
    if (isSuperAdmin) return [];

    final assigned = assignedCountries
        .map((value) => CountryFormat.format(_cleanCountryName(value)))
        .where((value) => value.isNotEmpty)
        .toList();
    if (assigned.isNotEmpty) {
      return _deduplicateCountryNames(assigned);
    }

    final registrationCountry =
        CountryFormat.format(_cleanCountryName(country));
    return registrationCountry.isEmpty ? [] : [registrationCountry];
  }

  /// Normalizes country names for comparisons and deduplicates names that differ
  /// only by casing or by an embedded flag emoji, code vs name.
  static String normalizeCountryName(String? value) {
    final cleaned = _cleanCountryName(value);
    if (cleaned.isEmpty) return '';

    final withoutFlag = StringBuffer();
    final codeUnits = cleaned.codeUnits;
    for (var index = 0; index < codeUnits.length; index++) {
      if (index + 1 < codeUnits.length &&
          codeUnits[index] == 0xD83C &&
          codeUnits[index + 1] >= 0xDDE6 &&
          codeUnits[index + 1] <= 0xDDFF) {
        index++;
        continue;
      }
      withoutFlag.writeCharCode(codeUnits[index]);
    }

    final plain = withoutFlag.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
    if (plain.isEmpty) return '';

    final countryInfo = CountryService().findByName(plain) ??
        CountryService().findByCode(plain);
    if (countryInfo != null) {
      return countryInfo.name.trim().toLowerCase();
    }

    final lower = plain.toLowerCase();
    const manualMap = <String, String>{
      'ng': 'nigeria',
      'gh': 'ghana',
      'ke': 'kenya',
      'ug': 'uganda',
      'za': 'south africa',
      'us': 'united states',
      'usa': 'united states',
      'gb': 'united kingdom',
      'uk': 'united kingdom',
      'ca': 'canada',
      'cm': 'cameroon',
      'ne': 'niger',
      'bj': 'benin',
      'tg': 'togo',
      'sn': 'senegal',
      'rw': 'rwanda',
      'tz': 'tanzania',
      'et': 'ethiopia',
    };
    if (manualMap.containsKey(lower)) {
      return manualMap[lower]!;
    }

    return lower;
  }

  static bool countryMatches(String? first, String? second) {
    final normalizedFirst = normalizeCountryName(first);
    final normalizedSecond = normalizeCountryName(second);
    return normalizedFirst.isNotEmpty && normalizedFirst == normalizedSecond;
  }

  static String _cleanCountryName(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return '';
    return raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static List<String> _deduplicateCountryNames(List<String> countries) {
    final result = <String>[];
    final seen = <String>{};

    for (final country in countries) {
      final normalized = normalizeCountryName(country);
      if (normalized.isEmpty || seen.contains(normalized)) continue;
      seen.add(normalized);
      result.add(country);
    }

    return result;
  }

  /// Returns true if the user has permission to access a specific tab.
  /// Approved Super Admins automatically have full access to all tabs.
  bool hasTabAccess(AdminTab tab) {
    if (!isApproved) return false;
    if (isSuperAdmin) return true;
    return accessibleTabs.contains(tab);
  }

  AdminModel copyWith({
    String? id,
    String? username,
    String? email,
    String? displayPhoto,
    AccountType? accountType,
    List<AdminTab>? accessibleTabs,
    List<String>? assignedCountries,
    List<String>? assignedCountry,
    String? approvedBySuperAdminId,
    bool? isApproved,
    String? fcmToken,
    String? country,
    String? defaultCountry,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final formattedCountry = CountryFormat.format(
      defaultCountry ?? country ?? this.country,
    );
    final formattedAssignments = CountryFormat.formatList(
      assignedCountry ?? assignedCountries ?? this.assignedCountries,
    );
    return AdminModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      displayPhoto: displayPhoto ?? this.displayPhoto,
      accountType: accountType ?? this.accountType,
      accessibleTabs: accessibleTabs ?? this.accessibleTabs,
      assignedCountries: formattedAssignments,
      approvedBySuperAdminId:
          approvedBySuperAdminId ?? this.approvedBySuperAdminId,
      isApproved: isApproved ?? this.isApproved,
      country: formattedCountry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    final formattedCountry = CountryFormat.format(country);
    final formattedAssignments = CountryFormat.formatList(assignedCountries);
    return {
      'id': id,
      'username': username,
      'email': email,
      'displayPhoto': displayPhoto,
      'accountType': accountType.toValue(),
      'accessibleTabs': accessibleTabs.map((tab) => tab.toValue()).toList(),
      'assignedCountries': formattedAssignments,
      'assignedCountry': formattedAssignments,
      'approvedBySuperAdminId': approvedBySuperAdminId,
      'isApproved': isApproved,
      'country': formattedCountry,
      'defaultCountry': formattedCountry,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory AdminModel.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return AdminModel(
      id: map['id']?.toString() ?? id ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      displayPhoto: map['displayPhoto'],
      accountType: AccountType.fromValue(map['accountType']),
      accessibleTabs: (map['accessibleTabs'] as List<dynamic>?)
              ?.map((item) => AdminTab.fromValue(item.toString()))
              .whereType<AdminTab>()
              .toList() ??
          [],
      assignedCountries: _parseAssignedCountries(
        map['assignedCountries'] ?? map['assignedCountry'],
      ),
      approvedBySuperAdminId: map['approvedBySuperAdminId'] ?? "",
      isApproved: map['isApproved'] ?? false,
      country: _countryValue(map['defaultCountry']) ??
          _countryValue(map['country']) ??
          _countryValue(map['countryValue']),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
    );
  }

  static List<String> _parseAssignedCountries(dynamic value) {
    if (value is! List) return const [];

    final result = <String>[];
    final seen = <String>{};
    for (final item in value) {
      final country = CountryFormat.format(item?.toString());
      final normalized = normalizeCountryName(country);
      if (country.isEmpty || normalized.isEmpty || seen.contains(normalized)) {
        continue;
      }
      seen.add(normalized);
      result.add(country);
    }
    return result;
  }

  static String? _countryValue(dynamic value) {
    final country = CountryFormat.format(value?.toString());
    return country.isEmpty ? null : country;
  }
}
