import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/data/repositories/repository_exception.dart';

/// A value plus where it came from. [fromCache] is true when the server could
/// not be reached and the last saved copy was used instead (the UI can show
/// the offline banner or a "last updated" hint).
class CachedResult<T> {
  const CachedResult({required this.data, required this.fromCache});

  final T data;
  final bool fromCache;
}

/// Network-first read with an offline fallback.
///
/// Runs [fetch]; on success saves `encode(result)` in the local cache under
/// [key] and returns it with `fromCache: false`. If [fetch] throws a
/// [RepositoryException] and a saved copy exists, returns `decode(copy)` with
/// `fromCache: true`; with no saved copy the exception is rethrown.
///
/// ```dart
/// final result = await cached<List<Task>>(
///   db: db,
///   key: 'tasks/browse',
///   fetch: () => remote.browse(viewerId: me),
///   encode: (tasks) => [for (final t in tasks) {'id': t.id, ...t.toMap()}],
///   decode: (json) => [
///     for (final m in (json! as List).cast<Map<String, Object?>>())
///       Task.fromMap(m['id']! as String, m),
///   ],
/// );
/// ```
Future<CachedResult<T>> cached<T>({
  required AppDatabase db,
  required String key,
  required Future<T> Function() fetch,
  required Object? Function(T) encode,
  required T Function(Object?) decode,
}) async {
  final T result;
  try {
    result = await fetch();
  } on RepositoryException {
    final saved = await db.getCache(key);
    if (saved == null) rethrow;
    return CachedResult(data: decode(saved.value), fromCache: true);
  }
  await db.putCache(key, encode(result));
  return CachedResult(data: result, fromCache: false);
}
