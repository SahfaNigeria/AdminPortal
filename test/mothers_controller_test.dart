import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/users/tabs/mothers/mothers_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('mother counts and country filtering stay in sync', () {
    final controller = MothersController()
      ..searchController = TextEditingController()
      ..allMothers.addAll([
        _mother('one', 'Nigeria', 'General Hospital'),
        _mother('two', 'nigeria', ''),
        _mother('three', 'Ghana', 'Clinic'),
        _mother('four', '', ''),
      ]);

    expect(controller.totalMothers, 4);
    expect(controller.mothersWithHospital, 2);
    expect(controller.mothersWithEmail, 4);
    expect(controller.totalCountries, 2);
    expect(controller.countryCounts, {'Nigeria': 2, 'Ghana': 1});

    controller.setSelectedCountry('Nigeria');

    expect(controller.isSearchActive.value, isTrue);
    expect(
      controller.filteredMothers.map((mother) => mother.motherId),
      ['one', 'two'],
    );

    controller.setHospitalFilter('Assigned');
    expect(
      controller.filteredMothers.map((mother) => mother.motherId),
      ['one'],
    );

    controller.clearFilter();
    expect(controller.isSearchActive.value, isFalse);
    controller.searchController.dispose();
  });

  test('mother JSON parsing normalizes malformed scalar values', () {
    final mother = MothersModel.fromJson({
      'address': 123,
      'cityValue': null,
      'country': 'Ghana',
      'email': 'mother@example.com',
      'full name': 456,
      'motherId': null,
    }, id: 'fallback-id');

    expect(mother.address, '123');
    expect(mother.cityValue, '');
    expect(mother.countryValue, '🇬🇭 Ghana');
    expect(mother.fullName, '456');
    expect(mother.motherId, 'fallback-id');
  });
}

MothersModel _mother(String id, String country, String hospital) {
  return MothersModel(
    address: '',
    cityValue: '',
    countryValue: country,
    dateOfBirth: '',
    email: '$id@example.com',
    fullName: id,
    hospital: hospital,
    motherId: id,
    phoneNumber: '',
    profileImage: '',
    profileImageType: '',
    stateValue: '',
    villageTown: '',
  );
}
