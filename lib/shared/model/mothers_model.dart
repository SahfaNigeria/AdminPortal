import 'package:cloud_firestore/cloud_firestore.dart';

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

  static String _countryValue(dynamic countryValue, dynamic country, [dynamic defaultCountry, dynamic nationality, dynamic countryName]) {
    final val1 = countryValue?.toString().trim() ?? '';
    if (val1.isNotEmpty) return val1;
    final val2 = country?.toString().trim() ?? '';
    if (val2.isNotEmpty) return val2;
    final val3 = defaultCountry?.toString().trim() ?? '';
    if (val3.isNotEmpty) return val3;
    final val4 = nationality?.toString().trim() ?? '';
    if (val4.isNotEmpty) return val4;
    return countryName?.toString().trim() ?? '';
  }

  // Convert Firestore document to Model
  factory MothersModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return MothersModel(
      address: data['address'] ?? '',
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
      dateOfBirth: data['dateOfBirth'] ?? '',
      email: data['email'] ?? '',
      fullName: data['full name'] ?? '',
      hospital: data['hospital'] ?? '',
      motherId: data['motherId'] ?? doc.id,
      phoneNumber: data['phone number'] ?? '',
      profileImage: data['profileImage'] ?? '',
      profileImageType: data['profileImageType'] ?? '',
      stateValue: data['stateValue'] ?? '',
      villageTown: data['villageTown'] ?? '',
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
      address: json['address'] ?? '',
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
      dateOfBirth: json['dateOfBirth'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full name'] ?? '',
      hospital: json['hospital'] ?? '',
      motherId: json['motherId'] ?? id ?? '',
      phoneNumber: json['phone number'] ?? '',
      profileImage: json['profileImage'] ?? '',
      profileImageType: json['profileImageType'] ?? '',
      stateValue: json['stateValue'] ?? '',
      villageTown: json['villageTown'] ?? '',
    );
  }
}
