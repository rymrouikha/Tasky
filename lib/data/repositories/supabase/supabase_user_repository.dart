import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [UserRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Feriel. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseUserRepository implements UserRepository {
  SupabaseUserRepository(this.client);

  final SupabaseClient client;

  @override
  Future<AppUser> getById(String id) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.getById');
  }

  @override
  Future<Map<String, AppUser>> getByIds(Iterable<String> ids) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.getByIds');
  }

  @override
  Future<UserStats> statsFor(String userId) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.statsFor');
  }

  @override
  Future<Map<String, UserStats>> statsForMany(Iterable<String> userIds) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.statsForMany');
  }

  @override
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  }) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.searchProviders');
  }

  @override
  Future<AppUser> updateProfile(AppUser updated) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.updateProfile');
  }

  @override
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
    VerificationMethod? method,
    String? universityEmail,
  }) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.submitVerification');
  }

  @override
  Future<ContactLinks> contactLinksFor({
    required String taskId,
    required String viewerId,
  }) {
    // TODO(Feriel): implement with the users table, public_profiles and contact_links().
    throw UnimplementedError('SupabaseUserRepository.contactLinksFor');
  }
}
