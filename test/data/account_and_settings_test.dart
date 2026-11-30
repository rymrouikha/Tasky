import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

import 'test_support.dart';

void main() {
  group('deleteAccount', () {
    test('signs out and anonymises the profile', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);

      expect(repos.auth.currentUser, isNull);
      final me = await repos.users.getById(SeedData.meId);
      expect(me.isDeleted, isTrue);
      expect(me.name, isEmpty);
      expect(me.phone, isEmpty);
      expect(me.canBeHired, isFalse);
      expect(me.badges, isEmpty);
    });

    test('closes open tasks and withdraws pending applications', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);

      final poster = await repos.tasks.getById(SeedData.taskPosterId);
      expect(poster.status, TaskStatus.cancelled);
      // The direct request addressed to me is closed too.
      final direct = await repos.tasks.getById(SeedData.taskDirectId);
      expect(direct.status, TaskStatus.cancelled);

      final applications = await repos.applications.byApplicant(SeedData.meId);
      expect(
        applications.where((a) => a.status == ApplicationStatus.pending),
        isEmpty,
      );
    });

    test('keeps assigned work readable for the other person', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);

      final slides = await repos.tasks.getById(SeedData.taskSlidesId);
      expect(slides.status, TaskStatus.assigned);

      final threads = await repos.messages.threads(SeedData.yacineMId);
      final thread = threads.firstWhere((t) => t.task.id == SeedData.taskSlidesId);
      expect(thread.otherUser.isDeleted, isTrue);
    });

    test('erases notifications and disappears from the directory', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);

      expect(await repos.notifications.forUser(SeedData.meId), isEmpty);
      final providers = await repos.users.searchProviders(
        viewerId: SeedData.linaId,
      );
      expect(providers.any((u) => u.id == SeedData.meId), isFalse);
    });

    test('the phone number can register again', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);
      // verifyCode returns null for an unknown number: a new user.
      final existing = await repos.auth.verifyCode(
        phone: '555123456',
        code: '123456',
      );
      expect(existing, isNull);
    });

    test('deleting twice is refused', () async {
      final repos = buildRepos();
      await repos.auth.deleteAccount(SeedData.meId);
      await expectLater(
        repos.auth.deleteAccount(SeedData.meId),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });
  });

  group('settings', () {
    test('a signed-in dev session skips the language screen', () {
      expect(buildRepos().settings.current.languageCode, 'fr');
      expect(buildRepos().settings.current.hasChosenLanguage, isTrue);
    });

    test('a fresh install has no language yet (shows A1)', () {
      final settings = buildRepos(signedIn: false).settings.current;
      expect(settings.hasChosenLanguage, isFalse);
      expect(settings.mode, AppMode.client);
      expect(settings.remindersEnabled, isTrue);
      expect(settings.modeHintSeen, isFalse);
    });

    test('save updates the value and notifies listeners', () async {
      final repos = buildRepos();
      final received = <AppSettings>[];
      final subscription = repos.settings.changes.listen(received.add);

      await repos.settings.save(
        repos.settings.current.copyWith(
          mode: AppMode.provider,
          languageCode: 'ar',
        ),
      );
      await Future<void>.delayed(Duration.zero); // Let the stream deliver.
      await subscription.cancel();

      expect(repos.settings.current.mode, AppMode.provider);
      expect(received, hasLength(1));
      expect(received.single.mode, AppMode.provider);
      expect(received.single.languageCode, 'ar');
    });
  });
}
