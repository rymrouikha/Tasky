import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [AuthRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Feriel. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.firestore, this.auth);

  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  @override
  AppUser? get currentUser {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.currentUser');
  }

  @override
  Future<void> requestCode(String phone) {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.requestCode');
  }

  @override
  Future<AppUser?> verifyCode({required String phone, required String code}) {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.verifyCode');
  }

  @override
  Future<AppUser> completeRegistration({
    required String phone,
    required String name,
    required String city,
  }) {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.completeRegistration');
  }

  @override
  Future<void> signOut() {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.signOut');
  }

  @override
  Future<void> deleteAccount(String userId) {
    // TODO(Feriel): implement with Firebase Auth (phone) and Firestore.
    throw UnimplementedError('FirebaseAuthRepository.deleteAccount');
  }
}
