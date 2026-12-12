import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [ApplicationRepository].
///
/// The applications table is protected by row-level security: an applicant
/// sees their own rows, a client sees the applications of their tasks. The
/// business checks below repeat the in-memory rules so the screens get the
/// same [RepositoryException]s whatever the backend.
class SupabaseApplicationRepository implements ApplicationRepository {
  SupabaseApplicationRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<TaskApplication>> forTask({
    required String taskId,
    required String actorId,
  }) => guardSupabase(() async {
    final task = await _task(taskId);
    if (task.ownerId != actorId) {
      throw RepositoryException.notAllowed(
        'Only the owner can read the applications.',
      );
    }
    final rows = await client
        .from(SupabaseTables.applications)
        .select()
        .eq(column('taskId'), taskId)
        .order(column('createdAt'), ascending: false);
    return [for (final row in rows) _application(row)];
  });

  @override
  Future<int> countForTask(String taskId) => guardSupabase(() async {
    // A security-definer function: a normal select is hidden by RLS for
    // everyone except the task owner and the applicants themselves.
    final result = await client.rpc(
      'application_count',
      params: {'p_task_id': taskId},
    );
    return (result as num?)?.toInt() ?? 0;
  });

  @override
  Future<Map<String, int>> countsForTasks(Iterable<String> taskIds) =>
      guardSupabase(() async {
        final ids = taskIds.toSet().toList();
        if (ids.isEmpty) return <String, int>{};

        final result = await client.rpc(
          'application_counts',
          params: {'p_task_ids': ids},
        );
        final counts = {for (final id in ids) id: 0};
        for (final row in (result as List? ?? const [])) {
          final map = (row as Map).cast<String, dynamic>();
          final id = map['task_id'];
          if (id is String) {
            counts[id] = (map['count'] as num?)?.toInt() ?? 0;
          }
        }
        return counts;
      });

  @override
  Future<int> pendingCountForOwner(String ownerId) => guardSupabase(() async {
    final tasks = await client
        .from(SupabaseTables.tasks)
        .select('id')
        .eq(column('ownerId'), ownerId)
        .eq(column('status'), TaskStatus.open.name);
    final taskIds = [
      for (final row in tasks)
        if (row['id'] is String) row['id'] as String,
    ];
    if (taskIds.isEmpty) return 0;

    final applications = await client
        .from(SupabaseTables.applications)
        .select('id')
        .inFilter(column('taskId'), taskIds)
        .eq(column('status'), ApplicationStatus.pending.name);
    return applications.length;
  });

  @override
  Future<TaskApplication?> myApplication({
    required String taskId,
    required String applicantId,
  }) => guardSupabase(
    () => _myApplication(taskId: taskId, applicantId: applicantId),
  );

  @override
  Future<List<TaskApplication>> byApplicant(String applicantId) =>
      guardSupabase(() async {
        final rows = await client
            .from(SupabaseTables.applications)
            .select()
            .eq(column('applicantId'), applicantId)
            .order(column('createdAt'), ascending: false);
        return [for (final row in rows) _application(row)];
      });

