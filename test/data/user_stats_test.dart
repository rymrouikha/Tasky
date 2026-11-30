import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

import 'test_support.dart';

void main() {
  group('UserStats (pure)', () {
    test('overallRating weights both roles by their review count', () {
      const stats = UserStats(
        providerRating: ReviewSummary(average: 4.0, count: 2),
        clientRating: ReviewSummary(average: 5.0, count: 1),
      );
      expect(stats.reviewsCount, 3);
      expect(stats.overallRating.count, 3);
      expect(stats.overallRating.average, closeTo(13 / 3, 0.0001));
    });

    test('no reviews means empty ratings, not a rating of 0 stars', () {
      expect(UserStats.empty.overallRating.hasReviews, isFalse);
      expect(UserStats.empty.tasksCompleted, 0);
    });

    test('ratingFor picks the right role', () {
      const stats = UserStats(
        providerRating: ReviewSummary(average: 4.0, count: 2),
        clientRating: ReviewSummary(average: 5.0, count: 1),
      );
      expect(stats.ratingFor(ReviewRole.asProvider).average, 4.0);
      expect(stats.ratingFor(ReviewRole.asClient).average, 5.0);
    });
  });

  group('statsFor (seed data)', () {
    test('my provider and client numbers match the seed', () async {
      final repos = buildRepos();
      final stats = await repos.users.statsFor(SeedData.meId);

      expect(stats.providerRating.count, 2);
      expect(stats.providerRating.average, closeTo(4.5, 0.0001));
      expect(stats.tasksCompletedAsProvider, 2);

      // Amina's review of me is still hidden, so only Lina's counts.
      expect(stats.clientRating.count, 1);
      expect(stats.clientRating.average, closeTo(5.0, 0.0001));
      expect(stats.tasksCompletedAsClient, 2);
    });

    test('Amina: three tasks done as provider, rated 5.0 twice', () async {
      final stats = await buildRepos().users.statsFor(SeedData.aminaId);
      expect(stats.providerRating.count, 2);
      expect(stats.providerRating.average, closeTo(5.0, 0.0001));
      expect(stats.tasksCompletedAsProvider, 3);
    });

    test('a brand new account has empty stats', () async {
      final repos = buildRepos(signedIn: false);
      final user = await repos.auth.completeRegistration(
        phone: '0666000000',
        name: 'Nouveau Compte',
        city: 'Alger',
      );
      final stats = await repos.users.statsFor(user.id);
      expect(stats.reviewsCount, 0);
      expect(stats.tasksCompleted, 0);
    });

    test('reviewing reveals both reviews and updates both profiles', () async {
      final repos = buildRepos();

      await repos.reviews.submit(
        taskId: SeedData.taskLogoId,
        authorId: SeedData.meId,
        rating: 4,
        comment: 'Très bon travail.',
      );

      // Amina's hidden review of me is now public.
      final me = await repos.users.statsFor(SeedData.meId);
      expect(me.clientRating.count, 2);

      // My 4 stars joined her two 5-star reviews.
      final amina = await repos.users.statsFor(SeedData.aminaId);
      expect(amina.providerRating.count, 3);
      expect(amina.providerRating.average, closeTo(14 / 3, 0.0001));
    });

    test('statsForMany answers a whole list in one call', () async {
      final repos = buildRepos();
      final map = await repos.users.statsForMany([
        SeedData.aminaId,
        SeedData.karimId,
        SeedData.aminaId, // Duplicates are fine.
      ]);
      expect(map.keys, unorderedEquals([SeedData.aminaId, SeedData.karimId]));
      expect(map[SeedData.karimId]!.providerRating.average, 4.0);
    });

    test('an unknown id is notFound', () async {
      await expectLater(
        buildRepos().users.statsFor('u_nobody'),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });
  });

  group('batch helpers', () {
    test('getByIds returns users keyed by id', () async {
      final users = await buildRepos().users.getByIds([
        SeedData.aminaId,
        SeedData.karimId,
      ]);
      expect(users[SeedData.aminaId]!.name, 'Amina Belkacem');
      expect(users[SeedData.karimId]!.name, 'Karim Hadj');
    });

    test('countsForTasks gives 0 for tasks without applications', () async {
      final counts = await buildRepos().applications.countsForTasks([
        SeedData.taskPosterId,
        SeedData.taskTranslateId,
        SeedData.taskPhotosId,
      ]);
      expect(counts[SeedData.taskPosterId], 2);
      expect(counts[SeedData.taskTranslateId], 2);
      expect(counts[SeedData.taskPhotosId], 0);
    });

    test('pendingCountForOwner counts only open tasks', () async {
      final repos = buildRepos();
      // poster 2 + translate 2 + tutoring 1.
      expect(await repos.applications.pendingCountForOwner(SeedData.meId), 5);

      // Accepting Amina assigns the poster, so its applications stop counting.
      await repos.applications.accept(
        applicationId: SeedData.appPosterAminaId,
        clientId: SeedData.meId,
      );
      expect(await repos.applications.pendingCountForOwner(SeedData.meId), 3);
    });
  });
}
