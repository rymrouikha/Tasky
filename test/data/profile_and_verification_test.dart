import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_user_repository.dart';

import 'test_support.dart';

void main() {
  group('updateProfile', () {
    test('trims the text and stores a clean Telegram username', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);

      final saved = await repos.users.updateProfile(
        me.copyWith(name: '  Yacine B.  ', bio: '  Design.  ', telegram: '@yacine_dz'),
      );
      expect(saved.name, 'Yacine B.');
      expect(saved.bio, 'Design.');
      expect(saved.telegram, 'yacine_dz');
    });

    test('a null Telegram or avatar really clears the stored value', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);
      final withTelegram = await repos.users.updateProfile(
        me.copyWith(telegram: 'yacine_dz', avatarAsset: 'assets/me.webp'),
      );
      expect(withTelegram.telegram, 'yacine_dz');
      expect(withTelegram.avatarAsset, 'assets/me.webp');

      final cleared = await repos.users.updateProfile(
        withTelegram.copyWith(clearTelegram: true, clearAvatar: true),
      );
      expect(cleared.telegram, isNull);
      expect(cleared.avatarAsset, isNull);
      expect((await repos.users.getById(SeedData.meId)).telegram, isNull);
    });

    test('rejects a malformed Telegram username', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);
      await expectLater(
        repos.users.updateProfile(me.copyWith(telegram: 'ab')),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });

    test('enforces the limits of the screen plan', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);
      await expectLater(
        repos.users.updateProfile(me.copyWith(bio: 'x' * 201)),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        repos.users.updateProfile(
          me.copyWith(customTags: ['a', 'b', 'c', 'd', 'e', 'f']),
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });

    test('a profile form cannot grant itself a badge', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);
      final saved = await repos.users.updateProfile(
        me.copyWith(
          verifications: {
            BadgeType.student: VerificationStatus.notVerified,
            BadgeType.id: VerificationStatus.verified,
          },
        ),
      );
      expect(saved.verificationOf(BadgeType.student), VerificationStatus.verified);
      expect(saved.verificationOf(BadgeType.id), VerificationStatus.rejected);
    });
  });

  group('submitVerification', () {
    test('a rejected badge shows its reason, then "Try again" works', () async {
      final repos = buildRepos();
      final me = await repos.users.getById(SeedData.meId);
      expect(me.verificationOf(BadgeType.id), VerificationStatus.rejected);
      expect(me.rejectionOf(BadgeType.id), VerificationRejection.unreadablePhoto);

      final retried = await repos.users.submitVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        method: VerificationMethod.idPhoto,
      );
      expect(retried.verificationOf(BadgeType.id), VerificationStatus.inReview);
      expect(retried.rejectionOf(BadgeType.id), isNull);
    });

    test('the method defaults to the natural one for each badge', () async {
      final repos = buildRepos(signedIn: false);
      final user = await repos.auth.completeRegistration(
        phone: '0666000003',
        name: 'Test Default',
        city: 'Alger',
      );
      final student = await repos.users.submitVerification(
        userId: user.id,
        type: BadgeType.student,
      );
      expect(
        student.verificationOf(BadgeType.student),
        VerificationStatus.inReview,
      );
      final withId = await repos.users.submitVerification(
        userId: user.id,
        type: BadgeType.id,
      );
      expect(withId.verificationOf(BadgeType.id), VerificationStatus.inReview);
    });

    test('a second submit while in review is refused', () async {
      final repos = buildRepos();
      await repos.users.submitVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        method: VerificationMethod.idPhoto,
      );
      await expectLater(
        repos.users.submitVerification(
          userId: SeedData.meId,
          type: BadgeType.id,
          method: VerificationMethod.idPhoto,
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('an already verified badge is refused', () async {
      await expectLater(
        buildRepos().users.submitVerification(
          userId: SeedData.meId,
          type: BadgeType.student,
          method: VerificationMethod.studentCard,
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('the method must fit the badge', () async {
      final repos = buildRepos(signedIn: false);
      final user = await repos.auth.completeRegistration(
        phone: '0666000001',
        name: 'Test Badge',
        city: 'Alger',
      );
      await expectLater(
        repos.users.submitVerification(
          userId: user.id,
          type: BadgeType.student,
          method: VerificationMethod.idPhoto,
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        repos.users.submitVerification(
          userId: user.id,
          type: BadgeType.id,
          method: VerificationMethod.studentCard,
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });

    test('the university e-mail method needs a valid address', () async {
      final repos = buildRepos(signedIn: false);
      final user = await repos.auth.completeRegistration(
        phone: '0666000002',
        name: 'Test Email',
        city: 'Alger',
      );
      await expectLater(
        repos.users.submitVerification(
          userId: user.id,
          type: BadgeType.student,
          method: VerificationMethod.universityEmail,
          universityEmail: 'not-an-email',
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      final saved = await repos.users.submitVerification(
        userId: user.id,
        type: BadgeType.student,
        method: VerificationMethod.universityEmail,
        universityEmail: 'test@univ-alger.dz',
      );
      expect(saved.verificationOf(BadgeType.student), VerificationStatus.inReview);
    });

    test('manual review outcome: rejected with a reason, then verified', () async {
      final db = InMemoryDatabase(
        latency: Duration.zero,
        clock: () => fixedNow,
      );
      SeedData.populate(db);
      final users = InMemoryUserRepository(db);

      await users.submitVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        method: VerificationMethod.idPhoto,
      );
      db.resolveVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        approved: false,
        rejection: VerificationRejection.nameMismatch,
      );
      var me = await users.getById(SeedData.meId);
      expect(me.verificationOf(BadgeType.id), VerificationStatus.rejected);
      expect(me.rejectionOf(BadgeType.id), VerificationRejection.nameMismatch);

      await users.submitVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        method: VerificationMethod.idPhoto,
      );
      db.resolveVerification(
        userId: SeedData.meId,
        type: BadgeType.id,
        approved: true,
      );
      me = await users.getById(SeedData.meId);
      expect(me.badges, {BadgeType.student, BadgeType.id});
      expect(me.rejectionOf(BadgeType.id), isNull);
    });
  });
}
