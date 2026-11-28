import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/phone_number.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Fake sign-in: no SMS is sent and any 6-digit code is accepted, except
/// [rejectedTestCode], which lets you test the "wrong code" error state.
///
/// Tip: the seed user's number is 555 12 34 56. Any other number is treated
/// as a new user and goes through the details screen.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository(this._db);

  final InMemoryDatabase _db;

  static const String rejectedTestCode = '000000';

  @override
  AppUser? get currentUser {
    final id = _db.currentUserId;
    return id == null ? null : _db.userById(id);
  }

  @override
  Future<void> requestCode(String phone) async {
    await _db.simulateLatency();
    normalizePhone(phone); // Throws when the number is malformed.
  }

  @override
  Future<AppUser?> verifyCode({
    required String phone,
    required String code,
  }) async {
    await _db.simulateLatency();
    final normalized = normalizePhone(phone);
    if (!RegExp(r'^\d{6}$').hasMatch(code) || code == rejectedTestCode) {
      throw RepositoryException.invalidInput('Wrong code.');
    }
    final existing = _db.userByPhone(normalized);
    if (existing != null) _db.currentUserId = existing.id;
    return existing;
  }

  @override
  Future<AppUser> completeRegistration({
    required String phone,
    required String name,
    required String city,
  }) async {
    await _db.simulateLatency();
    final normalized = normalizePhone(phone);
    if (name.trim().isEmpty) {
      throw RepositoryException.invalidInput('Name is required.');
    }
    if (city.trim().isEmpty) {
      throw RepositoryException.invalidInput('City is required.');
    }
    if (_db.userByPhone(normalized) != null) {
      throw RepositoryException.invalidState(
        'This number already has an account.',
      );
    }
    final user = AppUser(
      id: _db.newId('u'),
      phone: normalized,
      name: name.trim(),
      city: city.trim(),
    );
    _db.saveUser(user);
    _db.currentUserId = user.id;
    return user;
  }

  @override
  Future<void> signOut() async {
    await _db.simulateLatency();
    _db.currentUserId = null;
  }
}
