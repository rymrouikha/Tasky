import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';

/// Every test freezes "now" so seed deadlines and the 14-day review rule are
/// deterministic.
final DateTime fixedNow = DateTime(2026, 11, 28, 12);

/// Repositories filled with the seed data, no artificial delay, frozen clock,
/// signed in as Yacine Benali ([SeedData.meId]).
AppRepositories buildRepos({bool signedIn = true}) => AppRepositories.inMemory(
  signedIn: signedIn,
  latency: Duration.zero,
  clock: () => fixedNow,
);

/// Matches a [RepositoryException] of the given type.
Matcher repoError(RepositoryErrorType type) => isA<RepositoryException>().having(
  (e) => e.type,
  'type',
  type,
);
