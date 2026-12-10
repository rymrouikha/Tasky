import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [UserRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Feriel. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseUserRepository implements UserRepository {
  FirebaseUserRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<AppUser> getById(String id) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.getById');
  }

  @override
  Future<Map<String, AppUser>> getByIds(Iterable<String> ids) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.getByIds');
  }

  @override
  Future<UserStats> statsFor(String userId) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.statsFor');
  }

  @override
  Future<Map<String, UserStats>> statsForMany(Iterable<String> userIds) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.statsForMany');
  }

  @override
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  }) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.searchProviders');
  }

  @override
  Future<AppUser> updateProfile(AppUser updated) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.updateProfile');
  }

  @override
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
    VerificationMethod? method,
    String? universityEmail,
  }) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.submitVerification');
  }

  @override
  Future<ContactLinks> contactLinksFor({
    required String taskId,
    required String viewerId,
  }) {
    // TODO(Feriel): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseUserRepository.contactLinksFor');
  }
}
