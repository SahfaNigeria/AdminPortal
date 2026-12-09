import 'package:country_picker/country_picker.dart';

class CountryFormat {
  CountryFormat._();

  static const nigeria = '🇳🇬 Nigeria';

  static String stripFlag(String? value) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty) return '';

    final withoutFlag = cleaned
        .replaceAll(
          RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true),
          '',
        )
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    return withoutFlag;
  }

  static String format(String? value) {
    final cleaned = value?.trim() ?? '';
    if (cleaned.isEmpty) return '';

    final plain = stripFlag(cleaned);
    final lower = plain.toLowerCase();
    if (lower == 'nigerian') return nigeria;

    final country = CountryService().findByName(plain) ??
        CountryService().findByCode(plain);
    if (country == null) return cleaned;

    final code = country.countryCode.toUpperCase();
    final flag = String.fromCharCodes(
      code.codeUnits.map((unit) => unit + 0x1F1A5),
    );
    return '$flag ${country.name}';
  }

  static String countryCode(String? value) {
    final plain = stripFlag(value);
    if (plain.isEmpty) return '';
    final country = CountryService().findByName(plain) ??
        CountryService().findByCode(plain);
    return country?.countryCode ?? '';
  }

  static List<String> formatList(Iterable<String?> values) {
    final formatted = <String>[];
    final seen = <String>{};
    for (final value in values) {
      final country = format(value);
      if (country.isEmpty) continue;
      final key = country.toLowerCase();
      if (seen.add(key)) formatted.add(country);
    }
    return formatted;
  }
}
