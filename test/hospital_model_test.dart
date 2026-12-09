import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';

void main() {
  test('hospital email survives JSON conversion and copyWith', () {
    final hospital = HospitalModel.fromJson(
      {'email': 'contact@hospital.org'},
      'hospital-1',
    );

    expect(hospital.email, 'contact@hospital.org');
    expect(hospital.toJson()['email'], 'contact@hospital.org');
    expect(hospital.copyWith(name: 'Updated Hospital').email,
        'contact@hospital.org');
  });

  test('hospital parsing safely normalizes malformed scalar values', () {
    final hospital = HospitalModel.fromJson({
      'name': 123,
      'address': null,
      'district': 456,
      'latitude': 'not-a-number',
      'longitude': null,
      'status': 'approved',
      'location': 'not-a-geopoint',
    }, 'hospital-2');

    expect(hospital.name, '123');
    expect(hospital.address, '');
    expect(hospital.district, '456');
    expect(hospital.latitude, 0);
    expect(hospital.longitude, 0);
    expect(hospital.status, isTrue);
    expect(hospital.location, isNull);
  });
}
