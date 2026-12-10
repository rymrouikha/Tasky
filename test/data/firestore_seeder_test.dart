import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/seed/firestore_seeder.dart';

import 'test_support.dart';

/// FirestoreSeeder against an in-memory fake of Cloud Firestore.
void main() {
  late FakeFirebaseFirestore firestore;
  late InMemoryDatabase seed;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    seed = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
    SeedData.populate(seed);
  });

  FirestoreSeeder seeder() => FirestoreSeeder(firestore, clock: () => fixedNow);

  Future<int> count(String collection) async =>
      (await firestore.collection(collection).get()).size;

  test(
    'writes every seed collection with toMap() and the meta/seed marker',
    () async {
      expect(await seeder().seed(), isTrue);

      expect(await count('users'), seed.users.length);
      expect(await count('tasks'), seed.tasks.length);
      expect(await count('applications'), seed.applications.length);
      expect(await count('reviews'), seed.reviews.length);
      expect(await count('notifications'), seed.notifications.length);
      final messages = await firestore.collectionGroup('messages').get();
      expect(messages.size, seed.messages.length);

      // Documents read back into equal models (id = document id).
      final poster = await firestore
          .collection('tasks')
          .doc(SeedData.taskPosterId)
          .get();
      expect(
        Task.fromMap(poster.id, poster.data()!).toMap(),
        seed.taskById(SeedData.taskPosterId).toMap(),
      );
      final me = await firestore.collection('users').doc(SeedData.meId).get();
      expect(
        AppUser.fromMap(me.id, me.data()!).name,
        seed.userById(SeedData.meId).name,
      );

      final message = seed.messages.first;
      final stored = await firestore
          .collection('threads')
          .doc(message.taskId)
          .collection('messages')
          .doc(message.id)
          .get();
      expect(
        Message.fromMap(stored.id, stored.data()!).toMap(),
        message.toMap(),
      );

      final marker = await firestore.collection('meta').doc('seed').get();
      expect(marker.exists, isTrue);
      expect(marker.data()!['seededAt'], fixedNow.millisecondsSinceEpoch);
    },
  );

  test('skips when meta/seed already exists', () async {
    await firestore.collection('meta').doc('seed').set({'seededAt': 1});

    expect(await seeder().seed(), isFalse);
    expect(await count('users'), 0);
    expect(await count('tasks'), 0);
  });

  test('a second run writes nothing new', () async {
    expect(await seeder().seed(), isTrue);
    await firestore.collection('tasks').doc(SeedData.taskPosterId).delete();

    expect(await seeder().seed(), isFalse);
    expect(await count('tasks'), seed.tasks.length - 1);
  });
}
