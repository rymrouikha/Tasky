import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

import 'test_support.dart';

/// guardSupabase (errors -> RepositoryException) and toRow / fromRow
/// (model maps <-> snake_case table rows). No network needed.
void main() {
  group('guardSupabase', () {
    Future<void> expectType(Object error, RepositoryErrorType type) =>
        expectLater(
          guardSupabase<void>(() async => throw error),
          throwsA(repoError(type)),
        );

    test('returns the value when nothing fails', () async {
      expect(await guardSupabase(() async => 42), 42);
    });

    test('maps Postgres and PostgREST codes', () async {
      await expectType(
        const PostgrestException(message: 'no row', code: 'PGRST116'),
        RepositoryErrorType.notFound,
      );
      await expectType(
        const PostgrestException(message: 'rls', code: '42501'),
        RepositoryErrorType.notAllowed,
      );
      await expectType(
        const PostgrestException(message: 'check', code: '23514'),
        RepositoryErrorType.invalidInput,
      );
      await expectType(
        const PostgrestException(message: 'dup', code: '23505'),
        RepositoryErrorType.invalidState,
      );
      await expectType(
        const PostgrestException(message: '?'),
        RepositoryErrorType.invalidState,
      );
    });

    test('maps Supabase Auth codes', () async {
      await expectType(
        const AuthException('expired', code: 'otp_expired'),
        RepositoryErrorType.invalidInput,
      );
      await expectType(
        const AuthException('banned', code: 'user_banned'),
        RepositoryErrorType.notAllowed,
      );
      await expectType(
        const AuthException('slow down', code: 'over_sms_send_rate_limit'),
        RepositoryErrorType.invalidState,
      );
    });

    test(
      'network failures become invalidState (offline cache fallback)',
      () async {
        await expectType(
          ClientException('Failed host lookup'),
          RepositoryErrorType.invalidState,
        );
        await expectType(
          const SocketException('offline'),
          RepositoryErrorType.invalidState,
        );
        await expectType(
          TimeoutException('slow', const Duration(seconds: 10)),
          RepositoryErrorType.invalidState,
        );
      },
    );

    test(
      'RepositoryException passes through, other errors are not hidden',
      () async {
        await expectType(
          RepositoryException.notAllowed('owner only'),
          RepositoryErrorType.notAllowed,
        );
        await expectLater(
          guardSupabase<void>(() async => throw StateError('bug')),
          throwsA(isA<StateError>()),
        );
      },
    );
  });

  group('toRow / fromRow', () {
    late InMemoryDatabase db;

    setUp(() {
      db = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
      SeedData.populate(db);
    });

    test('columns are snake_case, id is a column, nested keys unchanged', () {
      final user = db
          .userById(SeedData.meId)
          .copyWith(
            portfolio: const [
              PortfolioItem(id: 'p1', title: 'Affiche', imageAsset: 'a.png'),
            ],
          );
      final row = toRow(user.id, user.toMap());

      expect(row['id'], SeedData.meId);
      expect(row.containsKey('custom_tags'), isTrue);
      expect(row.containsKey('is_deleted'), isTrue);
      expect(row.keys.where((k) => k.contains(RegExp('[A-Z]'))), isEmpty);
      final portfolio = row['portfolio']! as List;
      expect((portfolio.single as Map).containsKey('imageAsset'), isTrue);
    });

    test('every seed model survives toRow -> fromRow -> fromMap', () {
      void roundTrip<T>(
        List<T> items,
        String Function(T) idOf,
        Map<String, Object?> Function(T) toMap,
        T Function(String, Map<String, Object?>) fromMap,
      ) {
        for (final item in items) {
          final (id, map) = fromRow(toRow(idOf(item), toMap(item)));
          expect(id, idOf(item));
          expect(toMap(fromMap(id, map)), toMap(item));
        }
      }

      roundTrip<AppUser>(
        db.users,
        (x) => x.id,
        (x) => x.toMap(),
        AppUser.fromMap,
      );
      roundTrip<Task>(db.tasks, (x) => x.id, (x) => x.toMap(), Task.fromMap);
      roundTrip<TaskApplication>(
        db.applications,
        (x) => x.id,
        (x) => x.toMap(),
        TaskApplication.fromMap,
      );
      roundTrip<Review>(
        db.reviews,
        (x) => x.id,
        (x) => x.toMap(),
        Review.fromMap,
      );
      roundTrip<Message>(
        db.messages,
        (x) => x.id,
        (x) => x.toMap(),
        Message.fromMap,
      );
      roundTrip<AppNotification>(
        db.notifications,
        (x) => x.id,
        (x) => x.toMap(),
        AppNotification.fromMap,
      );
    });

    test('column() converts a field name for filters', () {
      expect(column('assignedProviderId'), 'assigned_provider_id');
      expect(column('title'), 'title');
    });

    test('a row without a text id throws RepositoryException', () {
      expect(
        () => fromRow({'title': 'x'}),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
    });
  });
}
