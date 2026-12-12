import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';

void main() {
  group('AdminModel tab access', () {
    test('unapproved accounts have no tab access', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accountType: AccountType.superAdmin,
      );

      expect(admin.hasTabAccess(AdminTab.analytics), isFalse);
    });

    test('approved admins only have their assigned tabs', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accessibleTabs: [AdminTab.users],
        isApproved: true,
      );

      expect(admin.hasTabAccess(AdminTab.users), isTrue);
      expect(admin.hasTabAccess(AdminTab.analytics), isFalse);
    });

    test('approved super admins have access to every tab', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accountType: AccountType.superAdmin,
        isApproved: true,
      );

      for (final tab in AdminTab.values) {
        expect(admin.hasTabAccess(tab), isTrue);
      }
    });

    test('contents tab can be assigned and restored from its stored value', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accessibleTabs: [AdminTab.contents],
        isApproved: true,
      );

      expect(admin.hasTabAccess(AdminTab.contents), isTrue);
      expect(AdminTab.fromValue('contents'), AdminTab.contents);
      expect(AdminTab.contents.toValue(), 'contents');
    });
  });

  test('fromMap uses Firestore document ID when map ID is absent', () {
    final admin = AdminModel.fromMap(
      {'username': 'Admin', 'email': 'admin@example.com'},
      id: 'firestore-document-id',
    );

    expect(admin.id, 'firestore-document-id');
  });

  test('fromMap converts Firestore timestamps and ignores invalid dates', () {
    final timestamp = Timestamp.fromDate(DateTime.utc(2026, 12, 12, 9, 45));
    final admin = AdminModel.fromMap({
      'createdAt': timestamp,
      'updatedAt': 'not-a-date',
    });

    expect(
      admin.createdAt?.millisecondsSinceEpoch,
      timestamp.toDate().millisecondsSinceEpoch,
    );
    expect(admin.updatedAt, isNull);
  });

  test('super admin role variants deserialize as Super Admin', () {
    expect(
      AccountType.fromValue('Super Admin'),
      AccountType.superAdmin,
    );
    expect(
      AccountType.fromValue(' superadmin '),
      AccountType.superAdmin,
    );
  });

  test('country fields are properly mapped, serialized, and copied', () {
    const admin = AdminModel(
      id: 'admin-id',
      username: 'Admin',
      email: 'admin@example.com',
      country: 'Nigeria',
    );

    expect(admin.country, 'Nigeria');

    final map = admin.toMap();
    expect(map['country'], '🇳🇬 Nigeria');

    final restored = AdminModel.fromMap(map);
    expect(restored.country, '🇳🇬 Nigeria');

    final copied = admin.copyWith(
      country: 'Ghana',
    );
    expect(copied.country, '🇬🇭 Ghana');
  });

  test('legacy singular assignment field is not read or serialized', () {
    final admin = AdminModel.fromMap({
      'assignedCountry': [' 🇳🇬 Nigeria ', 'Ghana', 'nigeria', '', null],
      'defaultCountry': 'Kenya',
    }, id: 'alias-admin');

    expect(admin.assignedCountries, isEmpty);
    expect(admin.defaultCountry, '🇰🇪 Kenya');
    expect(admin.toMap().containsKey('assignedCountry'), isFalse);
  });

  group('AdminModel country access', () {
    test('profile country does not grant access without assignments', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accountType: AccountType.admin,
        country: 'Nigeria',
      );

      expect(admin.assignedCountries, isEmpty);
    });

    test('explicit assignments override the registration country', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accountType: AccountType.admin,
        country: 'Nigeria',
        assignedCountries: ['Ghana', 'Kenya'],
      );

      expect(admin.assignedCountries, ['Ghana', 'Kenya']);
    });

    test('missing country and assignments provide no country access', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        accountType: AccountType.admin,
      );

      expect(admin.assignedCountries, isEmpty);
    });

    test('super admins have unrestricted country access', () {
      const admin = AdminModel(
        id: 'super-admin-id',
        username: 'Super Admin',
        email: 'super@example.com',
        accountType: AccountType.superAdmin,
        country: 'Nigeria',
      );

      expect(admin.assignedCountries, isEmpty);
    });

    test('fromMap defaults missing or malformed assignments to an empty list',
        () {
      final missing = AdminModel.fromMap({
        'username': 'Admin',
        'email': 'admin@example.com',
      }, id: 'missing');
      final malformed = AdminModel.fromMap({
        'username': 'Admin',
        'email': 'admin@example.com',
        'assignedCountries': 'Nigeria',
      }, id: 'malformed');

      expect(missing.assignedCountries, isEmpty);
      expect(missing.toMap()['assignedCountries'], isEmpty);
      expect(malformed.assignedCountries, isEmpty);
      expect(
        AdminModel.fromMap({
          'username': 'Admin',
          'email': 'admin@example.com',
          'assignedCountries': null,
        }).assignedCountries,
        isEmpty,
      );
    });

    test('fromMap and toMap preserve existing country and assignments', () {
      final admin = AdminModel.fromMap({
        'id': 'admin-id',
        'username': 'Admin',
        'email': 'admin@example.com',
        'country': 'Nigeria',
        'assignedCountries': ['Nigeria', 'Ghana', 'nigeria', '', null],
      });

      expect(admin.country, '🇳🇬 Nigeria');
      expect(admin.assignedCountries, ['🇳🇬 Nigeria', '🇬🇭 Ghana']);
      expect(
          admin.toMap()['assignedCountries'], ['🇳🇬 Nigeria', '🇬🇭 Ghana']);
      expect(admin.toMap().containsKey('assignedCountry'), isFalse);
    });

    test('copyWith can clear assignments without clearing country', () {
      const admin = AdminModel(
        id: 'admin-id',
        username: 'Admin',
        email: 'admin@example.com',
        country: 'Nigeria',
        assignedCountries: ['Ghana', 'Kenya'],
      );

      final cleared = admin.copyWith(assignedCountries: []);

      expect(cleared.assignedCountries, isEmpty);
      expect(cleared.country, '🇳🇬 Nigeria');
    });

    test('country matching ignores casing and embedded flags', () {
      expect(
        AdminModel.countryMatches('🇳🇬 Nigeria', 'nigeria'),
        isTrue,
      );
    });
  });
}
