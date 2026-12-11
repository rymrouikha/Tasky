import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_user_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_user_helpers.dart';

import 'test_support.dart';

/// The pure parts of the Supabase auth / users code: phone conversion,
/// provider search, stats rows, the profile update row and error codes.
void main() {
  group('phone numbers for Supabase Auth', () {
    test('toE164 adds +213 to the national number', () {
      expect(toE164('0555 12 34 56'), '+213555123456');
      expect(toE164('555123456'), '+213555123456');
    });

    test('toE164 refuses a malformed number', () {
      expect(
        () => toE164('12345'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });

    test('nationalFromE164 reads what Supabase Auth stores', () {
      expect(nationalFromE164('213555123456'), '555123456');
      expect(nationalFromE164('+213555123456'), '555123456');
      expect(nationalFromE164('33612345678'), isNull);
      expect(nationalFromE164(null), isNull);
    });
  });

  group('rankProviders', () {
    late InMemoryDatabase db;
    late InMemoryUserRepository inMemory;

    setUp(() {
      db = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
      SeedData.populate(db);
      inMemory = InMemoryUserRepository(db);
    });

    // What the Supabase repository gets from public_profiles, blocks and
    // user_stats, rebuilt from the seed data.
    List<AppUser> ranked(String viewerId, ProviderFilter filter) =>
        rankProviders(
          candidates: db.users,
          viewerId: viewerId,
          blockedIds: {
            for (final u in db.users)
              if (db.isBlockedBetween(viewerId, u.id)) u.id,
          },
          providerAverages: {
            for (final u in db.users)
              u.id: db.statsOf(u.id).providerRating.average,
          },
          filter: filter,
        );

    const filters = <ProviderFilter>[
      ProviderFilter.empty,
      ProviderFilter(query: 'des'),
      ProviderFilter(query: 'FIGMA'),
      ProviderFilter(category: TaskCategory.design),
      ProviderFilter(category: TaskCategory.tutoring),
      ProviderFilter(city: 'Oran'),
      ProviderFilter(badge: BadgeType.id),
      ProviderFilter(minRating: 4),
      ProviderFilter(
        category: TaskCategory.techCode,
        city: 'Alger',
        badge: BadgeType.student,
      ),
    ];

    for (final (i, filter) in filters.indexed) {
      test(
        'same result and order as the in-memory search (filter $i)',
        () async {
          final expected = await inMemory.searchProviders(
            viewerId: SeedData.meId,
            filter: filter,
            limit: 100,
          );
          expect(
            ranked(SeedData.meId, filter).map((u) => u.id),
            expected.map((u) => u.id),
          );
        },
      );
    }

    test('leaves out blocked people in both directions', () async {
      final someone = ranked(SeedData.meId, ProviderFilter.empty).first;
      db.blocks[someone.id] = {SeedData.meId};
      final expected = await inMemory.searchProviders(
        viewerId: SeedData.meId,
        limit: 100,
      );
      final result = ranked(SeedData.meId, ProviderFilter.empty);
      expect(result.map((u) => u.id), expected.map((u) => u.id));
      expect(result, isNot(contains(someone)));
    });

    test('never lists the viewer or people without skills', () {
      const viewer = AppUser(
        id: 'v',
        phone: '',
        name: 'V',
        city: 'Alger',
        skills: {TaskCategory.design},
      );
      const noSkills = AppUser(id: 'n', phone: '', name: 'N', city: 'Alger');
      final result = rankProviders(
        candidates: const [viewer, noSkills],
        viewerId: 'v',
        blockedIds: const {},
        providerAverages: const {},
      );
      expect(result, isEmpty);
    });

    test('ties are sorted by name, unrated people count as 0', () {
      AppUser user(String id, String name) => AppUser(
        id: id,
        phone: '',
        name: name,
        city: 'Alger',
        skills: const {TaskCategory.design},
      );
      final result = rankProviders(
        candidates: [user('1', 'Zina'), user('2', 'Adam'), user('3', 'Mina')],
        viewerId: 'me',
        blockedIds: const {},
        providerAverages: const {'3': 4.5},
      );
      expect(result.map((u) => u.name), ['Mina', 'Adam', 'Zina']);
    });
  });

  group('rows', () {
    test('profileUpdateRow sends only editable columns, nulls included', () {
      const user = AppUser(
        id: 'u1',
        phone: '555123456',
        name: 'Amina',
        city: 'Alger',
        skills: {TaskCategory.design},
        customTags: ['Canva'],
        verifications: {BadgeType.id: VerificationStatus.verified},
        rejections: {BadgeType.student: VerificationRejection.other},
        isDeleted: true,
      );
      final row = profileUpdateRow(user);
      expect(row.keys, unorderedEquals(profileColumns));
      expect(row.containsKey('avatar_asset'), isTrue);
      expect(row['avatar_asset'], isNull);
      expect(row.containsKey('telegram'), isTrue);
      expect(row['telegram'], isNull);
      expect(row['skills'], ['design']);
      expect(row['custom_tags'], ['Canva']);
      for (final forbidden in [
        'id',
        'phone',
        'verifications',
        'rejections',
        'is_deleted',
      ]) {
        expect(row.containsKey(forbidden), isFalse, reason: forbidden);
      }
    });

    test('userStatsFromRow reads user_stats()', () {
      final stats = userStatsFromRow({
        'user_id': 'u1',
        'provider_average': 4.5,
        'provider_count': 2,
        'client_average': 0,
        'client_count': 0,
        'tasks_completed_as_provider': 3,
        'tasks_completed_as_client': 1,
      });
      expect(stats.providerRating.average, 4.5);
      expect(stats.providerRating.count, 2);
      expect(stats.clientRating.count, 0);
      expect(stats.tasksCompletedAsProvider, 3);
      expect(stats.tasksCompletedAsClient, 1);
    });

    test('userStatsFromRow refuses a bad row', () {
      expect(
        () => userStatsFromRow({'provider_count': 'two'}),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });

    test('a missing user_stats() row is an unknown user', () {
      expect(
        () => userStatsByIdFromRows(
          {'u1', 'ghost'},
          [
            {
              'user_id': 'u1',
              'provider_average': 0,
              'provider_count': 0,
              'client_average': 0,
              'client_count': 0,
              'tasks_completed_as_provider': 0,
              'tasks_completed_as_client': 0,
            },
          ],
        ),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });

    test('blockedIdsFromRows keeps the other person of each block', () {
      expect(
        blockedIdsFromRows('me', [
          {'blocker_id': 'me', 'blocked_id': 'a'},
          {'blocker_id': 'b', 'blocked_id': 'me'},
        ]),
        {'a', 'b'},
      );
    });

    test('cleanTelegram follows the in-memory rule', () {
      expect(cleanTelegram(' @tasky_dz '), 'tasky_dz');
      expect(cleanTelegram(''), isNull);
      expect(cleanTelegram(null), isNull);
      expect(
        () => cleanTelegram('bad name'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });
  });

  group('errors of the SQL functions', () {
    Future<void> expectType(String code, RepositoryErrorType type) =>
        expectLater(
          guardSupabase<void>(
            () async => throw PostgrestException(message: 'x', code: code),
          ),
          throwsA(repoError(type)),
        );

    test('map to the in-memory exception types', () async {
      await expectType('P0002', RepositoryErrorType.notFound);
      await expectType('22023', RepositoryErrorType.invalidInput);
      await expectType('P0001', RepositoryErrorType.invalidState);
      await expectType('42501', RepositoryErrorType.notAllowed);
      await expectType('23505', RepositoryErrorType.invalidState);
    });
  });
}
