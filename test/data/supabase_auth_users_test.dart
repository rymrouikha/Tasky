import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/supabase/supabase_auth_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/data/repositories/supabase/supabase_user_repository.dart';

import 'supabase_fake.dart';
import 'test_support.dart';

const _me = '0b6f6f9e-1111-4c3b-9a4e-000000000001';
const _other = '0b6f6f9e-2222-4c3b-9a4e-000000000002';

Map<String, dynamic> _row(AppUser user) => toRow(user.id, user.toMap());

const _meUser = AppUser(
  id: _me,
  phone: '555000111',
  name: 'Feriel',
  city: 'Alger',
  telegram: 'feriel_m',
  avatarAsset: 'assets/a.png',
  skills: {TaskCategory.design},
  verifications: {BadgeType.student: VerificationStatus.verified},
);

const _otherUser = AppUser(
  id: _other,
  phone: '',
  name: 'Rym',
  city: 'Oran',
  skills: {TaskCategory.writing},
);

Map<String, dynamic> _statsRow(String id, {double average = 0, int n = 0}) => {
  'user_id': id,
  'provider_average': average,
  'provider_count': n,
  'client_average': 0,
  'client_count': 0,
  'tasks_completed_as_provider': 0,
  'tasks_completed_as_client': 0,
};

