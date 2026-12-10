import 'package:tasky/data/repositories/repository_exception.dart';

/// Typed, checked reads from a map produced by a model's `toMap()` (a
/// Firestore document or a row of the local cache).
///
/// Every model's `fromMap` goes through this class so bad data fails the same
/// way everywhere: a missing key, a wrong type or an unknown enum name throws
/// a [RepositoryException] instead of a `TypeError` that would crash a screen.
///
/// Encoding rules shared by all models:
/// - enums are stored by `.name`;
/// - dates are stored as `millisecondsSinceEpoch` (int);
/// - nullable fields are omitted when null (written with `'key': ?value`).
class MapReader {
  const MapReader(this.map, this.model);

  final Map<String, Object?> map;

  /// Model name used in error messages, e.g. "Task".
  final String model;

  RepositoryException _bad(String key, String expected) =>
      RepositoryException.invalidInput(
        '$model.$key: expected $expected, got ${map[key]?.runtimeType}.',
      );

  T _required<T>(String key, String expected) {
    final value = map[key];
    if (value is T) return value;
    throw _bad(key, expected);
  }

  T? _optional<T>(String key, String expected) {
    final value = map[key];
    if (value == null || value is T) return value as T?;
    throw _bad(key, expected);
  }

  String string(String key) => _required<String>(key, 'a string');

  String? stringOrNull(String key) => _optional<String>(key, 'a string');

  int integer(String key) => _required<num>(key, 'a number').toInt();

  bool boolean(String key, {bool fallback = false}) =>
      _optional<bool>(key, 'a bool') ?? fallback;

  DateTime date(String key) =>
      DateTime.fromMillisecondsSinceEpoch(integer(key));

  T enumValue<T extends Enum>(String key, List<T> values) =>
      _byName(values, string(key), key);

  T? enumOrNull<T extends Enum>(String key, List<T> values) {
    final name = stringOrNull(key);
    return name == null ? null : _byName(values, name, key);
  }

  /// A list of strings; missing means empty.
  List<String> strings(String key) {
    final list = _optional<List<Object?>>(key, 'a list') ?? const [];
    return [
      for (final item in list)
        if (item is String) item else throw _bad(key, 'a list of strings'),
    ];
  }

  /// A set of enum values stored as a list of names; missing means empty.
  Set<T> enumSet<T extends Enum>(String key, List<T> values) => {
    for (final name in strings(key)) _byName(values, name, key),
  };

  /// A map keyed by enum name whose values are enum names; missing means
  /// empty.
  Map<K, V> enumMap<K extends Enum, V extends Enum>(
    String key,
    List<K> keys,
    List<V> values,
  ) {
    final raw = _optional<Map<Object?, Object?>>(key, 'a map') ?? const {};
    return {
      for (final entry in raw.entries)
        _byName(keys, _name(entry.key, key), key): _byName(
          values,
          _name(entry.value, key),
          key,
        ),
    };
  }

  /// A list of nested maps; missing means empty.
  List<Map<String, Object?>> maps(String key) {
    final list = _optional<List<Object?>>(key, 'a list') ?? const [];
    return [
      for (final item in list)
        if (item is Map)
          item.cast<String, Object?>()
        else
          throw _bad(key, 'a list of maps'),
    ];
  }

  String _name(Object? value, String key) =>
      value is String ? value : throw _bad(key, 'enum names');

  T _byName<T extends Enum>(List<T> values, String name, String key) {
    final value = values.asNameMap()[name];
    if (value != null) return value;
    throw RepositoryException.invalidInput(
      '$model.$key: unknown value "$name".',
    );
  }
}
