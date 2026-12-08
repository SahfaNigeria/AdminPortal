import 'package:country_picker/country_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/admin_model.dart';

class CountryAccessQuery {
  static List<Query<Map<String, dynamic>>> buildCountryQueries({
    required CollectionReference<Map<String, dynamic>> collection,
    required List<String> countries,
    List<String> fields = const ['countryValue', 'country'],
  }) {
    return [
      for (final chunk in buildWhereInChunks(countries))
        for (final field in fields) collection.where(field, whereIn: chunk),
    ];
  }

  static List<List<String>> buildWhereInChunks(
    List<String> countries,
  ) {
    final values = <String>[];
    final seen = <String>{};

    for (final country in countries) {
      final trimmed = country.trim();
      if (trimmed.isEmpty) continue;

      final withoutFlag = trimmed
          .replaceAll(
            RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true),
            '',
          )
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');

      final countryNames = <String>{};
      final flags = <String>{};

      if (withoutFlag.isNotEmpty) {
        countryNames
          ..add(withoutFlag)
          ..add(withoutFlag.toLowerCase())
          ..add(withoutFlag.toUpperCase())
          ..add(_titleCase(withoutFlag));
      }

      final storedFlag = RegExp(r'[\u{1F1E6}-\u{1F1FF}]{2}', unicode: true)
          .firstMatch(trimmed)
          ?.group(0);
      if (storedFlag != null) flags.add(storedFlag);

      final countryInfo = CountryService().findByName(withoutFlag) ??
          CountryService().findByCode(withoutFlag);

      if (countryInfo != null) {
        final code = countryInfo.countryCode;
        final name = countryInfo.name;
        countryNames
          ..add(name)
          ..add(name.toLowerCase())
          ..add(name.toUpperCase())
          ..add(_titleCase(name))
          ..add(code)
          ..add(code.toLowerCase())
          ..add(code.toUpperCase());

        final flag = _countryFlag(code);
        if (flag.isNotEmpty) flags.add(flag);
      }

      final variants = <String>{trimmed, ...countryNames};
      for (final name in countryNames) {
        for (final flag in flags) {
          variants
            ..add('$flag $name')
            ..add('$name $flag');
        }
      }

      for (final variant in variants) {
        if (seen.add(variant)) values.add(variant);
      }
    }

    final chunks = <List<String>>[];
    for (var index = 0; index < values.length; index += 10) {
      final end = index + 10 > values.length ? values.length : index + 10;
      chunks.add(values.sublist(index, end));
    }
    return chunks;
  }

  static String _titleCase(String value) => value
      .split(' ')
      .map((word) => word.isEmpty
          ? word
          : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
      .join(' ');

  static bool documentMatchesAccess({
    required AdminModel? admin,
    required String? country,
  }) {
    if (admin == null) return false;
    if (admin.isSuperAdmin) return true;

    for (final accessibleCountry in admin.accessibleCountries) {
      if (AdminModel.countryMatches(accessibleCountry, country)) {
        return true;
      }
    }
    return false;
  }

  static String _countryFlag(String countryCode) {
    final code = countryCode.toUpperCase();
    if (code.length != 2) return '';
    return String.fromCharCodes(
      code.codeUnits.map((unit) => unit + 0x1F1A5),
    );
  }
}
