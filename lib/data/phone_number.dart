import 'package:tasky/data/repositories/repository_exception.dart';

/// Turns what the user typed into the stored form of an Algerian number:
/// 9 digits, no "+213", no leading zero.
///
///   "0555 12 34 56"  ->  "555123456"
///   "555123456"      ->  "555123456"
///
/// The phone field shows a fixed "+213" prefix, so only the national part is
/// typed. Throws [RepositoryException] (invalidInput) when it is not 9 digits.
String normalizePhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('0')) digits = digits.substring(1);
  if (digits.length != 9) {
    throw RepositoryException.invalidInput(
      'A phone number must have 9 digits after +213.',
    );
  }
  return digits;
}
