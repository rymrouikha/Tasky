import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repository_exception.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Pure helpers of `SupabaseUserRepository` (no network), unit tested in
/// test/data/supabase_user_helpers_test.dart.

/// The first row of a query, or null when there is none.
///
/// Used instead of `maybeSingle()`: in postgrest 2.9.2, an error on a
/// `maybeSingle()` query loses its Postgres code (it becomes the HTTP
/// status, e.g. "400"), so a refusal (42501, notAllowed) would reach the
/// screens as invalidState. Filter on a unique column (id) when using it.
Map<String, dynamic>? firstRowOrNull(List<Map<String, dynamic>> rows) =>
    rows.isEmpty ? null : rows.first;

/// Columns a profile edit (P3) may write. Never id, phone, badges or
/// is_deleted: the users guard trigger refuses those anyway.
const List<String> profileColumns = [
  'name',
  'city',
  'bio',
  'avatar_asset',
  'telegram',
  'skills',
  'custom_tags',
  'portfolio',
];

/// The `update` body for a profile edit: the editable columns of [user], from
/// its `toMap()`. A null avatar or Telegram is sent as an explicit null so
/// the stored value is removed (`toMap()` leaves null fields out).
Map<String, Object?> profileUpdateRow(AppUser user) {
  final row = toRow(user.id, user.toMap());
  return {for (final key in profileColumns) key: row[key]};
}

/// Telegram usernames are 5 to 32 letters, digits or underscores. A leading
/// "@" is accepted and removed; an empty value means "none". Same rule as
/// the in-memory backend.
String? cleanTelegram(String? raw) {
  var handle = raw?.trim() ?? '';
  if (handle.startsWith('@')) handle = handle.substring(1);
  if (handle.isEmpty) return null;
  if (!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(handle)) {
    throw RepositoryException.invalidInput('Invalid Telegram username.');
  }
  return handle;
}

/// One row of `user_stats()` as [UserStats].
UserStats userStatsFromRow(Map<String, dynamic> row) {
  ReviewSummary summary(String average, String count) {
    final n = _int(row[count], count);
    return n == 0
        ? ReviewSummary.empty
        : ReviewSummary(average: _double(row[average], average), count: n);
  }

  return UserStats(
    providerRating: summary('provider_average', 'provider_count'),
    clientRating: summary('client_average', 'client_count'),
    tasksCompletedAsProvider: _int(
      row['tasks_completed_as_provider'],
      'tasks_completed_as_provider',
    ),
    tasksCompletedAsClient: _int(
      row['tasks_completed_as_client'],
      'tasks_completed_as_client',
    ),
  );
}

/// `user_stats()` rows keyed by user id, requiring one row per id of [ids]:
/// a missing one is an unknown user (notFound), like the in-memory backend.
Map<String, UserStats> userStatsByIdFromRows(
  Set<String> ids,
  List<Map<String, dynamic>> rows,
) {
  final byId = {
    for (final row in rows) row['user_id'] as String: userStatsFromRow(row),
  };
  for (final id in ids) {
    if (!byId.containsKey(id)) throw RepositoryException.notFound('User');
  }
  return byId;
}

/// Provider search (H4) on already-fetched profiles, with the same rules and
/// order as `InMemoryUserRepository.searchProviders`: people who offer at
/// least one skill, not the viewer, not blocked in either direction
/// ([blockedIds]), matching every set field of [filter]; best provider
/// rating first ([providerAverages], 0 when absent), then by name.
List<AppUser> rankProviders({
  required Iterable<AppUser> candidates,
  required String viewerId,
  required Set<String> blockedIds,
  required Map<String, double> providerAverages,
  ProviderFilter filter = ProviderFilter.empty,
}) {
  final query = filter.query.trim().toLowerCase();
  double average(AppUser user) => providerAverages[user.id] ?? 0;

  bool matches(AppUser user) {
    if (user.id == viewerId) return false;
    if (!user.canBeHired) return false;
    if (blockedIds.contains(user.id)) return false;
    if (filter.category != null && !user.skills.contains(filter.category)) {
      return false;
    }
    if (filter.city != null && user.city != filter.city) return false;
    if (filter.badge != null && !user.badges.contains(filter.badge)) {
      return false;
    }
    final minRating = filter.minRating;
    if (minRating != null && average(user) < minRating) return false;
    if (query.isNotEmpty) {
      final inName = user.name.toLowerCase().contains(query);
      final inTags = user.customTags.any(
        (t) => t.toLowerCase().contains(query),
      );
      if (!inName && !inTags) return false;
    }
    return true;
  }

  return candidates.where(matches).toList()..sort((a, b) {
    final byRating = average(b).compareTo(average(a));
    return byRating != 0 ? byRating : a.name.compareTo(b.name);
  });
}

/// The ids [viewerId] must not see, from rows of `blocks` (row-level
/// security returns only the rows where the viewer is one of the two).
Set<String> blockedIdsFromRows(
  String viewerId,
  List<Map<String, dynamic>> rows,
) => {
  for (final row in rows)
    if (row['blocker_id'] == viewerId)
      row['blocked_id'] as String
    else
      row['blocker_id'] as String,
};

int _int(Object? value, String column) {
  if (value is num) return value.toInt();
  throw RepositoryException.invalidInput('user_stats: bad "$column": $value');
}

double _double(Object? value, String column) {
  if (value is num) return value.toDouble();
  throw RepositoryException.invalidInput('user_stats: bad "$column": $value');
}
