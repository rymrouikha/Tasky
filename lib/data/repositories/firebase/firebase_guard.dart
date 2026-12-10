import 'package:firebase_auth/firebase_auth.dart';
import 'package:tasky/data/repositories/repository_exception.dart';

/// Runs [body] and turns Firebase errors (`FirebaseException`, including
/// `FirebaseAuthException`) into the app's single
/// [RepositoryException], so screens keep one `on RepositoryException` catch
/// whatever the backend.
///
/// ```dart
/// Future<Task> getById(String id) => guardFirebase(() async {
///   final doc = await firestore.collection('tasks').doc(id).get();
///   if (!doc.exists) throw RepositoryException.notFound('Task');
///   return Task.fromMap(doc.id, doc.data()!);
/// });
/// ```
///
/// A [RepositoryException] thrown inside [body] passes through unchanged.
Future<T> guardFirebase<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on FirebaseAuthException catch (e) {
    throw RepositoryException(_authType(e.code), _describe(e));
  } on FirebaseException catch (e) {
    throw RepositoryException(_firestoreType(e.code), _describe(e));
  }
}

String _describe(FirebaseException e) =>
    '${e.plugin}/${e.code}: ${e.message ?? 'no message'}';

/// Firebase Auth codes. Anything unknown (network, quota...) is
/// [RepositoryErrorType.invalidState]: the action cannot be done right now.
RepositoryErrorType _authType(String code) => switch (code) {
  'user-not-found' => RepositoryErrorType.notFound,
  'invalid-phone-number' ||
  'invalid-verification-code' ||
  'invalid-verification-id' ||
  'missing-verification-code' ||
  'missing-phone-number' ||
  'invalid-credential' => RepositoryErrorType.invalidInput,
  'user-disabled' ||
  'operation-not-allowed' ||
  'requires-recent-login' ||
  'user-mismatch' => RepositoryErrorType.notAllowed,
  _ => RepositoryErrorType.invalidState,
};

/// Firestore (and other Firebase plugin) codes. "unavailable" (offline) and
/// every other code map to [RepositoryErrorType.invalidState].
RepositoryErrorType _firestoreType(String code) => switch (code) {
  'not-found' => RepositoryErrorType.notFound,
  'invalid-argument' || 'out-of-range' => RepositoryErrorType.invalidInput,
  'permission-denied' || 'unauthenticated' => RepositoryErrorType.notAllowed,
  _ => RepositoryErrorType.invalidState,
};
