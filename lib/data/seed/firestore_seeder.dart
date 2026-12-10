import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/repositories/firebase/firebase_guard.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/seed/seed_data.dart';

/// Copies the demo content of [SeedData] into Cloud Firestore, so the team's
/// Firebase repositories start with the same data as the in-memory backend.
///
/// Layout (document id = model id, fields = the model's `toMap()`):
///
///   users/{userId}
///   tasks/{taskId}
///   applications/{applicationId}
///   reviews/{reviewId}
///   threads/{taskId}/messages/{messageId}
///   notifications/{notificationId}
///   meta/seed                      written last, marks the seed as done
///
/// Runs once: if `meta/seed` exists nothing is written. Debug tool only
/// (button at the bottom of P5 in debug builds on the Firebase backend).
class FirestoreSeeder {
  FirestoreSeeder(this._firestore, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;

  /// "Now" for the seed: every seed date is relative to it.
  final DateTime Function() _clock;

  /// Firestore accepts at most 500 writes in one batch.
  static const int _batchLimit = 500;

  DocumentReference<Map<String, dynamic>> get _marker =>
      _firestore.collection('meta').doc('seed');

  /// Writes the seed. Returns false (and writes nothing) when it was already
  /// done. Firebase errors arrive as a `RepositoryException`.
  Future<bool> seed() => guardFirebase(() async {
    if ((await _marker.get()).exists) return false;

    final db = InMemoryDatabase(latency: Duration.zero, clock: _clock);
    SeedData.populate(db);

    final writes =
        <(DocumentReference<Map<String, dynamic>>, Map<String, Object?>)>[
          for (final u in db.users)
            (_firestore.collection('users').doc(u.id), u.toMap()),
          for (final t in db.tasks)
            (_firestore.collection('tasks').doc(t.id), t.toMap()),
          for (final a in db.applications)
            (_firestore.collection('applications').doc(a.id), a.toMap()),
          for (final r in db.reviews)
            (_firestore.collection('reviews').doc(r.id), r.toMap()),
          for (final m in db.messages)
            (
              _firestore
                  .collection('threads')
                  .doc(m.taskId)
                  .collection('messages')
                  .doc(m.id),
              m.toMap(),
            ),
          for (final n in db.notifications)
            (_firestore.collection('notifications').doc(n.id), n.toMap()),
        ];

    for (var start = 0; start < writes.length; start += _batchLimit) {
      final batch = _firestore.batch();
      for (final (ref, data) in writes.skip(start).take(_batchLimit)) {
        batch.set(ref, data);
      }
      await batch.commit();
    }

    // Last, so an interrupted seed is retried instead of skipped.
    await _marker.set({
      'seededAt': _clock().millisecondsSinceEpoch,
      'documents': writes.length,
    });
    return true;
  });
}
