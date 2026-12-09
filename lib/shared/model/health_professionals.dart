import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/country_format.dart';

class HealthProfessionalsModel {
  final bool approved;
  final String cityValue;
  final String countryValue;
  final DateTime? createdAt;
  final String email;
  final String fullName;
  final String healthFacility;
  final String midWifeId;
  final String midWifeImage;
  final String phoneNumber;
  final String position;
  final String professional;
  final String qualificationNumber;
  final String stateValue;
  final String villageTown;

  HealthProfessionalsModel({
    required this.approved,
    required this.cityValue,
    required this.countryValue,
    this.createdAt,
    required this.email,
    required this.fullName,
    required this.healthFacility,
    required this.midWifeId,
    required this.midWifeImage,
    required this.phoneNumber,
    required this.position,
    required this.professional,
    required this.qualificationNumber,
    required this.stateValue,
    required this.villageTown,
  });

  static String _countryValue(dynamic countryValue, dynamic country,
      [dynamic defaultCountry, dynamic nationality, dynamic countryName]) {
    final val1 = countryValue?.toString().trim() ?? '';
    if (val1.isNotEmpty) return CountryFormat.format(val1);
    final val2 = country?.toString().trim() ?? '';
    if (val2.isNotEmpty) return CountryFormat.format(val2);
    final val3 = defaultCountry?.toString().trim() ?? '';
    if (val3.isNotEmpty) return CountryFormat.format(val3);
    final val4 = nationality?.toString().trim() ?? '';
    if (val4.isNotEmpty) return CountryFormat.format(val4);
    return CountryFormat.format(countryName?.toString().trim() ?? '');
  }

  HealthProfessionalsModel copyWith({
    bool? approved,
    String? cityValue,
    String? countryValue,
    DateTime? createdAt,
    String? email,
    String? fullName,
    String? healthFacility,
    String? midWifeId,
    String? midWifeImage,
    String? phoneNumber,
    String? position,
    String? professional,
    String? qualificationNumber,
    String? stateValue,
    String? villageTown,
  }) {
    return HealthProfessionalsModel(
      approved: approved ?? this.approved,
      cityValue: cityValue ?? this.cityValue,
      countryValue: CountryFormat.format(
        countryValue ?? this.countryValue,
      ),
      createdAt: createdAt ?? this.createdAt,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      healthFacility: healthFacility ?? this.healthFacility,
      midWifeId: midWifeId ?? this.midWifeId,
      midWifeImage: midWifeImage ?? this.midWifeImage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      position: position ?? this.position,
      professional: professional ?? this.professional,
      qualificationNumber: qualificationNumber ?? this.qualificationNumber,
      stateValue: stateValue ?? this.stateValue,
      villageTown: villageTown ?? this.villageTown,
    );
  }

  // Convert Firestore document to Model
  factory HealthProfessionalsModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return HealthProfessionalsModel(
      approved: data['approved'] ?? false,
      cityValue: data['cityValue'] ?? '',
      countryValue: _countryValue(
        data['countryValue'],
        data['country'],
        data['defaultCountry'],
        data['nationality'],
        data['countryName'],
      ),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : data['createdAt'] is DateTime
              ? data['createdAt'] as DateTime
              : data['createdAt'] is String
                  ? DateTime.tryParse(data['createdAt'] as String)
                  : data['createdAt'] is int
                      ? DateTime.fromMillisecondsSinceEpoch(
                          data['createdAt'] as int,
                        )
                      : null,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      healthFacility: data['healthFacility'] ?? '',
      midWifeId: data['midWifeId'] ?? doc.id,
      midWifeImage: data['midWifeImage'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      position: data['position'] ?? '',
      professional: data['professional'] ?? '',
      qualificationNumber: data['qualificationNumber'] ?? '',
      stateValue: data['stateValue'] ?? '',
      villageTown: data['villageTown'] ?? '',
    );
  }

  // Convert Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'approved': approved,
      'cityValue': cityValue,
      'countryValue': countryValue,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'email': email,
      'fullName': fullName,
      'healthFacility': healthFacility,
      'midWifeId': midWifeId,
      'midWifeImage': midWifeImage,
      'phoneNumber': phoneNumber,
      'position': position,
      'professional': professional,
      'qualificationNumber': qualificationNumber,
      'stateValue': stateValue,
      'villageTown': villageTown,
    };
  }

  // Convert JSON to Model
  factory HealthProfessionalsModel.fromJson(
    Map<String, dynamic> json, {
    String? id,
  }) {
    return HealthProfessionalsModel(
      approved: json['approved'] ?? false,
      cityValue: json['cityValue'] ?? '',
      countryValue: _countryValue(
        json['countryValue'],
        json['country'],
        json['defaultCountry'],
        json['nationality'],
        json['countryName'],
      ),
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : json['createdAt'] is DateTime
              ? json['createdAt'] as DateTime
              : json['createdAt'] is String
                  ? DateTime.tryParse(json['createdAt'] as String)
                  : json['createdAt'] is int
                      ? DateTime.fromMillisecondsSinceEpoch(
                          json['createdAt'] as int,
                        )
                      : null,
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      healthFacility: json['healthFacility'] ?? '',
      midWifeId: json['midWifeId'] ?? id ?? '',
      midWifeImage: json['midWifeImage'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      position: json['position'] ?? '',
      professional: json['professional'] ?? '',
      qualificationNumber: json['qualificationNumber'] ?? '',
      stateValue: json['stateValue'] ?? '',
      villageTown: json['villageTown'] ?? '',
    );
  }
}
