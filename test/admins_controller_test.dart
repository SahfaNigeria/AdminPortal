import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jambomama_nigeria_admin_portal/modules/users/tabs/admins/admins_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';

void main() {
  group('AdminsController access review', () {
    test('pending admins require an explicit approval decision', () {
      final controller = AdminsController();
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accessibleTabs: [AdminTab.users],
      );

      controller.prepareAccessReview(admin);

      expect(controller.draftIsApproved.value, isFalse);
      expect(controller.selectedTabs, [AdminTab.users]);

      controller.setDraftApproval(true);

      expect(controller.draftIsApproved.value, isTrue);
      expect(controller.selectedTabs, [AdminTab.users]);
    });

    test('country assignments can be prepared, changed, replaced, and cleared',
        () {
      final controller = AdminsController();
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        country: 'Nigeria',
        assignedCountries: ['Nigeria', 'Ghana'],
      );

      controller.prepareAccessReview(admin);

      expect(controller.draftAssignedCountries, ['Nigeria', 'Ghana']);

      controller.setCountryAssignment('Kenya', true);
      expect(
        controller.draftAssignedCountries,
        ['Nigeria', 'Ghana', 'Kenya'],
      );

      controller.setCountryAssignment('Ghana', false);
      expect(controller.draftAssignedCountries, ['Nigeria', 'Kenya']);

      controller.clearCountryAssignments();
      expect(controller.draftAssignedCountries, isEmpty);
    });

    test('default country is preselected without duplicating existing access',
        () {
      final controller = AdminsController();
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        country: 'Nigeria',
        assignedCountries: ['🇳🇬 Nigeria', 'Ghana'],
      );

      controller.prepareAccessReview(admin);

      expect(controller.draftAssignedCountries, ['🇳🇬 Nigeria', 'Ghana']);

      const adminWithoutAssignments = AdminModel(
        id: 'pending-admin',
        username: 'Pending Admin',
        email: 'pending@example.com',
        country: 'Kenya',
      );
      controller.prepareAccessReview(adminWithoutAssignments);

      expect(controller.draftAssignedCountries, ['Kenya']);
    });

    test(
        'preparing a Super Admin preserves its unrestricted role but hides assignments',
        () {
      final controller = AdminsController();
      const superAdmin = AdminModel(
        id: 'super-id',
        username: 'Super Admin',
        email: 'super@example.com',
        accountType: AccountType.superAdmin,
        isApproved: true,
        assignedCountries: [],
      );

      controller.prepareAccessReview(superAdmin);

      expect(controller.draftAccountType.value, AccountType.superAdmin);
      expect(superAdmin.assignedCountries, isEmpty);
      expect(controller.draftAssignedCountries, isEmpty);
    });

    test('country assignments remain editable for pending admins', () {
      final controller = AdminsController();
      const admin = AdminModel(
        id: 'pending-admin',
        username: 'Admin',
        email: 'admin@example.com',
        country: 'Nigeria',
        isApproved: false,
      );

      controller.prepareAccessReview(admin);
      controller.setCountryAssignment('Ghana', true);

      expect(controller.hasDraftChanges(admin), isTrue);
      expect(controller.draftIsApproved.value, isFalse);
      expect(controller.draftAssignedCountries, ['Nigeria', 'Ghana']);

      controller.setDraftAccountType(AccountType.superAdmin);
      expect(controller.draftAssignedCountries, ['Nigeria', 'Ghana']);
    });
  });

  test('admin search activates for a query and resets for an empty query', () {
    final controller = AdminsController();
    controller.admins.addAll(
      const [
        AdminModel(
          id: 'one',
          username: 'Admin One',
          email: 'one@example.com',
        ),
        AdminModel(
          id: 'two',
          username: 'Admin Two',
          email: 'two@example.com',
        ),
      ],
    );

    controller.searchAdmins('two');

    expect(controller.isSearchActive.value, isTrue);
    expect(controller.filteredAdmins.map((admin) => admin.id), ['two']);

    controller.searchAdmins('');

    expect(controller.isSearchActive.value, isFalse);
    expect(controller.filteredAdmins, hasLength(2));
  });

  test('country counts and filter use the Firestore admin country values', () {
    final controller = AdminsController()
      ..searchController = TextEditingController();
    controller.admins.addAll(
      const [
        AdminModel(
          id: 'one',
          username: 'Admin One',
          email: 'one@example.com',
          country: 'Nigeria',
        ),
        AdminModel(
          id: 'two',
          username: 'Admin Two',
          email: 'two@example.com',
          country: 'nigeria',
        ),
        AdminModel(
          id: 'three',
          username: 'Admin Three',
          email: 'three@example.com',
          country: 'Ghana',
        ),
        AdminModel(
          id: 'four',
          username: 'Admin Four',
          email: 'four@example.com',
        ),
      ],
    );

    expect(controller.countryCounts, {'Nigeria': 2, 'Ghana': 1});

    controller.setSelectedCountry('Nigeria');

    expect(controller.isSearchActive.value, isTrue);
    expect(
      controller.filteredAdmins.map((admin) => admin.id),
      containsAll(['one', 'two']),
    );
    expect(controller.filteredAdmins, hasLength(2));

    controller.clearAdminSearch();

    expect(controller.selectedCountry.value, isNull);
    expect(controller.filteredAdmins, hasLength(4));
    controller.searchController.dispose();
  });
}
