import 'dart:async';
import 'dart:developer' as developer;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/phone_number.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/data/repositories/supabase/supabase_user_helpers.dart';

/// Supabase implementation of [AuthRepository]: phone number + SMS code
/// (Supabase Auth), and the signed-in person's own row of `users`.
///
/// Create it with [load] before `runApp`: the saved session is restored and
/// the own row read once, so [currentUser] stays synchronous as the
/// interface requires (same pattern as `SqliteSettingsRepository.load`).
///
/// A user's id is their Supabase Auth id (`auth.uid()` as text). The server
/// rules are in `supabase/migrations/` (row-level security, the users guard
/// trigger and `delete_my_account()`).
class SupabaseAuthRepository implements AuthRepository {
  /// Prefer [load]. [initialUser] is the signed-in user, if any.
  /// [beforeSignOut] runs before the session ends, while requests are still
  /// authenticated (the app unregisters this device's push token there).
  SupabaseAuthRepository(
    this.client, {
    AppUser? initialUser,
    this.beforeSignOut,
  }) : _current = initialUser;

  /// Restores the session saved by `Supabase.initialize` and reads the
  /// signed-in user's own row. Nobody is signed in when there is no session,
  /// no row yet (registration not finished) or a deleted account. When the
  /// row cannot be read (offline...), the error is logged and the app starts
  /// on the sign-in screen rather than not at all.
  static Future<SupabaseAuthRepository> load(
    SupabaseClient client, {
    Future<void> Function()? beforeSignOut,
  }) async {
    AppUser? user;
    final authUser = client.auth.currentUser;
    if (authUser != null) {
      try {
        user = await guardSupabase(() => _readOwnRow(client, authUser.id));
      } on RepositoryException catch (e) {
        developer.log('Could not restore the session: $e', name: 'tasky.auth');
      }
    }
    return SupabaseAuthRepository(
      client,
      initialUser: user,
      beforeSignOut: beforeSignOut,
    );
  }

  final SupabaseClient client;

  /// Runs at the start of [signOut] (see the constructor).
  final Future<void> Function()? beforeSignOut;
  AppUser? _current;
  final StreamController<AppUser?> _changes =
      StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _current;

  /// Fires with the new signed-in user (or null) after every change: sign
  /// in, registration, profile edit ([remember]), sign out, deletion.
  Stream<AppUser?> get changes => _changes.stream;

  /// Keeps [currentUser] up to date after the user repository saved the
  /// signed-in person's row (profile, badges). Other users are ignored.
  void remember(AppUser user) {
    if (user.id != _current?.id) return;
    _set(user);
  }

  @override
  Future<void> requestCode(String phone) => guardSupabase(() async {
    await client.auth.signInWithOtp(phone: toE164(phone));
  });

  @override
  Future<AppUser?> verifyCode({required String phone, required String code}) =>
      guardSupabase(() async {
        final e164 = toE164(phone);
        // Same check as the in-memory backend, without a network call.
        if (!RegExp(r'^\d{6}$').hasMatch(code)) {
          throw RepositoryException.invalidInput('Wrong code.');
        }
        final response = await client.auth.verifyOTP(
          type: OtpType.sms,
          phone: e164,
          token: code,
        );
        final authId = response.user?.id ?? client.auth.currentUser?.id;
        if (authId == null) {
          throw RepositoryException.invalidState('No session after the code.');
        }
        // No row yet: a new number. The session stays open for
        // completeRegistration, but nobody is "signed in" for the app yet.
        final user = await _readOwnRow(client, authId);
        if (user != null) _set(user);
        return user;
      });

  @override
  Future<AppUser> completeRegistration({
    required String phone,
    required String name,
    required String city,
  }) => guardSupabase(() async {
    final normalized = normalizePhone(phone);
    if (name.trim().isEmpty) {
      throw RepositoryException.invalidInput('Name is required.');
    }
    if (city.trim().isEmpty) {
      throw RepositoryException.invalidInput('City is required.');
    }
    final authUser = client.auth.currentUser;
    if (authUser == null || nationalFromE164(authUser.phone) != normalized) {
      throw RepositoryException.notAllowed(
        'Verify the code sent to this number first.',
      );
    }
    final user = AppUser(
      id: authUser.id,
      phone: normalized,
      name: name.trim(),
      city: city.trim(),
    );
    // Same phone or id already registered: 23505 -> invalidState, like the
    // in-memory "This number already has an account".
    final row = await client
        .from(SupabaseTables.users)
        .insert(toRow(user.id, user.toMap()))
        .select()
        .single();
    final (id, map) = fromRow(row);
    final saved = AppUser.fromMap(id, map);
    _set(saved);
    return saved;
  });

  @override
  Future<void> signOut() async {
    await beforeSignOut?.call();
    try {
      await guardSupabase(() => client.auth.signOut());
    } finally {
      // Supabase drops the local session before telling the server, so the
      // app is signed out even when that last request fails.
      _set(null);
    }
  }

  @override
  Future<void> deleteAccount(String userId) => guardSupabase(() async {
    final me = _current;
    if (me == null || me.id != userId) {
      throw RepositoryException.notAllowed(
        'You can only delete your own account.',
      );
    }
    // Anonymises the row, closes open work, removes notifications, blocks,
    // push tokens and the Auth user (see delete_my_account()). Already
    // deleted: P0001 -> invalidState.
    await client.rpc<void>('delete_my_account');
    _set(null);
    await client.auth.signOut();
  });

  void _set(AppUser? user) {
    _current = user;
    _changes.add(user);
  }

  /// The signed-in person's full row, or null when there is none (or it
  /// belongs to a deleted account).
  static Future<AppUser?> _readOwnRow(SupabaseClient client, String id) async {
    // A list, not maybeSingle(): see firstRowOrNull.
    final row = firstRowOrNull(
      await client.from(SupabaseTables.users).select().eq('id', id),
    );
    if (row == null) return null;
    final (rowId, map) = fromRow(row);
    final user = AppUser.fromMap(rowId, map);
    return user.isDeleted ? null : user;
  }
}
