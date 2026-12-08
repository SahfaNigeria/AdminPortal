import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/users/tabs/health_professional/health_professional_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/health_professionals.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('country counts and filter use the Firestore professional countries',
      () {
    final controller = HealthProfessionalController()
      ..searchController = TextEditingController()
      ..allHealthProfessionals.addAll([
        _professional('one', 'Nigeria'),
        _professional('two', 'nigeria'),
        _professional('three', 'Ghana'),
        _professional('four', ''),
      ]);

    expect(controller.countryCounts, {'Nigeria': 2, 'Ghana': 1});

    controller.setSelectedCountry('Nigeria');

    expect(controller.isSearchActive.value, isTrue);
    expect(
      controller.filteredHealthProfessionals
          .map((professional) => professional.midWifeId),
      ['one', 'two'],
    );

    controller.searchController.dispose();
  });
}

HealthProfessionalsModel _professional(String id, String country) {
  return HealthProfessionalsModel(
    approved: true,
    cityValue: '',
    countryValue: country,
    email: '$id@example.com',
    fullName: id,
    healthFacility: '',
    midWifeId: id,
    midWifeImage: '',
    phoneNumber: '',
    position: '',
    professional: '',
    qualificationNumber: '',
    stateValue: '',
    villageTown: '',
  );
}
