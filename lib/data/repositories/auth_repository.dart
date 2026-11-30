import 'package:tasky/data/models/models.dart';

/// Sign-in with a phone number and a one-time code (feature F1).
///
/// Flow: [requestCode] -> [verifyCode]. If [verifyCode] returns null the
/// number is new, so the app shows the details screen and then calls
/// [completeRegistration].
abstract interface class AuthRepository {
  /// The signed-in user, or null when nobody is signed in. Synchronous
  /// because the session is already known when the app starts.
  AppUser? get currentUser;

  /// Sends a 6-digit code by SMS (simulated in version 1).
  Future<void> requestCode(String phone);

  /// Checks the code. Returns the existing user (and signs them in), or null
  /// when the number has no account yet.
  Future<AppUser?> verifyCode({required String phone, required String code});

  /// Creates the account of a new user and signs them in.
  Future<AppUser> completeRegistration({
    required String phone,
    required String name,
    required String city,
  });

  Future<void> signOut();

  /// "Delete account" (P5). Anonymises the profile (name, bio, photo, skills,
  /// phone and badges are erased and `AppUser.isDeleted` becomes true), closes
  /// the person's open tasks and pending applications, erases their
  /// notifications and blocks, then signs them out. Tasks already assigned or
  /// completed stay, so the other person's history and chat remain readable.
  Future<void> deleteAccount(String userId);
}
