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
}
