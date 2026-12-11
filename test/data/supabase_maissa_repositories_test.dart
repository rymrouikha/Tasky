import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/supabase/supabase_application_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_message_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_notification_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/data/repositories/supabase/supabase_safety_repository.dart';

import 'supabase_fake.dart';
import 'test_support.dart';

/// The four repositories of Maissa's sprint, against [FakeSupabase]: the real
/// queries, without a network. The fake does not enforce RLS; the permission
/// checks that live in the repositories are tested explicitly.
void main() {
  late FakeSupabase fake;

  setUp(() {
    fake = FakeSupabase();
    fake.tables['public_profiles'] = [
      _profileRow(_meUser),
      _profileRow(_providerUser),
      _profileRow(_otherUser),
    ];
    fake.tables['blocks'] = [];
  });

  group('SupabaseApplicationRepository', () {
    late SupabaseApplicationRepository repo;

    setUp(() => repo = SupabaseApplicationRepository(fake.client));

    test(
      'forTask returns the applications and refuses other readers',
      () async {
        fake.tables['tasks'] = [_taskRow(_task())];
        fake.tables['applications'] = [
          _applicationRow(_application('a1', _provider, 'First message here')),
          _applicationRow(_application('a2', _other, 'Second message here')),
        ];

        final applications = await repo.forTask(
          taskId: _taskOpen,
          actorId: _me,
        );
        expect(applications.map((a) => a.id), containsAll(['a1', 'a2']));

        await expectLater(
          repo.forTask(taskId: _taskOpen, actorId: _other),
          throwsA(repoError(RepositoryErrorType.notAllowed)),
        );
      },
    );

    test(
      'countsForTasks uses application_counts and fills missing ids',
      () async {
        fake.rpcs['application_counts'] = (params) => [
          {'task_id': _taskOpen, 'count': 2},
        ];

        final counts = await repo.countsForTasks([_taskOpen, 't_empty']);
        expect(counts, {_taskOpen: 2, 't_empty': 0});
      },
    );

    test('pendingCountForOwner counts only open tasks', () async {
      fake.tables['tasks'] = [
        _taskRow(_task()),
        _taskRow(
          _task(
            id: 't_assigned',
            status: TaskStatus.assigned,
            assignedProviderId: _provider,
          ),
        ),
        _taskRow(_task(id: 't_other', ownerId: _other)),
      ];
      fake.tables['applications'] = [
        _applicationRow(_application('a1', _provider, 'Message for open')),
        _applicationRow(
          _application(
            'a2',
            _other,
            'Message for assigned',
            taskId: 't_assigned',
          ),
        ),
        _applicationRow(
          _application('a3', _provider, 'Message for other', taskId: 't_other'),
        ),
      ];

      expect(await repo.pendingCountForOwner(_me), 1);
    });

    test('apply inserts the application and notifies the owner', () async {
      fake.tables['tasks'] = [_taskRow(_task())];

      final application = await repo.apply(
        taskId: _taskOpen,
        applicantId: _provider,
        message: 'I can do this very well',
      );

      expect(application.applicantId, _provider);
      expect(application.status, ApplicationStatus.pending);
      expect(fake.tables['applications'], hasLength(1));
      expect(fake.tables['notifications'], hasLength(1));
      expect(fake.tables['notifications']!.single['user_id'], _me);
    });

    test('apply refuses a short message before writing', () async {
      fake.tables['tasks'] = [_taskRow(_task())];

      await expectLater(
        repo.apply(taskId: _taskOpen, applicantId: _provider, message: 'short'),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      expect(fake.to('applications'), isEmpty);
    });

    test('apply refuses your own task and a duplicate', () async {
      fake.tables['tasks'] = [_taskRow(_task())];

      await expectLater(
        repo.apply(
          taskId: _taskOpen,
          applicantId: _me,
          message: 'I can do this very well',
        ),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );

      await repo.apply(
        taskId: _taskOpen,
        applicantId: _provider,
        message: 'I can do this very well',
      );
      await expectLater(
        repo.apply(
          taskId: _taskOpen,
          applicantId: _provider,
          message: 'I can do this very well',
        ),
        throwsA(repoError(RepositoryErrorType.invalidState)),
      );
    });

    test('accept assigns the task and marks every application', () async {
      fake.tables['tasks'] = [_taskRow(_task())];
      fake.tables['applications'] = [
        _applicationRow(_application('a1', _provider, 'First message here')),
        _applicationRow(_application('a2', _other, 'Second message here')),
      ];

      final task = await repo.accept(applicationId: 'a1', clientId: _me);

      expect(task.status, TaskStatus.assigned);
      expect(task.assignedProviderId, _provider);
      final rows = fake.tables['applications']!;
      expect(
        rows.firstWhere((r) => r['id'] == 'a1')['status'],
        ApplicationStatus.accepted.name,
      );
      expect(
        rows.firstWhere((r) => r['id'] == 'a2')['status'],
        ApplicationStatus.notSelected.name,
      );
      expect(fake.tables['notifications'], hasLength(2));
    });

    test('accept refuses a client who does not own the task', () async {
      fake.tables['tasks'] = [_taskRow(_task())];
      fake.tables['applications'] = [
        _applicationRow(_application('a1', _provider, 'First message here')),
      ];

      await expectLater(
        repo.accept(applicationId: 'a1', clientId: _other),
        throwsA(repoError(RepositoryErrorType.notAllowed)),
      );
    });
  });

  group('SupabaseMessageRepository', () {
    late SupabaseMessageRepository repo;

    setUp(() => repo = SupabaseMessageRepository(fake.client));

    test('threads groups messages and counts unread ones', () async {
      fake.tables['tasks'] = [
        _taskRow(
          _task(
            id: _taskAssigned,
            status: TaskStatus.assigned,
            assignedProviderId: _provider,
          ),
        ),
        _taskRow(
          _task(
            id: _taskDone,
            status: TaskStatus.completed,
            assignedProviderId: _provider,
          ),
        ),
      ];
      fake.tables['messages'] = [
        _messageRow(
          Message(
            id: 'm1',
            taskId: _taskAssigned,
            senderId: _me,
            text: 'Hello',
            sentAt: DateTime(2026, 12, 2, 10),
          ),
        ),
        _messageRow(
          Message(
            id: 'm2',
            taskId: _taskAssigned,
            senderId: _provider,
            text: 'Hi',
            sentAt: DateTime(2026, 12, 2, 11),
          ),
        ),
      ];
      fake.tables['chat_reads'] = [
        {
          'task_id': _taskAssigned,
          'user_id': _me,
          'last_read_at': DateTime(2026, 12, 2, 10).millisecondsSinceEpoch,
        },
      ];

      final threads = await repo.threads(_me);

      expect(threads, hasLength(1));
      expect(threads.single.otherUser.id, _provider);
      expect(threads.single.lastMessage?.id, 'm2');
      expect(threads.single.unreadCount, 1);
    });

    test(
      'send validates the text, the participant and the task status',
      () async {
        fake.tables['tasks'] = [
          _taskRow(
            _task(
              id: _taskAssigned,
              status: TaskStatus.assigned,
              assignedProviderId: _provider,
            ),
          ),
        ];

        final message = await repo.send(
          taskId: _taskAssigned,
          senderId: _provider,
          text: 'Hello there',
        );
        expect(message.text, 'Hello there');
        expect(fake.tables['messages'], hasLength(1));

        await expectLater(
          repo.send(taskId: _taskAssigned, senderId: _other, text: 'Hello'),
          throwsA(repoError(RepositoryErrorType.notAllowed)),
        );
        await expectLater(
          repo.send(taskId: _taskAssigned, senderId: _provider, text: '  '),
          throwsA(repoError(RepositoryErrorType.invalidInput)),
        );

        fake.tables['tasks'] = [
          _taskRow(
            _task(
              id: _taskDone,
              status: TaskStatus.completed,
              assignedProviderId: _provider,
            ),
          ),
        ];
        await expectLater(
          repo.send(taskId: _taskDone, senderId: _provider, text: 'Hello'),
          throwsA(repoError(RepositoryErrorType.invalidState)),
        );
      },
    );

    test('markThreadRead upserts the read marker', () async {
      await repo.markThreadRead(taskId: _taskAssigned, userId: _me);

      expect(fake.tables['chat_reads'], hasLength(1));
      expect(fake.tables['chat_reads']!.single['task_id'], _taskAssigned);
      expect(fake.tables['chat_reads']!.single['user_id'], _me);
    });
  });

  group('SupabaseNotificationRepository', () {
    late SupabaseNotificationRepository repo;

    setUp(() {
      repo = SupabaseNotificationRepository(fake.client);
      fake.tables['notifications'] = [
        _notificationRow(
          AppNotification(
            id: 'n1',
            userId: _me,
            type: NotificationType.newApplication,
            createdAt: DateTime(2026, 12, 2),
          ),
        ),
        _notificationRow(
          AppNotification(
            id: 'n2',
            userId: _me,
            type: NotificationType.taskCancelled,
            createdAt: DateTime(2026, 12),
            isRead: true,
          ),
        ),
      ];
    });

    test(
      'forUser returns the rows and unreadCount only the unread ones',
      () async {
        expect(await repo.forUser(_me), hasLength(2));
        expect(await repo.unreadCount(_me), 1);
      },
    );

    test('markRead and markAllRead update the rows', () async {
      await repo.markRead('n1');
      expect(fake.tables['notifications']!.first['is_read'], true);

      await repo.markAllRead(_me);
      expect(
        fake.tables['notifications']!.every((row) => row['is_read'] == true),
        isTrue,
      );

      await expectLater(
        repo.markRead('missing'),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });

    test('addReviewReminder inserts a reviewReminder row', () async {
      await repo.addReviewReminder(
        userId: _me,
        taskId: _taskOpen,
        taskTitle: 'A task',
        actorName: 'Provider',
      );

      final row = fake.tables['notifications']!.last;
      expect(row['user_id'], _me);
      expect(row['type'], NotificationType.reviewReminder.name);
      expect(row['task_title'], 'A task');
    });
  });

  group('SupabaseSafetyRepository', () {
    late SupabaseSafetyRepository repo;

    setUp(() => repo = SupabaseSafetyRepository(fake.client));

    test('report stores the report and optionally blocks the user', () async {
      await repo.report(
        reporterId: _me,
        targetType: ReportTarget.user,
        targetId: _provider,
        reason: ReportReason.scamOrFraud,
        note: 'Bad behaviour',
        alsoBlock: true,
      );

      expect(fake.tables['reports'], hasLength(1));
      expect(fake.tables['blocks'], hasLength(1));
    });

    test('report validates the note, the target and self-reporting', () async {
      await expectLater(
        repo.report(
          reporterId: _me,
          targetType: ReportTarget.user,
          targetId: _me,
          reason: ReportReason.other,
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        repo.report(
          reporterId: _me,
          targetType: ReportTarget.user,
          targetId: _provider,
          reason: ReportReason.other,
          note: 'x'.padRight(201, 'x'),
        ),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        repo.report(
          reporterId: _me,
          targetType: ReportTarget.task,
          targetId: 'missing',
          reason: ReportReason.other,
        ),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });

    test('blockUser is idempotent and unblockUser removes the row', () async {
      await repo.blockUser(actorId: _me, targetId: _provider);
      await repo.blockUser(actorId: _me, targetId: _provider);
      expect(fake.tables['blocks'], hasLength(1));

      await repo.unblockUser(actorId: _me, targetId: _provider);
      expect(fake.tables['blocks'], isEmpty);
    });

    test('blockedUsers returns the profiles sorted by name', () async {
      fake.tables['blocks'] = [
        {'blocker_id': _me, 'blocked_id': _provider},
        {'blocker_id': _me, 'blocked_id': _other},
      ];

      final users = await repo.blockedUsers(_me);

      expect(users.map((u) => u.name), ['Other Two', 'Provider One']);
      expect(users.every((u) => u.phone.isEmpty), isTrue);
    });

    test('blockUser refuses yourself and an unknown user', () async {
      await expectLater(
        repo.blockUser(actorId: _me, targetId: _me),
        throwsA(repoError(RepositoryErrorType.invalidInput)),
      );
      await expectLater(
        repo.blockUser(actorId: _me, targetId: 'missing'),
        throwsA(repoError(RepositoryErrorType.notFound)),
      );
    });
  });
}

// ---- Fixtures -------------------------------------------------------------

const _me = 'u_me';
const _provider = 'u_provider';
const _other = 'u_other';
const _taskOpen = 't_open';
const _taskAssigned = 't_assigned';
const _taskDone = 't_done';

const _meUser = AppUser(
  id: _me,
  phone: '555000001',
  name: 'Me Client',
  city: 'Alger',
);

const _providerUser = AppUser(
  id: _provider,
  phone: '555000002',
  name: 'Provider One',
  city: 'Oran',
  skills: {TaskCategory.design},
);

const _otherUser = AppUser(
  id: _other,
  phone: '555000003',
  name: 'Other Two',
  city: 'Alger',
);

Task _task({
  String id = _taskOpen,
  String ownerId = _me,
  String? assignedProviderId,
  TaskStatus status = TaskStatus.open,
}) => Task(
  id: id,
  ownerId: ownerId,
  title: 'A task',
  description: 'A description',
  category: TaskCategory.design,
  budget: 3000,
  deadline: DateTime(2026, 12, 20),
  mode: WorkMode.remote,
  createdAt: DateTime(2026, 12),
  status: status,
  assignedProviderId: assignedProviderId,
);

TaskApplication _application(
  String id,
  String applicantId,
  String message, {
  String taskId = _taskOpen,
}) => TaskApplication(
  id: id,
  taskId: taskId,
  applicantId: applicantId,
  message: message,
  createdAt: DateTime(2026, 12, 2),
);

Map<String, dynamic> _profileRow(AppUser user) =>
    toRow(user.id, {...user.toMap(), 'phone': ''});

Map<String, dynamic> _taskRow(Task task) => toRow(task.id, task.toMap());

Map<String, dynamic> _applicationRow(TaskApplication application) =>
    toRow(application.id, application.toMap());

Map<String, dynamic> _messageRow(Message message) =>
    toRow(message.id, message.toMap());

Map<String, dynamic> _notificationRow(AppNotification notification) =>
    toRow(notification.id, notification.toMap());
