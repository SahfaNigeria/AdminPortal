import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:jambomama_nigeria_admin_portal/modules/hospitals/add/admin_add_hospital_logic.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late GeolocatorPlatform originalGeolocator;

  setUp(() {
    originalGeolocator = GeolocatorPlatform.instance;
  });

  tearDown(() {
    GeolocatorPlatform.instance = originalGeolocator;
  });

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

  testWidgets('keeps coordinates unchanged when location permission is denied',
      (tester) async {
    GeolocatorPlatform.instance = _DeniedLocationPlatform();
    final controller = AdminAddHospitalLogic()
      ..latitudeController.text = '10.123456'
      ..longitudeController.text = '7.654321';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            key: const ValueKey('location-context'),
            builder: (_) => const SizedBox(),
          ),
        ),
      ),
    );

    await controller.autoFillCoordinates(
      tester.element(find.byKey(const ValueKey('location-context'))),
    );

    expect(controller.latitudeController.text, '10.123456');
    expect(controller.longitudeController.text, '7.654321');
    expect(controller.isGettingLocation, isFalse);

    controller.onClose();
  });

  testWidgets('fills coordinates from the current device position',
      (tester) async {
    GeolocatorPlatform.instance = _GrantedLocationPlatform(
      Position(
        latitude: 6.5244,
        longitude: 3.3792,
        timestamp: DateTime.utc(2026),
        accuracy: 10,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      ),
    );
    final controller = AdminAddHospitalLogic();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            key: const ValueKey('location-context'),
            builder: (_) => const SizedBox(),
          ),
        ),
      ),
    );

    await controller.autoFillCoordinates(
      tester.element(find.byKey(const ValueKey('location-context'))),
    );

    expect(controller.latitudeController.text, '6.524400');
    expect(controller.longitudeController.text, '3.379200');

    controller.onClose();
  });
}

class _DeniedLocationPlatform extends GeolocatorPlatform {
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.denied;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.denied;
}

class _GrantedLocationPlatform extends GeolocatorPlatform {
  _GrantedLocationPlatform(this.position);

  final Position position;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async =>
      position;
}
