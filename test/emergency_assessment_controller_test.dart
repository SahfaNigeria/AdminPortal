import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/emergency/emergency_assessments_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/emergency_assessment_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';

void main() {
  test('emergency stats and filters stay synchronized', () {
    final controller = EmergencyAssessmentsController()
      ..searchController.text = ''
      ..assessments.addAll([
        _assessment('one', 'pending_review', true),
        _assessment('two', 'resolved', false),
        _assessment('three', 'in_progress', true),
      ])
      ..userProfiles.addAll({
        'user-one': _mother('user-one', 'Ada Mother'),
      });

    expect(controller.totalCount, 3);
    expect(controller.urgentCount, 2);
    expect(controller.pendingCount, 1);
    expect(controller.resolvedCount, 1);

    controller.setStatusFilter('pending_review');
    expect(
      controller.filteredAssessments.map((item) => item.id),
      ['one'],
    );

    controller.setStatusFilter('All');
    controller.setSearchQuery('Ada');
    expect(controller.filteredAssessments.map((item) => item.id), ['one']);

    controller.clearFilters();
    expect(controller.filteredAssessments, hasLength(3));
  });

  test('country filters use report country or linked patient country', () {
    final controller = EmergencyAssessmentsController()
      ..assessments.addAll([
        _assessment(
          'report-nigeria',
          'pending_review',
          true,
          countryValue: '🇳🇬 Nigeria',
        ),
        _assessment(
          'report-ghana',
          'resolved',
          false,
          userId: 'patient-ghana',
        ),
      ])
      ..userProfiles.addAll({
        'patient-ghana': _mother(
          'patient-ghana',
          'Ama',
          countryValue: 'Ghana',
        ),
      });

    expect(controller.countryCounts, {'Ghana': 1, '🇳🇬 Nigeria': 1});

    controller.setSelectedCountry('Ghana');
    expect(
      controller.filteredAssessments.map((assessment) => assessment.id),
      ['report-ghana'],
    );

    controller.setStatusFilter('pending_review');
    expect(controller.filteredAssessments, isEmpty);

    controller.clearFilters();
    expect(controller.selectedCountry.value, isNull);
    expect(controller.filteredAssessments, hasLength(2));
  });

  test('emergency model normalizes malformed scalar values', () {
    final assessment = EmergencyAssessmentModel.fromJson({
      'userId': 123,
      'patientName': 456,
      'status': 'resolved',
      'isEmergency': 'yes',
      'coughDays': '3',
      'hasFever': 'true',
      'otherConcerns': 789,
    }, 'assessment-one');

    expect(assessment.userId, '123');
    expect(assessment.patientName, '456');
    expect(assessment.status, 'resolved');
    expect(assessment.isEmergency, isTrue);
    expect(assessment.coughDays, 3);
    expect(assessment.hasFever, isTrue);
    expect(assessment.otherConcerns, '789');
  });
}

EmergencyAssessmentModel _assessment(
  String id,
  String status,
  bool isEmergency,
  {
  String? countryValue,
  String? userId,
  }
) {
  return EmergencyAssessmentModel(
    id: id,
    userId: userId ?? (id == 'one' ? 'user-one' : 'user-$id'),
    countryValue: countryValue,
    status: status,
    isEmergency: isEmergency,
  );
}

MothersModel _mother(
  String id,
  String name, {
  String countryValue = '',
}) {
  return MothersModel(
    address: '',
    cityValue: '',
    countryValue: countryValue,
    dateOfBirth: '',
    email: '',
    fullName: name,
    hospital: '',
    motherId: id,
    phoneNumber: '',
    profileImage: '',
    profileImageType: '',
    stateValue: '',
    villageTown: '',
  );
}
