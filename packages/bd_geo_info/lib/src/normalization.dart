import 'package:unorm_dart/unorm_dart.dart' as unicode;

const _aliases = {
  'barishal': 'barisal',
  'bhully': 'bhulli',
  'ভুল্লী': 'ভূল্লী',
  'chittagong': 'chattagram',
  'chattogram': 'chattagram',
  'comilla': 'cumilla',
  'jessore': 'jashore',
};
final _punctuation = RegExp(r'[^a-z0-9_\u0980-\u09ff]+');
final _banglaYa = RegExp('[য়য]');

String foldName(String value) =>
    unicode.nfkc(value).toLowerCase().replaceAll(_punctuation, '');

/// Normalizes English and Bangla names for location matching.
String normalizeLocationQuery(String value) =>
    foldName(value).replaceAll(_banglaYa, 'য়');

String normalizeAlias(String value) {
  final normalized = normalizeLocationQuery(value);
  return _aliases[normalized] ?? normalized;
}
