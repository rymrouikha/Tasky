import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/repositories/repository_exception.dart';

/// Runs [body] and turns Supabase errors into the app's single
/// [RepositoryException], so screens keep one `on RepositoryException` catch
/// whatever the backend.
///
/// ```dart
/// Future<Task> getById(String id) => guardSupabase(() async {
///   final row = await client
///       .from(SupabaseTables.tasks)
///       .select()
///       .eq('id', id)
///       .maybeSingle();
///   if (row == null) throw RepositoryException.notFound('Task');
///   final (rowId, map) = fromRow(row);
///   return Task.fromMap(rowId, map);
/// });
/// ```
///
/// Mapping:
/// - [PostgrestException] (database, row-level security) by Postgres or
///   PostgREST error code;
/// - [AuthException] (phone sign-in) by its code;
/// - no network ([ClientException], [SocketException], [TimeoutException]) to
///   [RepositoryErrorType.invalidState], so `cached()` can fall back to the
///   saved copy.
///
/// A [RepositoryException] thrown inside [body] passes through unchanged.
Future<T> guardSupabase<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on PostgrestException catch (e) {
    throw RepositoryException(
      postgrestErrorType(e.code),
      'postgrest/${e.code}: ${e.message}',
    );
  } on AuthException catch (e) {
    throw RepositoryException(
      authErrorType(e.code),
      'auth/${e.code ?? e.statusCode}: ${e.message}',
    );
  } on ClientException catch (e) {
    throw RepositoryException.invalidState('network: ${e.message}');
  } on SocketException catch (e) {
    throw RepositoryException.invalidState('network: ${e.message}');
  } on TimeoutException catch (e) {
    throw RepositoryException.invalidState('network: timeout ${e.duration}');
  }
}

/// Postgres (5-character SQLSTATE) and PostgREST (`PGRST...`) codes.
/// Unknown codes are [RepositoryErrorType.invalidState].
RepositoryErrorType postgrestErrorType(String? code) => switch (code) {
  // .single() found no row; no_data_found raised by our SQL functions.
  'PGRST116' || 'P0002' => RepositoryErrorType.notFound,
  // Row-level security refused, or no permission on the table / column.
  '42501' || 'PGRST301' || 'PGRST302' => RepositoryErrorType.notAllowed,
  // Bad value: not-null, check constraint, wrong type, bad foreign key,
  // invalid_parameter_value raised by our SQL functions.
  '23502' ||
  '22023' ||
  '23503' ||
  '23514' ||
  '22P02' ||
  '22001' ||
  'PGRST100' => RepositoryErrorType.invalidInput,
  // Unique violation: already applied, already reviewed... Also P0001, a
  // plain `raise exception` in our SQL functions (wrong state).
  '23505' || 'P0001' => RepositoryErrorType.invalidState,
  _ => RepositoryErrorType.invalidState,
};

/// Supabase Auth error codes
/// (https://supabase.com/docs/guides/auth/debugging/error-codes).
/// Unknown codes (rate limits, network...) are
/// [RepositoryErrorType.invalidState].
RepositoryErrorType authErrorType(String? code) => switch (code) {
  'user_not_found' => RepositoryErrorType.notFound,
  'otp_expired' ||
  'invalid_credentials' ||
  'validation_failed' ||
  'phone_not_confirmed' ||
  'bad_jwt' => RepositoryErrorType.invalidInput,
  'user_banned' ||
  'phone_provider_disabled' ||
  'signup_disabled' ||
  'session_not_found' ||
  'no_authorization' => RepositoryErrorType.notAllowed,
  _ => RepositoryErrorType.invalidState,
};