  @override
  Future<TaskApplication> apply({
    required String taskId,
    required String applicantId,
    required String message,
  }) => guardSupabase(() async {
    final cleanMessage = message.trim();
    if (cleanMessage.length < 10 || cleanMessage.length > 300) {
      throw RepositoryException.invalidInput(
        'The message must have 10 to 300 characters.',
      );
    }

    final task = await _task(taskId);
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This task is no longer open.');
    }
    if (task.isDirectRequest) {
      throw RepositoryException.invalidState(
        'A direct request cannot receive applications.',
      );
    }
    if (task.ownerId == applicantId) {
      throw RepositoryException.notAllowed(
        'You cannot apply to your own task.',
      );
    }
    if ((await _blockedWith(applicantId)).contains(task.ownerId)) {
      throw RepositoryException.notAllowed('This user is blocked.');
    }
    if (await _myApplication(taskId: taskId, applicantId: applicantId) !=
        null) {
      throw RepositoryException.invalidState(
        'You already applied to this task.',
      );
    }

    final application = TaskApplication(
      id: '', // The database generates the id.
      taskId: taskId,
      applicantId: applicantId,
      message: cleanMessage,
      createdAt: DateTime.now(),
    );
    final row = await client
        .from(SupabaseTables.applications)
        .insert(toRow('', application.toMap())..remove('id'))
        .select()
        .single();
    final saved = _application(row);

    await _notify(
      userId: task.ownerId,
      type: NotificationType.newApplication,
      task: task,
      actorName: await _nameOf(applicantId),
    );
    return saved;
  });

    @override
  Future<void> withdraw({
    required String taskId,
    required String applicantId,
  }) => guardSupabase(() async {
    final mine = await _myApplication(taskId: taskId, applicantId: applicantId);
    if (mine == null) throw RepositoryException.notFound('Application');
    final task = await _task(taskId);
    if (mine.status != ApplicationStatus.pending ||
        task.status != TaskStatus.open) {
      throw RepositoryException.invalidState(
        'This application can no longer be withdrawn.',
      );
    }
    // Only deletes while it is still pending. No row deleted means somebody
    // handled it in the meantime (or row security refused).
    final deleted = await client
        .from(SupabaseTables.applications)
        .delete()
        .eq('id', mine.id)
        .eq(column('status'), ApplicationStatus.pending.name)
        .select('id');
    if (deleted.isEmpty) {
      throw RepositoryException.invalidState(
        'This application can no longer be withdrawn.',
      );
    }
  });

  @override
  Future<Task> accept({
    required String applicationId,
    required String clientId,
  }) => guardSupabase(() async {
    final application = await _applicationById(applicationId);
    final task = await _task(application.taskId);

    if (task.ownerId != clientId) {
      throw RepositoryException.notAllowed('Only the owner can accept.');
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This task is no longer open.');
    }
    if (application.status != ApplicationStatus.pending) {
      throw RepositoryException.invalidState(
        'This application was already handled.',
      );
    }

    // The `status = open` condition makes two simultaneous accepts safe:
    // the second one finds no row and gets invalidState.
    final row = await client
        .from(SupabaseTables.tasks)
        .update({
          column('status'): TaskStatus.assigned.name,
          column('assignedProviderId'): application.applicantId,
        })
        .eq('id', task.id)
        .eq(column('status'), TaskStatus.open.name)
        .select()
        .maybeSingle();
    if (row == null) {
      throw RepositoryException.invalidState(
        'The task changed in the meantime. Reload it and try again.',
      );
    }
    final assigned = _taskFromRow(row);

    // ONE logical operation, three effects, like the in-memory backend:
    // assign the task, mark every application, tell every applicant.
    final actorName = await _nameOf(clientId);
    final rows = await client
        .from(SupabaseTables.applications)
        .select()
        .eq(column('taskId'), task.id);
    for (final row in rows) {
      final other = _application(row);
      final isChosen = other.id == application.id;
      await client
          .from(SupabaseTables.applications)
          .update({
            column('status'):
                (isChosen
                        ? ApplicationStatus.accepted
                        : ApplicationStatus.notSelected)
                    .name,
          })
          .eq('id', other.id);
      await _notify(
        userId: other.applicantId,
        type: isChosen
            ? NotificationType.applicationAccepted
            : NotificationType.applicationNotSelected,
        task: assigned,
        actorName: actorName,
      );
    }
    return assigned;
  });

  // ---- Helpers ------------------------------------------------------------

  TaskApplication _application(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return TaskApplication.fromMap(id, map);
  }

  Task _taskFromRow(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return Task.fromMap(id, map);
  }

  Future<Task> _task(String id) async {
    final rows = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq('id', id)
        .limit(1);
    if (rows.isEmpty) throw RepositoryException.notFound('Task');
    return _taskFromRow(rows.first);
  }

  Future<TaskApplication> _applicationById(String id) async {
    final rows = await client
        .from(SupabaseTables.applications)
        .select()
        .eq('id', id)
        .limit(1);
    if (rows.isEmpty) throw RepositoryException.notFound('Application');
    return _application(rows.first);
  }

  Future<TaskApplication?> _myApplication({
    required String taskId,
    required String applicantId,
  }) async {
    final rows = await client
        .from(SupabaseTables.applications)
        .select()
        .eq(column('taskId'), taskId)
        .eq(column('applicantId'), applicantId)
        .limit(1);
    return rows.isEmpty ? null : _application(rows.first);
  }

  /// Every user who blocked [userId] or was blocked by them.
  Future<Set<String>> _blockedWith(String userId) async {
    final rows = await client
        .from(SupabaseTables.blocks)
        .select('${column('blockerId')},${column('blockedId')}')
        .or(
          '${column('blockerId')}.eq.${_quoted(userId)},'
          '${column('blockedId')}.eq.${_quoted(userId)}',
        );
    return {
      for (final row in rows)
        for (final id in [row[column('blockerId')], row[column('blockedId')]])
          if (id is String && id != userId) id,
    };
  }

  Future<String?> _nameOf(String userId) async {
    try {
      final rows = await client
          .from(SupabaseTables.publicProfiles)
          .select('name')
          .eq('id', userId)
          .limit(1);
      return rows.isEmpty ? null : rows.first['name'] as String?;
    } on Exception {
      return null;
    }
  }

  /// Inserts the notification and ignores failures, because the application
  /// change is already saved.
  Future<void> _notify({
    required String userId,
    required NotificationType type,
    required Task task,
    String? actorName,
  }) async {
    try {
      await client.from(SupabaseTables.notifications).insert({
        column('userId'): userId,
        column('type'): type.name,
        column('createdAt'): DateTime.now().millisecondsSinceEpoch,
        column('taskId'): task.id,
        column('taskTitle'): task.title,
        column('actorName'): ?actorName,
        column('isRead'): false,
      });
    } on Exception {
      // The application change is already saved; do not fail the call.
    }
  }

  /// Double-quoted value for PostgREST `or(...)` filters.
  String _quoted(String value) =>
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
}
