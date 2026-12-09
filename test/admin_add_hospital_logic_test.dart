import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/hospitals/add/admin_add_hospital_logic.dart';

void main() {
  test('uses supported facility types and safe initial toggle values', () {
    final controller = AdminAddHospitalLogic();

    expect(
      controller.facilityTypes,
      ['Dispensary', 'Primary Health Centers', 'Hospitals'],
    );
    expect(controller.selectedFacilityType, 'Dispensary');
    expect(controller.isApproved, isFalse);
    expect(controller.hasEmergencyCare, isFalse);
    expect(controller.hasMaternityServices, isTrue);
    expect(controller.hasMaternalAndNewbornMonitoring, isFalse);

    controller.onClose();
  });
}
