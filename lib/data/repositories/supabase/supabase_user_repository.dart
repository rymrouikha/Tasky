import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/data/repositories/supabase/supabase_user_helpers.dart';

/// Supabase implementation of [UserRepository].
///
/// Privacy: the signed-in person reads their own full row from `users`;
/// everyone else comes from the `public_profiles` view (no phone, no
/// Telegram). Contact details only come from `contact_links()`, once a task
/// is assigned. Stats, badges and deletion are SQL functions (see
/// `supabase/migrations/20261212000000_auth_users.sql`), so the rules hold
/// whatever the app sends.
class SupabaseUserRepository implements UserRepository {
  /// [onOwnProfileSaved] receives the signed-in person's row after a profile
  /// edit or a badge request, so `SupabaseAuthRepository.currentUser` stays
  /// up to date (pass its `remember`).
  SupabaseUserRepository(this.client, {this.onOwnProfileSaved});

  final SupabaseClient client;
  final void Function(AppUser user)? onOwnProfileSaved;

  String? get _myId => client.auth.currentUser?.id;

  // ---- Reading ------------------------------------------------------------

  @override
  Future<AppUser> getById(String id) => guardSupabase(() async {
    final rows = await client
        .from(
          id == _myId ? SupabaseTables.users : SupabaseTables.publicProfiles,
        )
        .select()
        .eq('id', id);
    final row = firstRowOrNull(rows);
    if (row == null) throw RepositoryException.notFound('User');
    return _user(row);
  });

  /// One query on `public_profiles`, so the signed-in person's own entry has
  /// no phone or Telegram either (use [getById] for the full own profile).
  @override
  Future<Map<String, AppUser>> getByIds(Iterable<String> ids) =>
      guardSupabase(() async {
        final wanted = ids.toSet();
        if (wanted.isEmpty) return <String, AppUser>{};
        final rows = await client
            .from(SupabaseTables.publicProfiles)
            .select()
            .inFilter('id', wanted.toList());
        final users = {for (final row in rows) row['id'] as String: _user(row)};
        if (users.length != wanted.length) {
          throw RepositoryException.notFound('User');
        }
        return users;
      });

  @override
  Future<UserStats> statsFor(String userId) async =>
      (await statsForMany([userId]))[userId]!;

  @override
  Future<Map<String, UserStats>> statsForMany(Iterable<String> userIds) =>
      guardSupabase(() async {
        final ids = userIds.toSet();
        if (ids.isEmpty) return <String, UserStats>{};
        return userStatsByIdFromRows(ids, await _statsRows(ids));
      });

