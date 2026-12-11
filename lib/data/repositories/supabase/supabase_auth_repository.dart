import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/core/services/push_service.dart';

/// Supabase implementation of [AuthRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Feriel. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this.client);

  final SupabaseClient client;

  @override
  AppUser? get currentUser {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    throw UnimplementedError('SupabaseAuthRepository.currentUser');
  }

  @override
  Future<void> requestCode(String phone) {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    throw UnimplementedError('SupabaseAuthRepository.requestCode');
  }

  @override
  Future<AppUser?> verifyCode({required String phone, required String code}) {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    throw UnimplementedError('SupabaseAuthRepository.verifyCode');
  }

  @override
  Future<AppUser> completeRegistration({
    required String phone,
    required String name,
    required String city,
  }) {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    throw UnimplementedError('SupabaseAuthRepository.completeRegistration');
  }

  @override
  Future<void> signOut() {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    // Uncomment this line when you implement: (before calling client.auth.signOut())
    // await PushService.instance.unregister();
    throw UnimplementedError('SupabaseAuthRepository.signOut');
  }

  @override
  Future<void> deleteAccount(String userId) {
    // TODO(Feriel): implement with Supabase Auth (phone OTP) and the users table.
    throw UnimplementedError('SupabaseAuthRepository.deleteAccount');
  }
}
