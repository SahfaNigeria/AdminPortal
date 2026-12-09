import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/country_format.dart';

class MothersModel {
  final String address;
  final String cityValue;
  final String countryValue;
  final DateTime? createdAt;
  final String dateOfBirth;
  final String email;
  final String fullName;
  final String hospital;
  final String motherId;
  final String phoneNumber;
  final String profileImage;
  final String profileImageType;
  final String stateValue;
  final String villageTown;

  MothersModel({
    required this.address,
    required this.cityValue,
    required this.countryValue,
    this.createdAt,
    required this.dateOfBirth,
    required this.email,
    required this.fullName,
    required this.hospital,
    required this.motherId,
    required this.phoneNumber,
    required this.profileImage,
    required this.profileImageType,
    required this.stateValue,
    required this.villageTown,
  });

  static String _stringValue(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  static String _countryValue(dynamic countryValue, dynamic country,
      [dynamic defaultCountry, dynamic nationality, dynamic countryName]) {
    final val1 = _stringValue(countryValue);
    if (val1.isNotEmpty) return CountryFormat.format(val1);
    final val2 = _stringValue(country);
    if (val2.isNotEmpty) return CountryFormat.format(val2);
    final val3 = _stringValue(defaultCountry);
    if (val3.isNotEmpty) return CountryFormat.format(val3);
    final val4 = _stringValue(nationality);
    if (val4.isNotEmpty) return CountryFormat.format(val4);
    return CountryFormat.format(_stringValue(countryName));
  }

  // Convert Firestore document to Model
  factory MothersModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return MothersModel(
      address: _stringValue(data['address']),
      cityValue: _stringValue(data['cityValue']),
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
      dateOfBirth: _stringValue(data['dateOfBirth']),
      email: _stringValue(data['email']),
      fullName: _stringValue(data['full name']),
      hospital: _stringValue(data['hospital']),
      motherId: _stringValue(data['motherId']).isNotEmpty
          ? _stringValue(data['motherId'])
          : doc.id,
      phoneNumber: _stringValue(data['phone number']),
      profileImage: _stringValue(data['profileImage']),
      profileImageType: _stringValue(data['profileImageType']),
      stateValue: _stringValue(data['stateValue']),
      villageTown: _stringValue(data['villageTown']),
    );
  }

  // Convert Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'cityValue': cityValue,
      'countryValue': countryValue,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'dateOfBirth': dateOfBirth,
      'email': email,
      'full name': fullName,
      'hospital': hospital,
      'motherId': motherId,
      'phone number': phoneNumber,
      'profileImage': profileImage,
      'profileImageType': profileImageType,
      'stateValue': stateValue,
      'villageTown': villageTown,
    };
  }

  // Convert JSON to Model
  factory MothersModel.fromJson(
    Map<String, dynamic> json, {
    String? id,
  }) {
    return MothersModel(
      address: _stringValue(json['address']),
      cityValue: _stringValue(json['cityValue']),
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
      dateOfBirth: _stringValue(json['dateOfBirth']),
      email: _stringValue(json['email']),
      fullName: _stringValue(json['full name']),
      hospital: _stringValue(json['hospital']),
      motherId: _stringValue(json['motherId']).isNotEmpty
          ? _stringValue(json['motherId'])
          : _stringValue(id),
      phoneNumber: _stringValue(json['phone number']),
      profileImage: _stringValue(json['profileImage']),
      profileImageType: _stringValue(json['profileImageType']),
      stateValue: _stringValue(json['stateValue']),
      villageTown: _stringValue(json['villageTown']),
    );
  }
}
