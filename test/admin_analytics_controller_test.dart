import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/analytics/admin_analytics_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/health_professionals.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';

void main() {
  test('monthly and yearly chart data count registration dates correctly', () {
    final controller = AdminAnalyticsController();
    final currentYear = DateTime.now().year;

    controller.admins.addAll([
      _admin('current-jan', DateTime(currentYear, 1, 10)),
      _admin('current-dec', DateTime(currentYear, 12, 10)),
      _admin('four-years-ago', DateTime(currentYear - 4, 6, 10)),
      _admin('outside-range', DateTime(currentYear - 5, 6, 10)),
      _admin('missing-date', null),
    ]);
    controller.hospitals.add(
      _hospital(DateTime(currentYear - 1, 6, 10)),
    );
    controller.healthProfessionals.add(
      _professional(DateTime(currentYear - 2, 6, 10)),
    );

    final monthlyData = controller.monthlyChartData;
    final yearlyData = controller.yearlyChartData;

    expect(monthlyData, hasLength(12));
    expect(monthlyData.first.value, 1);
    expect(monthlyData.last.value, 1);
    expect(
      yearlyData.map((point) => point.value).toList(),
      [1, 0, 1, 1, 2],
    );
  });
}

AdminModel _admin(String id, DateTime? createdAt) {
  return AdminModel(
    id: id,
    username: id,
    email: '$id@example.com',
    createdAt: createdAt,
  );
}

HospitalModel _hospital(DateTime? createdAt) {
  return HospitalModel(
    id: 'hospital',
    address: '',
    createdAt: createdAt,
    district: '',
    latitude: 0,
    longitude: 0,
    name: '',
    phoneNumber: '',
    status: false,
    submittedBy: '',
    type: '',
  );
}

HealthProfessionalsModel _professional(DateTime? createdAt) {
  return HealthProfessionalsModel(
    approved: false,
    cityValue: '',
    countryValue: '',
    createdAt: createdAt,
    email: '',
    fullName: '',
    healthFacility: '',
    midWifeId: '',
    midWifeImage: '',
    phoneNumber: '',
    position: '',
    professional: '',
    qualificationNumber: '',
    stateValue: '',
    villageTown: '',
  );
}
