import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/emergency_assessment_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/health_professionals.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_format.dart';

void main() {
  test('country-scoped models read legacy country fields', () {
    final mother = MothersModel.fromJson({
      'countryValue': '',
      'country': '🇳🇬 Nigeria',
    });
    final professional = HealthProfessionalsModel.fromJson({
      'countryValue': '',
      'country': 'Ghana',
    });
    final hospital = HospitalModel.fromJson({
      'countryValue': '',
      'country': 'Kenya',
    }, 'hospital');
    final emergency = EmergencyAssessmentModel.fromJson({
      'countryValue': '',
      'country': 'Uganda',
    }, 'assessment');

    expect(mother.countryValue, '🇳🇬 Nigeria');
    expect(professional.countryValue, '🇬🇭 Ghana');
    expect(hospital.countryValue, '🇰🇪 Kenya');
    expect(emergency.countryValue, '🇺🇬 Uganda');
  });

  test('admin country falls back when the primary field is empty', () {
    final admin = AdminModel.fromMap({
      'country': '',
      'countryValue': 'Ghana',
    }, id: 'admin');

    expect(admin.country, '🇬🇭 Ghana');
  });

  test('Nigeria country values use the app-wide flagged format', () {
    expect(CountryFormat.format('Nigeria'), '🇳🇬 Nigeria');
    expect(CountryFormat.format('Nigerian'), '🇳🇬 Nigeria');
    expect(CountryFormat.format('NG'), '🇳🇬 Nigeria');
    expect(CountryFormat.format('🇳🇬 Nigeria'), '🇳🇬 Nigeria');
    expect(CountryFormat.format('Ghana'), '🇬🇭 Ghana');
    expect(CountryFormat.format('Kenya'), '🇰🇪 Kenya');
  });
}
