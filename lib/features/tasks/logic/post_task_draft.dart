import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/logic/post_task_cubit.dart';

/// The T3 form as a plain map for the sqflite `drafts` table.
Map<String, Object?> postTaskDraftMap(PostTaskState state) => {
  'step': state.step,
  'category': state.category?.name,
  'title': state.title,
  'description': state.description,
  'mode': state.mode.name,
  'city': state.city,
  'budget': state.budget,
  'deadline': state.deadline?.millisecondsSinceEpoch,
};

/// The inverse of [postTaskDraftMap]. Unknown enum names are ignored, so a
/// draft written by an older build can still be restored.
PostTaskState? postTaskStateFromDraft(Map<String, Object?>? draft) {
  if (draft == null) return null;

  TaskCategory? category;
  final rawCategory = draft['category'];
  for (final value in TaskCategory.values) {
    if (value.name == rawCategory) category = value;
  }

  var mode = WorkMode.remote;
  final rawMode = draft['mode'];
  for (final value in WorkMode.values) {
    if (value.name == rawMode) mode = value;
  }

  final budget = draft['budget'];
  final deadline = draft['deadline'];
  final step = draft['step'];

  return PostTaskState(
    step: step is num ? step.toInt() : 0,
    category: category,
    title: draft['title'] as String? ?? '',
    description: draft['description'] as String? ?? '',
    mode: mode,
    city: draft['city'] as String?,
    budget: budget is num ? budget.toInt() : null,
    deadline: deadline is num
        ? DateTime.fromMillisecondsSinceEpoch(deadline.toInt())
        : null,
  );
}