/// SupabaseAuthRepository and SupabaseUserRepository against [FakeSupabase]:
/// the real queries, without a network.
void main() {
  late FakeSupabase fake;

  setUp(() => fake = FakeSupabase());

  group('SupabaseAuthRepository', () {
    test('requestCode sends the number in E.164', () async {
      final auth = SupabaseAuthRepository(fake.client);
      await auth.requestCode('0555 00 01 11');
      final body = jsonDecode(fake.to('otp').single.body) as Map;
      expect(body['phone'], '+213555000111');
    });

    test('requestCode refuses a malformed number without a request', () async {
      final auth = SupabaseAuthRepository(fake.client);
      await expectLater(
        auth.requestCode('123'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      expect(fake.requests, isEmpty);
    });

    test('verifyCode refuses a code that is not 6 digits', () async {
      final auth = SupabaseAuthRepository(fake.client);
      await expectLater(
        auth.verifyCode(phone: '555000111', code: '12a'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      expect(fake.requests, isEmpty);
    });

    test('a wrong or expired code is invalidInput', () async {
      fake.authUser = (id: _me, phone: '213555000111');
      fake.verifyErrorCode = 'otp_expired';
      final auth = SupabaseAuthRepository(fake.client);
      await expectLater(
        auth.verifyCode(phone: '555000111', code: '000000'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      expect(auth.currentUser, isNull);
    });

    test('verifyCode signs in a known number', () async {
      fake.authUser = (id: _me, phone: '213555000111');
      fake.tables['users'] = [_row(_meUser)];
      final auth = SupabaseAuthRepository(fake.client);
      final changes = <AppUser?>[];
      auth.changes.listen(changes.add);

      final user = await auth.verifyCode(phone: '555000111', code: '123456');

      expect(user?.id, _me);
      expect(user?.telegram, 'feriel_m');
      expect(auth.currentUser?.id, _me);
      final verify = jsonDecode(fake.to('verify').single.body) as Map;
      expect(verify['phone'], '+213555000111');
      expect(verify['type'], 'sms');
      await pumpEventQueue();
      expect(changes.single?.id, _me);
    });

    test('verifyCode returns null for a new number', () async {
      fake.authUser = (id: _me, phone: '213555000111');
      final auth = SupabaseAuthRepository(fake.client);
      expect(await auth.verifyCode(phone: '555000111', code: '123456'), isNull);
      expect(auth.currentUser, isNull);
    });

    test('completeRegistration inserts the row with id = auth.uid()', () async {
      fake.authUser = (id: _me, phone: '213555000111');
      final auth = SupabaseAuthRepository(fake.client);
      await auth.verifyCode(phone: '555000111', code: '123456');

      final user = await auth.completeRegistration(
        phone: '0555000111',
        name: '  Feriel ',
        city: 'Alger ',
      );

      expect(user.id, _me);
      expect(user.name, 'Feriel');
      expect(user.city, 'Alger');
      expect(auth.currentUser?.id, _me);
      final inserted = jsonDecode(fake.to('users').last.body) as Map;
      expect(inserted['id'], _me);
      expect(inserted['phone'], '555000111');
      expect(inserted['verifications'], isEmpty);
      expect(inserted['is_deleted'], isFalse);
    });

    test('completeRegistration validates like the in-memory version', () async {
      fake.authUser = (id: _me, phone: '213555000111');
      final auth = SupabaseAuthRepository(fake.client);
      await auth.verifyCode(phone: '555000111', code: '123456');

      await expectLater(
        auth.completeRegistration(phone: '555000111', name: ' ', city: 'A'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        auth.completeRegistration(phone: '555000111', name: 'F', city: ''),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      // Not the number that received the code.
      await expectLater(
        auth.completeRegistration(phone: '661000001', name: 'F', city: 'A'),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
      // Already registered (unique phone or id).
      fake.errors['POST users'] = '23505';
      await expectLater(
        auth.completeRegistration(phone: '555000111', name: 'F', city: 'A'),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('completeRegistration needs a verified code first', () async {
      final auth = SupabaseAuthRepository(fake.client);
      await expectLater(
        auth.completeRegistration(phone: '555000111', name: 'F', city: 'A'),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
    });

    test('load restores the signed-in user', () async {
      fake.tables['users'] = [_row(_meUser)];
      await fake.signIn(_me);
      final auth = await SupabaseAuthRepository.load(fake.client);
      expect(auth.currentUser?.id, _me);
    });

    test(
      'load without a session, or for a deleted account, is signed out',
      () async {
        expect(
          (await SupabaseAuthRepository.load(fake.client)).currentUser,
          isNull,
        );
        fake.tables['users'] = [
          _row(
            const AppUser(
              id: _me,
              phone: '',
              name: '',
              city: '',
              isDeleted: true,
            ),
          ),
        ];
        await fake.signIn(_me);
        expect(
          (await SupabaseAuthRepository.load(fake.client)).currentUser,
          isNull,
        );
      },
    );

    test('signOut runs beforeSignOut first, then signs out', () async {
      fake.tables['users'] = [_row(_meUser)];
      await fake.signIn(_me);
      final calls = <String>[];
      final auth = await SupabaseAuthRepository.load(
        fake.client,
        beforeSignOut: () async => calls.add(
          'before (session: ${fake.client.auth.currentSession != null})',
        ),
      );

      await auth.signOut();

      expect(calls, ['before (session: true)']);
      expect(fake.to('logout'), hasLength(1));
      expect(auth.currentUser, isNull);
      expect(fake.client.auth.currentSession, isNull);
    });

    test('deleteAccount calls delete_my_account then signs out', () async {
      fake.tables['users'] = [_row(_meUser)];
      fake.rpcs['delete_my_account'] = (_) => null;
      await fake.signIn(_me);
      final auth = await SupabaseAuthRepository.load(fake.client);

      await auth.deleteAccount(_me);

      expect(fake.to('delete_my_account'), hasLength(1));
      expect(fake.to('logout'), hasLength(1));
      expect(auth.currentUser, isNull);
    });

    test('deleteAccount errors', () async {
      fake.tables['users'] = [_row(_meUser)];
      await fake.signIn(_me);
      final auth = await SupabaseAuthRepository.load(fake.client);
      await expectLater(
        auth.deleteAccount(_other),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
      fake.errors['POST rpc/delete_my_account'] = 'P0001';
      await expectLater(
        auth.deleteAccount(_me),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
      expect(auth.currentUser?.id, _me);
    });
  });

  group('SupabaseUserRepository', () {
    late SupabaseUserRepository users;
    final saved = <AppUser>[];

    setUp(() async {
      saved.clear();
      fake.tables['users'] = [_row(_meUser)];
      fake.tables['public_profiles'] = [
        _row(_meUser)
          ..['phone'] = ''
          ..remove('telegram'),
        _row(_otherUser)..remove('telegram'),
      ];
      await fake.signIn(_me);
      users = SupabaseUserRepository(fake.client, onOwnProfileSaved: saved.add);
    });

    test(
      'getById: own full row from users, others from public_profiles',
      () async {
        expect((await users.getById(_me)).phone, '555000111');
        expect(fake.to('users'), hasLength(1));

        final other = await users.getById(_other);
        expect(other.name, 'Rym');
        expect(other.phone, isEmpty);
        expect(other.telegram, isNull);
        expect(fake.to('public_profiles'), hasLength(1));

        await expectLater(
          users.getById('ghost'),
          throwsA(repoError(RepositoryErrorType.notFound)),
        );
      },
    );

    test('getByIds: one query, notFound when an id is missing', () async {
      final found = await users.getByIds([_me, _other, _other]);
      expect(found.keys, unorderedEquals([_me, _other]));
      expect(fake.to('public_profiles'), hasLength(1));
      expect(fake.to('public_profiles').single.url.query, contains('in.'));

      await expectLater(
        users.getByIds([_other, 'ghost']),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
      expect(await users.getByIds(const []), isEmpty);
    });

    test('statsFor / statsForMany use user_stats()', () async {
      fake.rpcs['user_stats'] = (params) => [
        for (final id in (params['ids'] as List).cast<String>())
          if (id != 'ghost') _statsRow(id, average: 4, n: 1),
      ];
      expect((await users.statsFor(_other)).providerRating.average, 4);
      final many = await users.statsForMany([_me, _other]);
      expect(many.keys, unorderedEquals([_me, _other]));
      await expectLater(
        users.statsFor('ghost'),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });

    test(
      'searchProviders: server filters, blocks, best rated first, paging',
      () async {
        const third = AppUser(
          id: 'u3',
          phone: '',
          name: 'Amina',
          city: 'Oran',
          skills: {TaskCategory.writing, TaskCategory.design},
        );
        const blocked = AppUser(
          id: 'u4',
          phone: '',
          name: 'Blocked',
          city: 'Oran',
          skills: {TaskCategory.writing},
        );
        fake.tables['public_profiles']!
          ..add(_row(third))
          ..add(_row(blocked));
        fake.tables['blocks'] = [
          {'blocker_id': 'u4', 'blocked_id': _me},
        ];
        fake.rpcs['user_stats'] = (params) => [
          for (final id in (params['ids'] as List).cast<String>())
            _statsRow(id, average: id == 'u3' ? 5 : 3, n: 1),
        ];

        final all = await users.searchProviders(viewerId: _me);
        expect(all.map((u) => u.id), ['u3', _other]);

        final page = await users.searchProviders(
          viewerId: _me,
          offset: 1,
          limit: 1,
        );
        expect(page.map((u) => u.id), [_other]);

        final filtered = await users.searchProviders(
          viewerId: _me,
          filter: const ProviderFilter(
            category: TaskCategory.design,
            city: 'Oran',
            badge: BadgeType.id,
          ),
        );
        expect(filtered, isEmpty);
        final query = Uri.decodeComponent(
          fake.to('public_profiles').last.url.query,
        );
        expect(query, contains('skills=cs.["design"]'));
        expect(query, contains('city=eq.Oran'));
        expect(query, contains('verifications=cs.{"id":"verified"}'));
      },
    );

    test(
      'updateProfile writes editable columns only, with explicit nulls',
      () async {
        final edited = _meUser.copyWith(
          name: ' Feriel M ',
          clearAvatar: true,
          telegram: '@feriel_dz',
          verifications: const {BadgeType.id: VerificationStatus.verified},
        );

        final result = await users.updateProfile(edited);

        final patch = fake.requests.lastWhere((r) => r.method == 'PATCH');
        final body = jsonDecode(patch.body) as Map<String, dynamic>;
        expect(body.keys, unorderedEquals(profileColumnsForTest));
        expect(body['name'], 'Feriel M');
        expect(body['avatar_asset'], isNull);
        expect(body['telegram'], 'feriel_dz');
        expect(patch.url.query, contains('id=eq.$_me'));
        expect(result.avatarAsset, isNull);
        // Badges come from the stored row, not from the form.
        expect(result.verifications, _meUser.verifications);
        expect(saved.single.name, 'Feriel M');
      },
    );

    test('updateProfile validates like the in-memory version', () async {
      Future<void> refused(AppUser user, RepositoryErrorType type) =>
          expectLater(users.updateProfile(user), throwsA(repoError(type)));

      await refused(
        _meUser.copyWith(name: ' '),
        RepositoryErrorType.invalidInput,
      );
      await refused(
        _meUser.copyWith(bio: 'x' * 201),
        RepositoryErrorType.invalidInput,
      );
      await refused(
        _meUser.copyWith(customTags: List.filled(6, 'tag')),
        RepositoryErrorType.invalidInput,
      );
      await refused(
        _meUser.copyWith(telegram: 'no spaces'),
        RepositoryErrorType.invalidInput,
      );
      await refused(_otherUser, RepositoryErrorType.notAllowed);
      // Deleted account: the users trigger answers 42501.
      fake.errors['PATCH users'] = '42501';
      await refused(_meUser, RepositoryErrorType.notAllowed);
      expect(saved, isEmpty);
    });

    test('submitVerification calls submit_verification()', () async {
      fake.rpcs['submit_verification'] = (params) => _row(
        _meUser.copyWith(
          verifications: {
            ..._meUser.verifications,
            BadgeType.id: VerificationStatus.inReview,
          },
        ),
      );

      final user = await users.submitVerification(
        userId: _me,
        type: BadgeType.id,
      );

      expect(user.verificationOf(BadgeType.id), VerificationStatus.inReview);
      final params = jsonDecode(fake.to('submit_verification').single.body);
      expect(params, {
        'p_type': 'id',
        'p_method': null,
        'p_university_email': null,
      });
      expect(saved.single.id, _me);
    });

    test('submitVerification errors keep the in-memory types', () async {
      Future<void> refused(String code, RepositoryErrorType type) {
        fake.errors['POST rpc/submit_verification'] = code;
        return expectLater(
          users.submitVerification(userId: _me, type: BadgeType.student),
          throwsA(repoError(type)),
        );
      }

      await refused('P0001', RepositoryErrorType.invalidState);
      await refused('22023', RepositoryErrorType.invalidInput);
      await expectLater(
        users.submitVerification(userId: _other, type: BadgeType.id),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
    });

    group('contactLinksFor', () {
      Map<String, dynamic> task(String status, {String? provider}) => {
        'id': 't1',
        'owner_id': _me,
        'assigned_provider_id': provider,
        'direct_request_to_id': null,
        'status': status,
      };

      test('gives the other person once assigned', () async {
        fake.tables['tasks'] = [task('assigned', provider: _other)];
        fake.rpcs['contact_links'] = (_) => [
          {'user_id': _other, 'phone': '661000001', 'telegram': 'rym_r'},
        ];
        final links = await users.contactLinksFor(taskId: 't1', viewerId: _me);
        expect(links.userId, _other);
        expect(links.name, 'Rym');
        expect(links.phone, '661000001');
        expect(links.telegram, 'rym_r');
      });

      test('invalidState before assignment', () async {
        fake.tables['tasks'] = [task('open')];
        await expectLater(
          users.contactLinksFor(taskId: 't1', viewerId: _me),
          throwsA(repoError(RepositoryErrorType.invalidState)),
        );
        expect(fake.to('contact_links'), isEmpty);
      });

      test('notAllowed for someone outside the task', () async {
        fake.tables['tasks'] = [
          task('assigned', provider: 'u9')..['owner_id'] = 'u8',
        ];
        await expectLater(
          users.contactLinksFor(taskId: 't1', viewerId: _me),
          throwsA(repoError(RepositoryErrorType.notAllowed)),
        );
        await expectLater(
          users.contactLinksFor(taskId: 't1', viewerId: _other),
          throwsA(repoError(RepositoryErrorType.notAllowed)),
        );
      });
    });
  });
}

/// The columns a profile edit may send (see supabase_user_helpers.dart).
const profileColumnsForTest = [
  'name',
  'city',
  'bio',
  'avatar_asset',
  'telegram',
  'skills',
  'custom_tags',
  'portfolio',
];
