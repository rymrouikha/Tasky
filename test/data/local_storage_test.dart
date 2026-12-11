import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/database/cached.dart';
import 'package:tasky/data/repositories/local/sqlite_settings_repository.dart';

import 'test_support.dart';

/// AppDatabase, `cached` and SqliteSettingsRepository on a real SQLite engine
/// (sqflite_common_ffi), no device needed.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
  });

  tearDown(() => db.close());

  group('AppDatabase', () {
    test(
      'cache: missing key is null, put replaces, value is decoded JSON',
      () async {
        expect(await db.getCache('k'), isNull);

        await db.putCache('k', {'a': 1});
        await db.putCache('k', [
          {'b': 'deux'},
        ]);

        final entry = await db.getCache('k');
        expect(entry!.value, [
          {'b': 'deux'},
        ]);
        expect(entry.updatedAt.year, greaterThanOrEqualTo(2026));
      },
    );

    test('drafts: put, get, replace, delete', () async {
      const task = SeedData.taskPosterId;
      await db.putDraft(task, {'title': 'Affiche'});
      await db.putDraft(task, {'title': 'Affiche v2'});
      expect(await db.getDraft(task), {'title': 'Affiche v2'});

      await db.deleteDraft(task);
      expect(await db.getDraft(task), isNull);
    });

    test(
      'settings: null before the first write, then the saved value',
      () async {
        expect(await db.readSettings(), isNull);

        await db.writeSettings(
          const AppSettings(mode: AppMode.provider, languageCode: 'ar'),
        );
        final saved = await db.readSettings();
        expect(saved!.mode, AppMode.provider);
        expect(saved.languageCode, 'ar');
        expect(saved.remindersEnabled, isTrue);
      },
    );

    test('stores models as JSON of toMap()', () async {
      final repos = buildRepos();
      final task = await repos.tasks.getById(SeedData.taskPosterId);
      await db.putCache('task', task.toMap());

      final back = Task.fromMap(
        task.id,
        ((await db.getCache('task'))!.value! as Map).cast<String, Object?>(),
      );
      expect(back.toMap(), task.toMap());
    });
  });

  group('cached', () {
    Future<CachedResult<List<String>>> run(
      Future<List<String>> Function() fetch,
    ) => cached<List<String>>(
      db: db,
      key: 'names',
      fetch: fetch,
      encode: (names) => names,
      decode: (json) => (json! as List).cast<String>(),
    );

    test('a successful fetch is returned and saved', () async {
      final result = await run(() async => ['Amina', 'Lina']);
      expect(result.data, ['Amina', 'Lina']);
      expect(result.fromCache, isFalse);
      expect((await db.getCache('names'))!.value, ['Amina', 'Lina']);
    });

    test('a RepositoryException falls back to the saved copy', () async {
      await run(() async => ['Amina']);

      final result = await run(
        () async => throw RepositoryException.invalidState('offline'),
      );
      expect(result.data, ['Amina']);
      expect(result.fromCache, isTrue);
    });

    test('a RepositoryException with no saved copy is rethrown', () async {
      await expectLater(
        run(() async => throw RepositoryException.invalidState('offline')),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('other errors are not hidden by the cache', () async {
      await run(() async => ['Amina']);
      await expectLater(
        run(() async => throw StateError('bug')),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('SqliteSettingsRepository', () {
    test('load uses the fallback when nothing is saved', () async {
      final repo = await SqliteSettingsRepository.load(db);
      expect(repo.current.toMap(), const AppSettings().toMap());

      final fr = await SqliteSettingsRepository.load(
        db,
        fallback: const AppSettings(languageCode: 'fr'),
      );
      expect(fr.current.languageCode, 'fr');
    });

    test(
      'save updates current, emits on changes and writes to sqflite',
      () async {
        final repo = await SqliteSettingsRepository.load(db);
        final emitted = expectLater(
          repo.changes.map((s) => s.mode),
          emits(AppMode.provider),
        );

        await repo.save(const AppSettings(mode: AppMode.provider));

        await emitted;
        expect(repo.current.mode, AppMode.provider);
        expect((await db.readSettings())!.mode, AppMode.provider);
      },
    );

    test('settings survive closing and reopening the database file', () async {
      final dir = await Directory.systemTemp.createTemp('tasky_db_');
      addTearDown(() => dir.delete(recursive: true));
      final path = p.join(dir.path, 'tasky.db');

      final first = await AppDatabase.open(path: path);
      final repo = await SqliteSettingsRepository.load(first);
      await repo.save(
        const AppSettings(languageCode: 'ar', modeHintSeen: true),
      );
      await first.close();

      final second = await AppDatabase.open(path: path);
      addTearDown(second.close);
      final reloaded = await SqliteSettingsRepository.load(second);
      expect(reloaded.current.languageCode, 'ar');
      expect(reloaded.current.modeHintSeen, isTrue);
    });

    test('a corrupt saved row falls back to the defaults', () async {
      final dir = await Directory.systemTemp.createTemp('tasky_db_');
      addTearDown(() => dir.delete(recursive: true));
      final path = p.join(dir.path, 'tasky.db');
      await (await AppDatabase.open(path: path)).close();

      // A row written by a future version, with a mode this one does not know.
      final direct = await openDatabase(path);
      await direct.insert('settings', {
        'key': 'app',
        'json': '{"mode":"admin"}',
      });
      await direct.close();

      final reopened = await AppDatabase.open(path: path);
      addTearDown(reopened.close);
      final repo = await SqliteSettingsRepository.load(
        reopened,
        fallback: const AppSettings(languageCode: 'fr'),
      );
      expect(repo.current.languageCode, 'fr');
      expect(repo.current.mode, AppMode.client);
    });
  });
}
