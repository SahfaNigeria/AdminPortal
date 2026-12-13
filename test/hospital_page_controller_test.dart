import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/hospitals/hospital_page_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('hospital statistics and filters stay synchronized', () {
    final controller = HospitalPageController()
      ..searchController = TextEditingController()
      ..allHospitals.addAll([
        _hospital('one', 'General Hospital', true),
        _hospital('two', 'Maternity Clinic', false),
        _hospital('three', 'Primary Center', true),
      ]);

    expect(controller.totalHospitals, 3);
    expect(controller.approvedHospitals, 2);
    expect(controller.pendingHospitals, 1);

    controller.setStatusFilter('Approved');
    expect(controller.displayHospitals.map((hospital) => hospital.id),
        ['one', 'three']);

    controller.filterHospitals('clinic');
    expect(controller.isSearchActive, isTrue);
    expect(controller.displayHospitals.map((hospital) => hospital.id), isEmpty);

    controller.setStatusFilter('All');
    expect(
      controller.displayHospitals.map((hospital) => hospital.id),
      ['two'],
    );

    controller.clearSearch();
    expect(controller.isSearchActive, isFalse);
    expect(controller.displayHospitals, hasLength(3));

    controller.searchController.dispose();
  });

  test('country filters combine with status and search filters', () {
    final controller = HospitalPageController()
      ..searchController = TextEditingController()
      ..allHospitals.addAll([
        _hospital('one', 'General Hospital', true, '🇳🇬 Nigeria'),
        _hospital('two', 'Maternity Clinic', false, 'Nigeria'),
        _hospital('three', 'Primary Center', true, 'Ghana'),
      ]);

    expect(controller.countryCounts, {'Ghana': 1, '🇳🇬 Nigeria': 2});

    controller.setSelectedCountry('NG');
    expect(
      controller.displayHospitals.map((hospital) => hospital.id),
      ['one', 'two'],
    );

    controller.setStatusFilter('Pending');
    controller.filterHospitals('clinic');
    expect(controller.displayHospitals.map((hospital) => hospital.id), ['two']);

    controller.clearSearch();
    expect(controller.selectedCountry.value, isNull);
    expect(controller.displayHospitals, hasLength(3));

    controller.searchController.dispose();
  });
}

HospitalModel _hospital(
  String id,
  String name,
  bool status, [
  String? countryValue,
]) {
  return HospitalModel(
    id: id,
    address: '',
    countryValue: countryValue,
    district: '',
    latitude: 0,
    longitude: 0,
    name: name,
    phoneNumber: '',
    status: status,
    submittedBy: '',
    type: '',
  );
}