  /// Fetches the people who offer skills (narrowed by city, category and
  /// badge on the server), the viewer's blocks and everyone's ratings, then
  /// filters and sorts with [rankProviders], like the in-memory backend.
  @override
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  }) => guardSupabase(() async {
    var query = client
        .from(SupabaseTables.publicProfiles)
        .select()
        .eq(column('isDeleted'), false)
        .neq('id', viewerId);
    final category = filter.category;
    if (category != null) {
      // skills is jsonb: give JSON text. A Dart List would be sent as a
      // Postgres array literal ({design}), which jsonb refuses.
      query = query.contains('skills', jsonEncode([category.name]));
    }
    final city = filter.city;
    if (city != null) query = query.eq('city', city);
    final badge = filter.badge;
    if (badge != null) {
      query = query.contains('verifications', {
        badge.name: VerificationStatus.verified.name,
      });
    }
    final candidates = [for (final row in await query) _user(row)]
        .where((u) => u.canBeHired)
        .toList();
    if (candidates.isEmpty) return <AppUser>[];

    final blockRows = await client
        .from(SupabaseTables.blocks)
        .select('blocker_id, blocked_id');
    final stats = userStatsByIdFromRows({
      for (final u in candidates) u.id,
    }, await _statsRows(candidates.map((u) => u.id)));
    final ranked = rankProviders(
      candidates: candidates,
      viewerId: viewerId,
      blockedIds: blockedIdsFromRows(viewerId, blockRows),
      providerAverages: {
        for (final e in stats.entries) e.key: e.value.providerRating.average,
      },
      filter: filter,
    );
    return ranked.skip(offset).take(limit).toList();
  });

  @override
  Future<ContactLinks> contactLinksFor({
    required String taskId,
    required String viewerId,
  }) => guardSupabase(() async {
    if (viewerId != _myId) {
      throw RepositoryException.notAllowed('You are not part of this task.');
    }
    // Row-level security hides direct requests from outsiders: for them the
    // task does not exist (notFound).
    final task = firstRowOrNull(
      await client
          .from(SupabaseTables.tasks)
          .select(
            'owner_id, assigned_provider_id, direct_request_to_id, status',
          )
          .eq('id', taskId),
    );
    if (task == null) throw RepositoryException.notFound('Task');

    final providerId = task['assigned_provider_id'] as String?;
    final isParticipant =
        viewerId == task['owner_id'] ||
        viewerId == providerId ||
        viewerId == task['direct_request_to_id'];
    if (!isParticipant) {
      throw RepositoryException.notAllowed('You are not part of this task.');
    }
    final status = task['status'];
    final isAssignedOrDone =
        status == TaskStatus.assigned.name ||
        status == TaskStatus.completed.name;
    if (providerId == null || !isAssignedOrDone) {
      throw RepositoryException.invalidState(
        'Contact links are available once the task is assigned.',
      );
    }

    final rows = await client.rpc<List<dynamic>>(
      'contact_links',
      params: {'p_task_id': taskId},
    );
    if (rows.isEmpty) {
      throw RepositoryException.invalidState(
        'Contact links are available once the task is assigned.',
      );
    }
    final link = rows.first as Map<String, dynamic>;
    final otherId = link['user_id'] as String;
    final profile = await client
        .from(SupabaseTables.publicProfiles)
        .select('name')
        .eq('id', otherId)
        .single();
    return ContactLinks(
      userId: otherId,
      name: profile['name'] as String,
      phone: link['phone'] as String,
      telegram: link['telegram'] as String?,
    );
  });

  // ---- Writing ------------------------------------------------------------

  /// Same validation as the in-memory backend. A deleted account is refused
  /// by the server (42501 -> notAllowed).
  @override
  Future<AppUser> updateProfile(AppUser updated) => guardSupabase(() async {
    if (updated.id != _myId) {
      throw RepositoryException.notAllowed('You can only edit your profile.');
    }
    final name = updated.name.trim();
    final bio = updated.bio.trim();
    if (name.isEmpty || updated.city.trim().isEmpty) {
      throw RepositoryException.invalidInput('Name and city are required.');
    }
    if (bio.length > 200) {
      throw RepositoryException.invalidInput(
        'Bio is limited to 200 characters.',
      );
    }
    if (updated.portfolio.length > 6) {
      throw RepositoryException.invalidInput(
        'Portfolio is limited to 6 items.',
      );
    }
    if (updated.customTags.length > 5) {
      throw RepositoryException.invalidInput('Up to 5 custom tags.');
    }
    final edited = AppUser(
      id: updated.id,
      phone: '',
      name: name,
      city: updated.city,
      bio: bio,
      avatarAsset: updated.avatarAsset,
      telegram: cleanTelegram(updated.telegram),
      skills: updated.skills,
      customTags: updated.customTags,
      portfolio: updated.portfolio,
    );
    final row = firstRowOrNull(
      await client
          .from(SupabaseTables.users)
          .update(profileUpdateRow(edited))
          .eq('id', updated.id)
          .select(),
    );
    if (row == null) throw RepositoryException.notFound('User');
    return _saved(_user(row));
  });

  /// Rules and errors are in `submit_verification()`, the same as the
  /// in-memory backend's.
  @override
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
    VerificationMethod? method,
    String? universityEmail,
  }) => guardSupabase(() async {
    if (userId != _myId) {
      throw RepositoryException.notAllowed('You can only verify yourself.');
    }
    final row = await client.rpc<Map<String, dynamic>>(
      'submit_verification',
      params: {
        'p_type': type.name,
        'p_method': method?.name,
        'p_university_email': universityEmail,
      },
    );
    return _saved(_user(row));
  });

  // ---- Helpers ------------------------------------------------------------

  Future<List<Map<String, dynamic>>> _statsRows(Iterable<String> ids) async {
    final rows = await client.rpc<List<dynamic>>(
      'user_stats',
      params: {'ids': ids.toList()},
    );
    return rows.cast<Map<String, dynamic>>();
  }

  AppUser _saved(AppUser user) {
    onOwnProfileSaved?.call(user);
    return user;
  }

  static AppUser _user(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return AppUser.fromMap(id, map);
  }
}
