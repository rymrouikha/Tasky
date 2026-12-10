import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';

import 'test_support.dart';

/// Round trip of every model through `toMap()` / `fromMap()`, using the seed
/// data. Most models compare only their id in `==`, so the maps are compared
/// instead: `toMap(fromMap(toMap(x))) == toMap(x)` checks every field.
void main() {
  late InMemoryDatabase db;

  setUp(() {
    db = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
    SeedData.populate(db);
  });

  void expectRoundTrip<T>(
    List<T> items,
    String Function(T) idOf,
    Map<String, Object?> Function(T) toMap,
    T Function(String, Map<String, Object?>) fromMap,
  ) {
    expect(items, isNotEmpty);
    for (final item in items) {
      final map = toMap(item);
      expect(map.containsKey('id'), isFalse, reason: 'id is the document id');
      final copy = fromMap(idOf(item), map);
      expect(idOf(copy), idOf(item));
      expect(toMap(copy), map);
    }
  }

  test('AppUser round trip (seed users)', () {
    expectRoundTrip<AppUser>(
      db.users,
      (u) => u.id,
      (u) => u.toMap(),
      AppUser.fromMap,
    );
  });

  test('AppUser with portfolio, telegram and badges keeps every field', () {
    final me = db
        .userById(SeedData.meId)
        .copyWith(
          telegram: 'yacine_b',
          portfolio: const [
            PortfolioItem(id: 'p1', title: 'Affiche', imageAsset: 'a.png'),
            PortfolioItem(id: 'p2', title: 'Logo'),
          ],
        );
    final map = me.toMap();
    final copy = AppUser.fromMap(me.id, map);

    expect(copy.telegram, 'yacine_b');
    expect(copy.portfolio.map((p) => p.id), ['p1', 'p2']);
    expect(copy.portfolio.first.imageAsset, 'a.png');
    expect(copy.portfolio.last.imageAsset, isNull);
    expect(copy.skills, me.skills);
    expect(copy.verifications, me.verifications);
    expect(
      copy.rejectionOf(BadgeType.id),
      VerificationRejection.unreadablePhoto,
    );
    expect(copy.toMap(), map);
  });

  test('Task round trip (seed tasks), nullable fields omitted', () {
    expectRoundTrip<Task>(
      db.tasks,
      (t) => t.id,
      (t) => t.toMap(),
      Task.fromMap,
    );

    final open = db.taskById(SeedData.taskPosterId).toMap();
    expect(open.containsKey('assignedProviderId'), isFalse);
    expect(open.containsKey('cancelReason'), isFalse);
    expect(open['deadline'], isA<int>());

    final direct = Task.fromMap(
      SeedData.taskDirectId,
      db.taskById(SeedData.taskDirectId).toMap(),
    );
    expect(direct.directRequestToId, SeedData.meId);
  });

  test('TaskApplication round trip (seed applications)', () {
    expectRoundTrip<TaskApplication>(
      db.applications,
      (a) => a.id,
      (a) => a.toMap(),
      TaskApplication.fromMap,
    );
  });

  test('Review round trip (seed reviews)', () {
    expectRoundTrip<Review>(
      db.reviews,
      (r) => r.id,
      (r) => r.toMap(),
      Review.fromMap,
    );
  });

  test('Message round trip (seed messages)', () {
    expectRoundTrip<Message>(
      db.messages,
      (m) => m.id,
      (m) => m.toMap(),
      Message.fromMap,
    );
  });

  test('AppNotification round trip (seed notifications)', () {
    expectRoundTrip<AppNotification>(
      db.notifications,
      (n) => n.id,
      (n) => n.toMap(),
      AppNotification.fromMap,
    );
  });

  test('Report round trip (no seed reports, built here)', () {
    final report = Report(
      id: 'r_1',
      reporterId: SeedData.meId,
      targetType: ReportTarget.task,
      targetId: SeedData.taskPhotosId,
      reason: ReportReason.scamOrFraud,
      note: 'Demande un paiement à l’avance',
      createdAt: fixedNow,
    );
    expectRoundTrip<Report>(
      [report],
      (r) => r.id,
      (r) => r.toMap(),
      Report.fromMap,
    );
  });

  test('AppSettings round trip and defaults', () {
    const settings = AppSettings(
      mode: AppMode.provider,
      languageCode: 'ar',
      remindersEnabled: false,
      modeHintSeen: true,
    );
    final copy = AppSettings.fromMap(settings.toMap());
    expect(copy.toMap(), settings.toMap());

    expect(const AppSettings().toMap().containsKey('languageCode'), isFalse);
    expect(AppSettings.fromMap(const {}).toMap(), const AppSettings().toMap());
  });

  test('dates are stored as milliseconds since epoch', () {
    final map = db.messages.first.toMap();
    expect(map['sentAt'], db.messages.first.sentAt.millisecondsSinceEpoch);
  });

  test('unknown enum names throw RepositoryException', () {
    final map = db.taskById(SeedData.taskPosterId).toMap()
      ..['status'] = 'archived';
    expect(
      () => Task.fromMap('t', map),
      throwsA(repoError(RepositoryErrorType.invalidInput)),
    );

    final user = db.userById(SeedData.meId).toMap()
      ..['skills'] = ['design', 'cooking'];
    expect(
      () => AppUser.fromMap('u', user),
      throwsA(isA<RepositoryException>()),
    );

    expect(
      () => AppSettings.fromMap(const {'mode': 'admin'}),
      throwsA(isA<RepositoryException>()),
    );
  });

  test('missing or mistyped fields throw RepositoryException', () {
    final map = db.messages.first.toMap()..remove('text');
    expect(
      () => Message.fromMap('m', map),
      throwsA(isA<RepositoryException>()),
    );
    expect(
      () =>
          Review.fromMap('r', {...db.reviews.first.toMap(), 'rating': 'five'}),
      throwsA(isA<RepositoryException>()),
    );
  });
}
