import 'package:flutter/widgets.dart';
import 'package:tasky/data/data.dart';

/// Ready-made `validator:` functions for [AppTextField] / [Form]. Each one
/// takes the error message to show and returns null when the value is valid.
abstract final class Validators {
  /// Not empty once trimmed.
  static FormFieldValidator<String> required(String message) =>
      (value) => (value ?? '').trim().isEmpty ? message : null;

  /// At least [min] characters once trimmed.
  static FormFieldValidator<String> minLength(int min, String message) =>
      (value) => (value ?? '').trim().length < min ? message : null;

  /// A whole number greater than zero.
  static FormFieldValidator<String> positiveNumber(String message) => (value) {
    final number = int.tryParse((value ?? '').trim());
    return number == null || number <= 0 ? message : null;
  };

  /// An Algerian mobile number, in any of the accepted spellings.
  static FormFieldValidator<String> phone(String message) => (value) {
    try {
      normalizePhone(value ?? '');
      return null;
    } on RepositoryException {
      return message;
    }
  };
}
