import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

import 'test_support.dart';

void main() {
  /// The viewer state of [taskId] as seen by [viewerId].
  Future<TaskViewerState> stateOf(
    AppRepositories repos,
    String taskId, {
    String viewerId = SeedData.meId,
  }) async {
    final details = await repos.tasks.details(
      taskId: taskId,
      viewerId: viewerId,
    );
    return details.viewerState;
  }

  group('viewer state: the ten rows of section 7', () {
    test('owner, open', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskPosterId),
        TaskViewerState.ownerOpen,
      );
    });

    test('owner, assigned', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskSlidesId),
        TaskViewerState.ownerAssigned,
      );
    });

    test('owner, provider marked done', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskFlyerId),
        TaskViewerState.ownerAwaitingConfirmation,
      );
    });

    test('owner, completed', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskLogoId),
        TaskViewerState.ownerCompleted,
      );
    });

    test('provider, open and not applied', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskPhotosId),
        TaskViewerState.providerCanApply,
      );
    });

    test('provider, open and applied', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskMenuId),
        TaskViewerState.providerApplied,
      );
    });

    test('provider, direct request to me', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskDirectId),
        TaskViewerState.providerDirectRequest,
      );
    });

    test('provider, assigned to me', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskNoticeId),
        TaskViewerState.providerAssigned,
      );
    });

    test('provider, I marked it done', () async {
      expect(
        await stateOf(buildRepos(), SeedData.taskResumeId),
        TaskViewerState.providerAwaitingConfirmation,
      );
    });

    test('provider, completed', () async {
      expect(
        await stateOf(buildRepos(), 't_history_6'),
        TaskViewerState.providerCompleted,
      );
    });

    test('unavailable: cancelled, taken by someone else, or private', () async {
      final repos = buildRepos();
      expect(
        await stateOf(repos, SeedData.taskCancelledId),
        TaskViewerState.unavailable,
      );
      expect(
        await stateOf(repos, SeedData.taskTakenId),
        TaskViewerState.unavailable,
      );
      // Somebody else's direct request is private.
      expect(
        await stateOf(
          repos,
          SeedData.taskDirectId,
          viewerId: SeedData.linaId,
        ),
        TaskViewerState.unavailable,
      );
    });
  });

  group('the state follows the lifecycle', () {
    test('applying flips "Apply" to "Applied"', () async {
      final repos = buildRepos();
      expect(
        await stateOf(repos, SeedData.taskPhotosId),
        TaskViewerState.providerCanApply,
      );
      await repos.applications.apply(
        taskId: SeedData.taskPhotosId,
        applicantId: SeedData.meId,
        message: 'Je peux retoucher ces photos cette semaine.',
      );
      expect(
        await stateOf(repos, SeedData.taskPhotosId),
        TaskViewerState.providerApplied,
      );
    });

    test('mark done then confirm walks both sides forward', () async {
      final repos = buildRepos();
      await repos.tasks.markCompleted(
        taskId: SeedData.taskNoticeId,
        providerId: SeedData.meId,
      );
      expect(
        await stateOf(repos, SeedData.taskNoticeId),
        TaskViewerState.providerAwaitingConfirmation,
      );
      expect(
        await stateOf(
          repos,
          SeedData.taskNoticeId,
          viewerId: SeedData.linaId,
        ),
        TaskViewerState.ownerAwaitingConfirmation,
      );

      await repos.tasks.confirmCompletion(
        taskId: SeedData.taskNoticeId,
        clientId: SeedData.linaId,
      );
      expect(
        await stateOf(repos, SeedData.taskNoticeId),
        TaskViewerState.providerCompleted,
      );
    });

    test('declining a direct request makes it unavailable to me', () async {
      final repos = buildRepos();
      await repos.tasks.respondToDirectRequest(
        taskId: SeedData.taskDirectId,
        providerId: SeedData.meId,
        accept: false,
      );
      expect(
        await stateOf(repos, SeedData.taskDirectId),
        TaskViewerState.unavailable,
      );
    });
  });

  group('details payload', () {
    test('owner view carries the count and the assigned provider', () async {
      final repos = buildRepos();

      final open = await repos.tasks.details(
        taskId: SeedData.taskPosterId,
        viewerId: SeedData.meId,
      );
      expect(open.applicationCount, 2);
      expect(open.assignedProvider, isNull);
      expect(open.owner.id, SeedData.meId);

      final assigned = await repos.tasks.details(
        taskId: SeedData.taskSlidesId,
        viewerId: SeedData.meId,
      );
      expect(assigned.assignedProvider!.id, SeedData.yacineMId);
    });

    test('provider view carries my own application', () async {
      final details = await buildRepos().tasks.details(
        taskId: SeedData.taskMenuId,
        viewerId: SeedData.meId,
      );
      expect(details.myApplication, isNotNull);
      expect(details.myApplication!.status, ApplicationStatus.pending);
    });

    test('hasReviewed drives "Rate" -> "Reviewed"', () async {
      final repos = buildRepos();
      var details = await repos.tasks.details(
        taskId: SeedData.taskLogoId,
        viewerId: SeedData.meId,
      );
      expect(details.hasReviewed, isFalse);

      await repos.reviews.submit(
        taskId: SeedData.taskLogoId,
        authorId: SeedData.meId,
        rating: 5,
      );
      details = await repos.tasks.details(
        taskId: SeedData.taskLogoId,
        viewerId: SeedData.meId,
      );
      expect(details.hasReviewed, isTrue);
    });

    test('an unknown task is notFound', () async {
      await expectLater(
        buildRepos().tasks.details(taskId: 't_nope', viewerId: SeedData.meId),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });
  });
}
