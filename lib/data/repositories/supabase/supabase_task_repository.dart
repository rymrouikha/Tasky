import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [TaskRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseTaskRepository implements TaskRepository {
  SupabaseTaskRepository(this.client);

  final SupabaseClient client;


/// browse: builds one query wih all the public-list rules: open, not mine,
/// no direct requests, no blocked users, then the filters. Sorts newest
/// first and pages with range
  @override
  Future<List<Task>> browse({
    required String viewerId,
    TaskFilter filter = TaskFilter.empty,
    int offset = 0,
    int limit = 20,
  }) => guardSupabase(() async {
    if (limit <= 0) return const <Task>[];

    var query = client
      .from(SupabaseTables.tasks)
      .select()
      .eq(column('status'), TaskStatus.open.name)
      .neq(column('ownerId'), viewerId)
      .isFilter(column('directRequestToId'), null);

    final blocked = await _blockedWith(viewerId);
    if (blocked.isNotEmpty) {
      query = query.not(column('ownerId'), 'in', blocked.toList());
    }

    final text = _cleanSearchText(filter.query);
    if (text.isNotEmpty) {
      query = query.or(
        '${column('title')}.ilike."%$text%",'
        '${column('description')}.ilike."%$text%"',
      );
    }
    if (filter.categories.isNotEmpty) {
      query = query.inFilter(column('category'), [
        for (final category in filter.categories) category.name,
      ]);
    }
    final minBudget = filter.minBudget;
    if (minBudget != null) query = query.gte(column('budget'), minBudget);
    final maxBudget = filter.maxBudget;
    if (maxBudget != null) query = query.lte(column('budget'), maxBudget);
    final mode = filter.mode;
    if (mode != null) query = query.eq(column('mode'), mode.name);

    // Remote tasks pass the city filter; only in-person ones are restricted.
    final city = filter.city;
    if (city != null) {
      query = query.or(
        '${column('mode')}.eq.${WorkMode.remote.name},'
        '${column('city')}.eq.${_quoted(city)}',
      );
    }
    final days = switch (filter.deadline) {
      DeadlineFilter.any => null,
      DeadlineFilter.thisWeek => 7,
      DeadlineFilter.thisMonth => 30,
    };
    if (days != null) {
      final now = DateTime.now();
      final lastDay = DateTime(now.year, now.month, now.day + days);
      query = query.lte(column('deadline'), lastDay.millisecondsSinceEpoch);
    }

    final rows = await query
        .order(column('createdAt'), ascending: false)
        .range(offset, offset + limit - 1);
    return [for (final row in rows) _task(row)];

  });

  // one row by id, or notFound
  @override
  Future<Task> getById(String id) => guardSupabase(() => _fetch(id));

  /// loads the task, then fetches in parallel the public profile or the
  /// owner, and provider, your application, the application count and
  /// whether or not you reviewed. It then works out the bottom-bar state
  @override
  Future<TaskDetails> details({
    required String taskId,
    required String viewerId,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    final providerId = task.assignedProviderId;

    final results = await Future.wait<Object?>([
      _profiles({task.ownerId, ?providerId}),
      _myApplication(taskId, viewerId),
      _applicationCount(taskId),
      _hasReviewed(taskId, viewerId),
    ]);
    final profiles = results[0]! as Map<String, AppUser>;
    final mine = results[1] as TaskApplication?;
    final applicationCount = results[2]! as int;
    final hasReviewed = results[3]! as bool;

    final owner = profiles[task.ownerId];
    if (owner == null) throw RepositoryException.notFound('User');
    AppUser? assignedProvider;
    if (providerId != null) {
      assignedProvider = profiles[providerId];
      if (assignedProvider == null) throw RepositoryException.notFound('User');
    }

    return TaskDetails(
      task: task,
      owner: owner,
      assignedProvider: assignedProvider,
      applicationCount: applicationCount,
      myApplication: mine,
      hasReviewed: hasReviewed,
      viewerState: TaskDetails.resolveViewerState(
        task: task,
        viewerId: viewerId,
        myApplication: mine,
      ),
    );
  });

  // The user's own tasks, newest first
  @override
  Future<List<Task>> tasksOwnedBy(String userId) => guardSupabase(() async {
    final rows = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq(column('ownerId'), userId)
        .order(column('createdAt'), ascending: false);
    return [for (final row in rows) _task(row)];
  });

  /// tasks the provider applied to, was assigned, or received as a direct
  /// request. it excludes tasks they own
  @override
  Future<List<Task>> tasksInvolving(String providerId) =>
      guardSupabase(() async {
        final applied = await client
            .from(SupabaseTables.applications)
            .select(column('taskId'))
            .eq(column('applicantId'), providerId);
        final appliedIds = [
          for (final row in applied) row[column('taskId')] as String,
        ];

        final conditions = [
          '${column('assignedProviderId')}.eq.${_quoted(providerId)}',
          '${column('directRequestToId')}.eq.${_quoted(providerId)}',
          if (appliedIds.isNotEmpty)
            'id.in.(${appliedIds.map(_quoted).join(',')})',
        ];
        final rows = await client
            .from(SupabaseTables.tasks)
            .select()
            .neq(column('ownerId'), providerId)
            .or(conditions.join(','))
            .order(column('createdAt'), ascending: false);
        return [for (final row in rows) _task(row)];
      });


  /// validates, checks the direct-request target (not yourself, hireable,
  /// not blocked), then inserts. The id is left out so the database 
  /// creates it. It notifies the provider on a direct request
  @override
  Future<Task> createTask({
    required String ownerId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
    String? directRequestToId,
  }) => guardSupabase(() async {
    _validateContent(
      title: title,
      description: description,
      budget: budget,
      deadline: deadline,
      mode: mode,
      city: city,
    );

    if (directRequestToId != null) {
      if (directRequestToId == ownerId) {
        throw RepositoryException.invalidInput('You cannot hire yourself.');
      }
      final profiles = await _profiles({directRequestToId});
      final provider = profiles[directRequestToId];
      if (provider == null) throw RepositoryException.notFound('User');
      if (!provider.canBeHired) {
        throw RepositoryException.invalidState('This user offers no skills.');
      }
      if ((await _blockedWith(ownerId)).contains(directRequestToId)) {
        throw RepositoryException.notAllowed('This user is blocked.');
      }
    }

    final task = Task(
      id: '', // The database generates the id.
      ownerId: ownerId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      budget: budget,
      deadline: _dateOnly(deadline),
      mode: mode,
      city: _cleanCity(city),
      createdAt: DateTime.now(),
      directRequestToId: directRequestToId,
    );
    final row = await client
        .from(SupabaseTables.tasks)
        .insert(toRow('', task.toMap())..remove('id'))
        .select()
        .single();
    final saved = _task(row);
    if (directRequestToId != null) {
      await _notify(
        userId: directRequestToId,
        type: NotificationType.directRequest,
        task: saved,
        actorName: await _nameOf(ownerId),
      );
    }
    return saved;
  });

  /// only the owner can edit, and only while the task is open. It 
  /// re-validates and saves
  @override
  Future<Task> updateTask({
    required String taskId,
    required String actorId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    if (task.ownerId != actorId) {
      throw RepositoryException.notAllowed('Only the owner can edit a task.');
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('Only open tasks can be edited.');
    }
    _validateContent(
      title: title,
      description: description,
      budget: budget,
      deadline: deadline,
      mode: mode,
      city: city,
    );
    return _saveIfUnchanged(task, {
      column('title'): title.trim(),
      column('description'): description.trim(),
      column('category'): category.name,
      column('budget'): budget,
      column('deadline'): _dateOnly(deadline).millisecondsSinceEpoch,
      column('mode'): mode.name,
      column('city'): _cleanCity(city),
    });
  });

  /// The owner can cancel an open or assigned task, and then the assigned
  /// provider can cancel an assigned one. A reason of at least 3 characters
  /// is needed once assigned. The other side is notified
  @override
  Future<Task> cancelTask({
    required String taskId,
    required String actorId,
    String? reason,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    final isOwner = actorId == task.ownerId;
    final isAssignedProvider = actorId == task.assignedProviderId;
    if (!isOwner && !isAssignedProvider) {
      throw RepositoryException.notAllowed('You are not part of this task.');
    }

    final cleanReason = reason?.trim();
    switch (task.status) {
      case TaskStatus.open:
        if (!isOwner) {
          throw RepositoryException.notAllowed(
            'Only the owner can close an open task.',
          );
        }
      case TaskStatus.assigned:
        if (cleanReason == null || cleanReason.length < 3) {
          throw RepositoryException.invalidInput('A reason is required.');
        }
      case TaskStatus.completed:
      case TaskStatus.cancelled:
        throw RepositoryException.invalidState(
          'A completed or cancelled task cannot be cancelled.',
        );
    }

    final saved = await _saveIfUnchanged(task, {
      column('status'): TaskStatus.cancelled.name,
      if (cleanReason != null && cleanReason.isNotEmpty)
        column('cancelReason'): cleanReason,
    });

    final recipient = task.status == TaskStatus.assigned
        ? (isOwner ? task.assignedProviderId : task.ownerId)
        : task.directRequestToId;
    if (recipient != null) {
      await _notify(
        userId: recipient,
        type: NotificationType.taskCancelled,
        task: task,
        actorName: await _nameOf(actorId),
      );
    }
    return saved;
  });

  /// The assigned provider flags the work as done, once.
  /// It notifies the owner
  @override
  Future<Task> markCompleted({
    required String taskId,
    required String providerId,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    if (task.assignedProviderId != providerId) {
      throw RepositoryException.notAllowed(
        'Only the assigned provider can do this.',
      );
    }
    if (task.status != TaskStatus.assigned) {
      throw RepositoryException.invalidState('The task is not in progress.');
    }
    if (task.providerMarkedDone) {
      throw RepositoryException.invalidState('Already marked as completed.');
    }
    final saved = await _saveIfUnchanged(task, {
      column('providerMarkedDone'): true,
    });
    await _notify(
      userId: task.ownerId,
      type: NotificationType.taskMarkedDone,
      task: task,
      actorName: await _nameOf(providerId),
    );
    return saved;
  });

  /// the owner confirms, but only after the provider marked it done.
  /// The task becomes completed and both people get a review reminder
  @override
  Future<Task> confirmCompletion({
    required String taskId,
    required String clientId,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    if (task.ownerId != clientId) {
      throw RepositoryException.notAllowed('Only the owner can confirm.');
    }
    if (task.status != TaskStatus.assigned || !task.providerMarkedDone) {
      throw RepositoryException.invalidState(
        'The provider has not marked this task as done.',
      );
    }
    final saved = await _saveIfUnchanged(task, {
      column('status'): TaskStatus.completed.name,
    });

    final providerId = task.assignedProviderId!;
    await _notify(
      userId: clientId,
      type: NotificationType.reviewReminder,
      task: task,
      actorName: await _nameOf(providerId),
    );
    await _notify(
      userId: providerId,
      type: NotificationType.reviewReminder,
      task: task,
      actorName: await _nameOf(clientId),
    );
    return saved;
  });

  /// only the addressed provider, only while open. Accepting assings
  /// the task to them. Declining cancels it. The owner is notified
  /// either way
  @override
  Future<Task> respondToDirectRequest({
    required String taskId,
    required String providerId,
    required bool accept,
  }) => guardSupabase(() async {
    final task = await _fetch(taskId);
    if (task.directRequestToId != providerId) {
      throw RepositoryException.notAllowed(
        'This request is not addressed to you.',
      );
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This request is no longer open.');
    }
    final saved = await _saveIfUnchanged(
      task,
      accept
          ? {
              column('status'): TaskStatus.assigned.name,
              column('assignedProviderId'): providerId,
            }
          : {column('status'): TaskStatus.cancelled.name},
    );
    await _notify(
      userId: task.ownerId,
      type: accept
          ? NotificationType.directRequestAccepted
          : NotificationType.taskCancelled,
      task: task,
      actorName: await _nameOf(providerId),
    );
    return saved;
  });

  
  // helpers 
  Task _task(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return Task.fromMap(id, map);
  }

  Future<Task> _fetch(String id) async {
    final row = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) throw RepositoryException.notFound('Task');
    return _task(row);
  }

  /// updates only if the task is stil in the stat that was read,
  /// so two simultaneous actions can't overwrite eachother
  Future<Task> _saveIfUnchanged(
    Task before,
    Map<String, Object?> changes,
  ) async {
    final row = await client
        .from(SupabaseTables.tasks)
        .update(changes)
        .eq('id', before.id)
        .eq(column('status'), before.status.name)
        .eq(column('providerMarkedDone'), before.providerMarkedDone)
        .select()
        .maybeSingle();
    if (row == null) {
      throw RepositoryException.invalidState(
        'The task changed in the meantime. Reload it and try again.',
      );
    }
    return _task(row);
  }

  Future<String?> _nameOf(String userId) async {
    try {
      return (await _profiles({userId}))[userId]?.name;
    } on Exception {
      return null;
    }
  }

  /// inserts the notification and ignores failures, because the task
  /// change is already saved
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
      // The task change is already saved; do not fail the call.
    }
  }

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

  /// reads public_profiles, which has no phone or Telegram
  Future<Map<String, AppUser>> _profiles(Set<String> ids) async {
    final rows = await client
        .from(SupabaseTables.publicProfiles)
        .select()
        .inFilter('id', ids.toList());
    final users = <String, AppUser>{};
    for (final row in rows) {
      final (id, map) = fromRow(row);
      users[id] = AppUser.fromMap(id, {'phone': '', ...map});
    }
    return users;
  }

  Future<TaskApplication?> _myApplication(
    String taskId,
    String viewerId,
  ) async {
    final row = await client
        .from(SupabaseTables.applications)
        .select()
        .eq(column('taskId'), taskId)
        .eq(column('applicantId'), viewerId)
        .maybeSingle();
    if (row == null) return null;
    final (id, map) = fromRow(row);
    return TaskApplication.fromMap(id, map);
  }

  Future<int> _applicationCount(String taskId) async {
    final response = await client
        .from(SupabaseTables.applications)
        .select('id')
        .eq(column('taskId'), taskId)
        .count(CountOption.exact);
    return response.count;
  }

  Future<bool> _hasReviewed(String taskId, String authorId) async {
    final rows = await client
        .from(SupabaseTables.reviews)
        .select('id')
        .eq(column('taskId'), taskId)
        .eq(column('authorId'), authorId)
        .limit(1);
    return rows.isNotEmpty;
  }

  void _validateContent({
    required String title,
    required String description,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    required String? city,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 60) {
      throw RepositoryException.invalidInput(
        'Title must be 1 to 60 characters.',
      );
    }
    final cleanDescription = description.trim();
    if (cleanDescription.isEmpty || cleanDescription.length > 500) {
      throw RepositoryException.invalidInput(
        'Description must be 1 to 500 characters.',
      );
    }
    if (budget <= 0) {
      throw RepositoryException.invalidInput('Budget must be greater than 0.');
    }
    if (_dateOnly(deadline).isBefore(_dateOnly(DateTime.now()))) {
      throw RepositoryException.invalidInput(
        'The deadline cannot be in the past.',
      );
    }
    if (mode == WorkMode.inPerson && _cleanCity(city) == null) {
      throw RepositoryException.invalidInput('A city is required in person.');
    }
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  String? _cleanCity(String? city) {
    final trimmed = city?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Double-quoted value for PostgREST `or(...)` / `in.(...)` filters.
  String _quoted(String value) =>
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

  /// Search text with no wildcard or quote characters of its own.
  String _cleanSearchText(String query) =>
      query.replaceAll(RegExp(r'[\\"%*]'), '').trim();
}
