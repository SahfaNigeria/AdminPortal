import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/country_format.dart';

class HospitalModel {
  final String id;
  final String address;
  final String? countryValue;
  final DateTime? createdAt;
  final String district;
  final String email;
  final double latitude;
  final GeoPoint? location;
  final double longitude;
  final String name;
  final String phoneNumber;
  final bool status;
  final DateTime? submittedAt;
  final String submittedBy;
  final String type;
  final DateTime? verifiedAt;

  HospitalModel({
    required this.id,
    required this.address,
    this.countryValue,
    this.createdAt,
    required this.district,
    this.email = '',
    required this.latitude,
    this.location,
    required this.longitude,
    required this.name,
    required this.phoneNumber,
    required this.status,
    this.submittedAt,
    required this.submittedBy,
    required this.type,
    this.verifiedAt,
  });

  static String _stringValue(dynamic value) {
    return value?.toString().trim() ?? '';
  }

  static String? _countryValue(dynamic countryValue, dynamic country) {
    final primary = countryValue?.toString().trim() ?? '';
    if (primary.isNotEmpty) return CountryFormat.format(primary);
    final fallback = country?.toString().trim() ?? '';
    return fallback.isEmpty ? null : CountryFormat.format(fallback);
  }

  HospitalModel copyWith({
    String? id,
    String? address,
    String? countryValue,
    DateTime? createdAt,
    String? district,
    String? email,
    double? latitude,
    GeoPoint? location,
    double? longitude,
    String? name,
    String? phoneNumber,
    bool? status,
    DateTime? submittedAt,
    String? submittedBy,
    String? type,
    DateTime? verifiedAt,
  }) {
    return HospitalModel(
      id: id ?? this.id,
      address: address ?? this.address,
      countryValue: CountryFormat.format(
        countryValue ?? this.countryValue,
      ),
      createdAt: createdAt ?? this.createdAt,
      district: district ?? this.district,
      email: email ?? this.email,
      latitude: latitude ?? this.latitude,
      location: location ?? this.location,
      longitude: longitude ?? this.longitude,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      submittedBy: submittedBy ?? this.submittedBy,
      type: type ?? this.type,
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }

  static bool _parseStatus(dynamic raw) {
    if (raw == null) return false;
    if (raw is bool) return raw;
    if (raw is num) return raw == 1;
    final str = raw.toString().trim().toLowerCase();
    return str == 'true' ||
        str == 'approved' ||
        str == 'verified' ||
        str == 'yes' ||
        str == '1';
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  factory HospitalModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final latitude = data['latitude'];
    final longitude = data['longitude'];
    final location = data['location'];
    return HospitalModel(
      id: doc.id,
      address: _stringValue(data['address'] ?? data['addressValue']),
      countryValue: _countryValue(data['countryValue'], data['country']),
      createdAt: _parseDate(data['createdAt']),
      district: _stringValue(data['district'] ?? data['districtValue']),
      email: _stringValue(data['email']),
      latitude: (latitude is num) ? latitude.toDouble() : 0.0,
      location: location is GeoPoint ? location : null,
      longitude: (longitude is num) ? longitude.toDouble() : 0.0,
      name: _stringValue(data['name']),
      phoneNumber: _stringValue(data['phoneNumber'] ?? data['phone']),
      status: _parseStatus(data['status']),
      submittedAt: _parseDate(data['submittedAt']),
      submittedBy: _stringValue(data['submittedBy']),
      type: _stringValue(data['type'] ?? data['facilityType']),
      verifiedAt: _parseDate(data['verifiedAt']),
    );
  }

  factory HospitalModel.fromJson(Map<String, dynamic> json, String id) {
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    final location = json['location'];
    return HospitalModel(
      id: id,
      address: _stringValue(json['address'] ?? json['addressValue']),
      countryValue: _countryValue(json['countryValue'], json['country']),
      createdAt: _parseDate(json['createdAt']),
      district: _stringValue(json['district'] ?? json['districtValue']),
      email: _stringValue(json['email']),
      latitude: (latitude is num) ? latitude.toDouble() : 0.0,
      location: location is GeoPoint ? location : null,
      longitude: (longitude is num) ? longitude.toDouble() : 0.0,
      name: _stringValue(json['name']),
      phoneNumber: _stringValue(json['phoneNumber'] ?? json['phone']),
      status: _parseStatus(json['status']),
      submittedAt: _parseDate(json['submittedAt']),
      submittedBy: _stringValue(json['submittedBy']),
      type: _stringValue(json['type'] ?? json['facilityType']),
      verifiedAt: _parseDate(json['verifiedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'countryValue': countryValue,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'district': district,
      'email': email,
      'latitude': latitude,
      'location': location,
      'longitude': longitude,
      'name': name,
      'phoneNumber': phoneNumber,
      'status': status,
      'submittedAt':
          submittedAt != null ? Timestamp.fromDate(submittedAt!) : null,
      'submittedBy': submittedBy,
      'type': type,
      'verifiedAt': verifiedAt != null ? Timestamp.fromDate(verifiedAt!) : null,
    };
  }
}
