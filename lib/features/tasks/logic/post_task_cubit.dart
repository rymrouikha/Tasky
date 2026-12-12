import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum PostTaskStatus { editing, saving, failed, done }

/// Limits shared with the data layer (TaskRepository).
abstract final class TaskLimits {
  static const int maxTitle = 60;
  static const int maxDescription = 500;
  static const List<int> quickBudgets = [1000, 2000, 3000, 5000];
}

class PostTaskState {
  const PostTaskState({
    this.step = 0,
    this.category,
    this.title = '',
    this.description = '',
    this.mode = WorkMode.remote,
    this.city,
    this.budget,
    this.deadline,
    this.status = PostTaskStatus.editing,
    this.showErrors = false,
    this.saved,
  });

  factory PostTaskState.fromTask(Task task) => PostTaskState(
    category: task.category,
    title: task.title,
    description: task.description,
    mode: task.mode,
    city: task.city,
    budget: task.budget,
    deadline: task.deadline,
  );

  /// 0 = Description, 1 = Détails, 2 = Budget et délai.
  final int step;
  final TaskCategory? category;
  final String title;
  final String description;
  final WorkMode mode;
  final String? city;
  final int? budget;
  final DateTime? deadline;
  final PostTaskStatus status;

  /// True once "Continuer" was tapped on the current step with errors.
  final bool showErrors;

  /// The created or updated task, once [PostTaskStatus.done].
  final Task? saved;

  static const int lastStep = 2;

  bool get titleValid {
    final t = title.trim();
    return t.isNotEmpty && t.length <= TaskLimits.maxTitle;
  }

  bool get descriptionValid {
    final d = description.trim();
    return d.isNotEmpty && d.length <= TaskLimits.maxDescription;
  }

  bool get cityValid => mode == WorkMode.remote || (city?.isNotEmpty ?? false);
  bool get budgetValid => (budget ?? 0) > 0;

  bool deadlineValid(DateTime now) {
    final d = deadline;
    if (d == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    return !DateTime(d.year, d.month, d.day).isBefore(today);
  }

  bool stepValid(int s, DateTime now) => switch (s) {
    0 => category != null && titleValid,
    1 => descriptionValid && cityValid,
    _ => budgetValid && deadlineValid(now),
  };

  /// Something typed or picked differs from [other] (asks before leaving).
  bool differsFrom(PostTaskState other) =>
      category != other.category ||
      title.trim() != other.title.trim() ||
      description.trim() != other.description.trim() ||
      mode != other.mode ||
      city != other.city ||
      budget != other.budget ||
      deadline != other.deadline;

  PostTaskState copyWith({
    int? step,
    TaskCategory? category,
    String? title,
    String? description,
    WorkMode? mode,
    String? city,
    int? budget,
    bool clearBudget = false,
    DateTime? deadline,
    PostTaskStatus? status,
    bool? showErrors,
    Task? saved,
  }) {
    return PostTaskState(
      step: step ?? this.step,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      mode: mode ?? this.mode,
      city: city ?? this.city,
      budget: clearBudget ? null : (budget ?? this.budget),
      deadline: deadline ?? this.deadline,
      status: status ?? PostTaskStatus.editing,
      showErrors: showErrors ?? this.showErrors,
      saved: saved ?? this.saved,
    );
  }
}

/// T3 "Publier une tâche": a new task, a direct request to [hire], or the
/// edit of [editing] (an open task).
class PostTaskCubit extends Cubit<PostTaskState> {
  PostTaskCubit(
    this._tasks, {
    required this.ownerId,
    this.hire,
    this.editing,
    this.initialCategory,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       original = editing == null
           ? PostTaskState(category: initialCategory)
           : PostTaskState.fromTask(editing),
       super(
         editing == null
             ? PostTaskState(category: initialCategory)
             : PostTaskState.fromTask(editing),
       );

  final TaskRepository _tasks;
  final String ownerId;

  /// Direct request: the task goes to this provider only.
  final AppUser? hire;

  /// Edit mode: the open task being changed.
  final Task? editing;

  /// H1 category tile: Step 1 opens with this category already chosen.
  final TaskCategory? initialCategory;

  final DateTime Function() _clock;

  /// The values when the screen opened.
  final PostTaskState original;

  bool get isEditing => editing != null;
  bool get hasChanges => state.differsFrom(original);
  DateTime get now => _clock();

  void categoryChanged(TaskCategory c) => emit(state.copyWith(category: c));
  void titleChanged(String v) => emit(state.copyWith(title: v));
  void descriptionChanged(String v) => emit(state.copyWith(description: v));
  void modeChanged(WorkMode m) => emit(state.copyWith(mode: m));
  void cityChanged(String c) => emit(state.copyWith(city: c));
  void deadlineChanged(DateTime d) => emit(state.copyWith(deadline: d));

  void budgetChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    emit(
      digits.isEmpty
          ? state.copyWith(clearBudget: true)
          : state.copyWith(budget: int.parse(digits)),
    );
  }

  /// "Continuer": next step if this one is complete, else show its errors.
  void next() {
    if (!state.stepValid(state.step, now)) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    if (state.step < PostTaskState.lastStep) {
      emit(state.copyWith(step: state.step + 1, showErrors: false));
    } else {
      submit();
    }
  }

  /// Back to an earlier step (step bar, summary pencils, back button).
  void goTo(int step) {
    if (step < 0 || step > state.step) return;
    emit(state.copyWith(step: step, showErrors: false));
  }

  /// Jumps to any step. Used when a saved draft is restored.
  void setStep(int step) {
    if (step < 0 || step > PostTaskState.lastStep) return;
    emit(state.copyWith(step: step, showErrors: false));
  }

  /// Replaces the whole form with a draft loaded from sqflite.
  void restore(PostTaskState draft) => emit(draft);

  Future<ReturnResult> submit() async {
    final s = state;
    final firstInvalid = [
      for (var i = 0; i <= PostTaskState.lastStep; i++)
        if (!s.stepValid(i, now)) i,
    ];
    if (firstInvalid.isNotEmpty) {
      emit(s.copyWith(step: firstInvalid.first, showErrors: true));
      return const ReturnResult.failure('Invalid form.');
    }
    emit(s.copyWith(status: PostTaskStatus.saving));
    final city = s.mode == WorkMode.inPerson ? s.city : null;
    try {
      final Task saved;
      if (editing != null) {
        saved = await _tasks.updateTask(
          taskId: editing!.id,
          actorId: ownerId,
          title: s.title.trim(),
          description: s.description.trim(),
          category: s.category!,
          budget: s.budget!,
          deadline: s.deadline!,
          mode: s.mode,
          city: city,
        );
      } else {
        saved = await _tasks.createTask(
          ownerId: ownerId,
          title: s.title.trim(),
          description: s.description.trim(),
          category: s.category!,
          budget: s.budget!,
          deadline: s.deadline!,
          mode: s.mode,
          city: city,
          directRequestToId: hire?.id,
        );
      }
      emit(state.copyWith(status: PostTaskStatus.done, saved: saved));
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(status: PostTaskStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }
}
