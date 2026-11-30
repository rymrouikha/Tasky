import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

import 'test_support.dart';

void main() {
  group('ContactLinks (pure)', () {
    test('builds the call, WhatsApp and Telegram links', () {
      const links = ContactLinks(
        userId: 'u',
        name: 'Amina',
        phone: '661000001',
        telegram: 'amina_dz',
      );
      expect(links.callUri.toString(), 'tel:+213661000001');
      expect(links.whatsappUri.toString(), 'https://wa.me/213661000001');
      expect(links.telegramUri.toString(), 'https://t.me/amina_dz');
    });

    test('no Telegram username means no Telegram row', () {
      const links = ContactLinks(userId: 'u', name: 'A', phone: '661000001');
      expect(links.telegramUri, isNull);
    });
  });

  group('contactLinksFor: never before assignment', () {
    test('an open task refuses, even for its owner', () async {
      await expectLater(
        buildRepos().users.contactLinksFor(
          taskId: SeedData.taskPosterId,
          viewerId: SeedData.meId,
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('a pending direct request refuses', () async {
      await expectLater(
        buildRepos().users.contactLinksFor(
          taskId: SeedData.taskDirectId,
          viewerId: SeedData.meId,
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('someone outside the task is not allowed', () async {
      await expectLater(
        buildRepos().users.contactLinksFor(
          taskId: SeedData.taskSlidesId,
          viewerId: SeedData.linaId,
        ),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
    });

    test('a cancelled task refuses', () async {
      final repos = buildRepos();
      await repos.tasks.cancelTask(
        taskId: SeedData.taskSlidesId,
        actorId: SeedData.meId,
        reason: 'Plus besoin',
      );
      await expectLater(
        repos.users.contactLinksFor(
          taskId: SeedData.taskSlidesId,
          viewerId: SeedData.meId,
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });
  });

  group('contactLinksFor: after assignment', () {
    test('the client gets the provider and the provider gets the client',
        () async {
      final repos = buildRepos();

      final forClient = await repos.users.contactLinksFor(
        taskId: SeedData.taskSlidesId,
        viewerId: SeedData.meId,
      );
      expect(forClient.userId, SeedData.yacineMId);
      expect(forClient.name, 'Yacine Merabet');
      expect(forClient.callUri.toString(), 'tel:+213661000002');

      final forProvider = await repos.users.contactLinksFor(
        taskId: SeedData.taskSlidesId,
        viewerId: SeedData.yacineMId,
      );
      expect(forProvider.userId, SeedData.meId);
      expect(forProvider.phone, '555123456');
    });

    test('accepting an applicant unlocks the links', () async {
      final repos = buildRepos();
      await repos.applications.accept(
        applicationId: SeedData.appPosterAminaId,
        clientId: SeedData.meId,
      );
      final links = await repos.users.contactLinksFor(
        taskId: SeedData.taskPosterId,
        viewerId: SeedData.meId,
      );
      expect(links.userId, SeedData.aminaId);
    });

    test('an optional Telegram username is included', () async {
      final repos = buildRepos();
      final amina = await repos.users.getById(SeedData.aminaId);
      await repos.users.updateProfile(amina.copyWith(telegram: '@amina_dz'));
      await repos.applications.accept(
        applicationId: SeedData.appPosterAminaId,
        clientId: SeedData.meId,
      );
      final links = await repos.users.contactLinksFor(
        taskId: SeedData.taskPosterId,
        viewerId: SeedData.meId,
      );
      expect(links.telegram, 'amina_dz');
      expect(links.telegramUri.toString(), 'https://t.me/amina_dz');
    });
  });

  group('messages list', () {
    test('only conversations that exist or can still start', () async {
      final threads = await buildRepos().messages.threads(SeedData.meId);
      final ids = threads.map((t) => t.task.id).toSet();
      expect(ids, {
        SeedData.taskSlidesId,
        SeedData.taskNoticeId,
        SeedData.taskFlyerId,
        SeedData.taskResumeId,
      });
    });
  });
}
