import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

/// Tests of the business rules of the fake backend.
///
/// Every test starts from a FRESH database (setUp), so tests never depend on
/// each other. The clock is frozen and the latency is zero, which makes the
/// tests instant and repeatable.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(
      signedIn: true,
      latency: Duration.zero,
      clock: () => DateTime(2026, 11, 27, 10),
    );
  });

  group('browse', () {
    test('hides my own tasks and direct requests', () async {
      final tasks = await repos.tasks.browse(viewerId: SeedData.meId);

      expect(tasks, isNotEmpty);
      expect(tasks.every((t) => t.ownerId != SeedData.meId), isTrue);
      expect(tasks.any((t) => t.isDirectRequest), isFalse);
      expect(tasks.any((t) => t.id == SeedData.taskPhotosId), isTrue);
    });

    test('city filter applies to in-person tasks only', () async {
      final tasks = await repos.tasks.browse(
        viewerId: SeedData.meId,
        filter: const TaskFilter(city: 'Oran'),
      );

      // Remote tasks still pass; in-person tasks must be in Oran.
      for (final task in tasks.where((t) => t.mode == WorkMode.inPerson)) {
        expect(task.city, 'Oran');
      }
    });

    test('a blocked user disappears from the list', () async {
      await repos.safety.blockUser(
        actorId: SeedData.meId,
        targetId: SeedData.linaId,
      );

      final tasks = await repos.tasks.browse(viewerId: SeedData.meId);

      expect(tasks.any((t) => t.ownerId == SeedData.linaId), isFalse);
    });
  });

  group('applications', () {
    test('a too-short message is rejected', () {
      expect(
        repos.applications.apply(
          taskId: SeedData.taskPhotosId,
          applicantId: SeedData.meId,
          message: 'court',
        ),
        throwsA(isA<RepositoryException>()),
      );
    });

    test('applying twice to the same task is rejected', () async {
      await repos.applications.apply(
        taskId: SeedData.taskPhotosId,
        applicantId: SeedData.meId,
        message: 'Je peux retoucher ces photos cette semaine.',
      );

      expect(
        repos.applications.apply(
          taskId: SeedData.taskPhotosId,
          applicantId: SeedData.meId,
          message: 'Je peux retoucher ces photos cette semaine.',
        ),
        throwsA(isA<RepositoryException>()),
      );
    });

    test('applying notifies the task owner', () async {
      final before = await repos.notifications.unreadCount(SeedData.linaId);

      await repos.applications.apply(
        taskId: SeedData.taskPhotosId,
        applicantId: SeedData.meId,
        message: 'Je peux retoucher ces photos cette semaine.',
      );

      final after = await repos.notifications.unreadCount(SeedData.linaId);
      expect(after, before + 1);
    });

    test(
      'accepting assigns the task and rejects the other applicants',
      () async {
        final task = await repos.applications.accept(
          applicationId: SeedData.appPosterAminaId,
          clientId: SeedData.meId,
        );

        expect(task.status, TaskStatus.assigned);
        expect(task.assignedProviderId, SeedData.aminaId);

        final applications = await repos.applications.forTask(
          taskId: SeedData.taskPosterId,
          actorId: SeedData.meId,
        );
        final byId = {for (final a in applications) a.id: a.status};
        expect(byId[SeedData.appPosterAminaId], ApplicationStatus.accepted);
        expect(
          byId[SeedData.appPosterYacineMId],
          ApplicationStatus.notSelected,
        );
      },
    );

    test('only the task owner can accept', () {
      expect(
        repos.applications.accept(
          applicationId: SeedData.appPosterAminaId,
          clientId: SeedData.aminaId,
        ),
        throwsA(isA<RepositoryException>()),
      );
    });
  });

  group('task lifecycle', () {
    test('provider marks done, client confirms, task is completed', () async {
      final waiting = await repos.tasks.markCompleted(
        taskId: SeedData.taskSlidesId,
        providerId: SeedData.yacineMId,
      );
      expect(waiting.status, TaskStatus.assigned);
      expect(waiting.isWaitingForConfirmation, isTrue);

      final done = await repos.tasks.confirmCompletion(
        taskId: SeedData.taskSlidesId,
        clientId: SeedData.meId,
      );
      expect(done.status, TaskStatus.completed);
    });

    test('the client cannot confirm before the provider marked it done', () {
      expect(
        repos.tasks.confirmCompletion(
          taskId: SeedData.taskSlidesId,
          clientId: SeedData.meId,
        ),
        throwsA(isA<RepositoryException>()),
      );
    });

    test('cancelling an assigned task requires a reason', () async {
      await expectLater(
        repos.tasks.cancelTask(
          taskId: SeedData.taskSlidesId,
          actorId: SeedData.meId,
        ),
        throwsA(isA<RepositoryException>()),
      );

      final cancelled = await repos.tasks.cancelTask(
        taskId: SeedData.taskSlidesId,
        actorId: SeedData.meId,
        reason: 'Le club a annulé la réunion.',
      );
      expect(cancelled.status, TaskStatus.cancelled);
    });

    test('accepting a direct request assigns the task to me', () async {
      final task = await repos.tasks.respondToDirectRequest(
        taskId: SeedData.taskDirectId,
        providerId: SeedData.meId,
        accept: true,
      );

      expect(task.status, TaskStatus.assigned);
      expect(task.assignedProviderId, SeedData.meId);
    });

    test('an in-person task needs a city', () {
      expect(
        repos.tasks.createTask(
          ownerId: SeedData.meId,
          title: 'Cours de maths',
          description: 'Deux heures de soutien.',
          category: TaskCategory.tutoring,
          budget: 1500,
          deadline: DateTime(2026, 12, 5),
          mode: WorkMode.inPerson,
        ),
        throwsA(isA<RepositoryException>()),
      );
    });
  });

  group('reviews', () {
    test('a review stays hidden until both people have reviewed', () async {
      Future<int> visibleForAmina() async => (await repos.reviews.forUser(
        userId: SeedData.aminaId,
        role: ReviewRole.asProvider,
      )).length;

      // Confirm a completed task with Amina that has no reviews yet.
      await repos.tasks.confirmCompletion(
        taskId: SeedData.taskFlyerId,
        clientId: SeedData.meId,
      );

      final initial = await visibleForAmina();

      // I (the client) review Amina: hidden, she has not reviewed me yet.
      await repos.reviews.submit(
        taskId: SeedData.taskFlyerId,
        authorId: SeedData.meId,
        rating: 5,
        comment: 'Flyers très réussis.',
      );
      expect(await visibleForAmina(), initial);

      // Amina reviews me: now both are revealed.
      await repos.reviews.submit(
        taskId: SeedData.taskFlyerId,
        authorId: SeedData.aminaId,
        rating: 4,
      );
      expect(await visibleForAmina(), initial + 1);
    });

    test('one review per person per task', () async {
      await repos.reviews.submit(
        taskId: SeedData.taskLogoId,
        authorId: SeedData.meId,
        rating: 5,
      );

      expect(
        repos.reviews.submit(
          taskId: SeedData.taskLogoId,
          authorId: SeedData.meId,
          rating: 3,
        ),
        throwsA(isA<RepositoryException>()),
      );
    });
  });

  group('messages', () {
    test('sending works while the task is assigned', () async {
      await repos.messages.send(
        taskId: SeedData.taskSlidesId,
        senderId: SeedData.meId,
        text: 'Parfait, merci !',
      );

      final messages = await repos.messages
          .watchMessages(SeedData.taskSlidesId)
          .first;
      expect(messages.last.text, 'Parfait, merci !');
    });

    test('a completed task chat is read-only', () {
      expect(
        repos.messages.send(
          taskId: SeedData.taskLogoId,
          senderId: SeedData.meId,
          text: 'Bonjour',
        ),
        throwsA(isA<RepositoryException>()),
      );
    });
  });

  group('auth', () {
    test('a known number signs in, an unknown one must register', () async {
      final signedOut = AppRepositories.inMemory(latency: Duration.zero);
      expect(signedOut.auth.currentUser, isNull);

      final existing = await signedOut.auth.verifyCode(
        phone: '0555 12 34 56',
        code: '123456',
      );
      expect(existing?.id, SeedData.meId);

      final unknown = await signedOut.auth.verifyCode(
        phone: '699999999',
        code: '123456',
      );
      expect(unknown, isNull);
    });
  });
}
