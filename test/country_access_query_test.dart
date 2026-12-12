import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_access_query.dart';

void main() {
  test('whereIn chunks stay within the Firestore limit', () {
    final countries = List.generate(25, (index) => 'Country $index');

    final chunks = CountryAccessQuery.buildWhereInChunks(countries);

    expect(chunks, hasLength(8));
    expect(chunks.expand((chunk) => chunk), hasLength(75));
    for (final chunk in chunks) {
      expect(chunk.length, lessThanOrEqualTo(10));
    }
  });

  test('whereIn batches include plain and flagged variants', () {
    final chunks = CountryAccessQuery.buildWhereInChunks(
      const ['Nigeria', 'Ghana'],
    );

    final values = chunks.expand((chunk) => chunk).toList();
    expect(values, contains('Nigeria'));
    expect(values, contains('Ghana'));
    expect(values.any((value) => value.endsWith('Nigeria')), isTrue);
    expect(values.any((value) => value.endsWith('Ghana')), isTrue);
  });

  test('flagged assignment also queries the plain country name', () {
    final chunks = CountryAccessQuery.buildWhereInChunks(
      const ['🇳🇬 Nigeria'],
    );

    expect(chunks.expand((chunk) => chunk), contains('Nigeria'));
    expect(
      chunks.expand((chunk) => chunk).any((value) => value.contains('🇳🇬')),
      isTrue,
    );
  });

  test('country batches cover case and flag-position variants', () {
    final values = CountryAccessQuery.buildWhereInChunks(
      const ['Nigeria'],
    ).expand((chunk) => chunk).toSet();

    expect(values, contains('Nigeria'));
    expect(values, contains('nigeria'));
    expect(values, contains('NIGERIA'));
    expect(values, contains('🇳🇬 Nigeria'));
    expect(values, contains('Nigeria 🇳🇬'));
  });

  test('all recognized-country batches remain within whereIn limits', () {
    final chunks = CountryAccessQuery.buildWhereInChunks(
      const [
        'Nigeria',
        'Ghana',
        'Kenya',
        'Uganda',
        'South Africa',
        'United States',
        'United Kingdom',
        'Canada',
        'Cameroon',
        'Niger',
        'Benin',
        'Togo',
      ],
    );

    expect(chunks, isNotEmpty);
    for (final chunk in chunks) {
      expect(chunk.length, lessThanOrEqualTo(10));
    }
  });

  test('document matching uses explicit assignments and Super Admin access',
      () {
    const regularAdmin = AdminModel(
      id: 'admin',
      username: 'Admin',
      email: 'admin@example.com',
      accountType: AccountType.admin,
      country: 'Nigeria',
      assignedCountries: ['Ghana', 'Kenya'],
    );
    const unassignedAdmin = AdminModel(
      id: 'fallback',
      username: 'Fallback',
      email: 'fallback@example.com',
      accountType: AccountType.admin,
      country: '🇳🇬 Nigeria',
    );
    const superAdmin = AdminModel(
      id: 'super',
      username: 'Super',
      email: 'super@example.com',
      accountType: AccountType.superAdmin,
    );

    expect(
      CountryAccessQuery.documentMatchesAccess(
        admin: regularAdmin,
        country: 'Ghana',
      ),
      isTrue,
    );
    expect(
      CountryAccessQuery.documentMatchesAccess(
        admin: regularAdmin,
        country: 'Nigeria',
      ),
      isFalse,
    );
    expect(unassignedAdmin.assignedCountries, isEmpty);
    expect(
      CountryAccessQuery.documentMatchesAccess(
        admin: unassignedAdmin,
        country: 'nigeria',
      ),
      isFalse,
    );
    expect(
      CountryAccessQuery.documentMatchesAccess(
        admin: superAdmin,
        country: null,
      ),
      isTrue,
    );
  });
}
