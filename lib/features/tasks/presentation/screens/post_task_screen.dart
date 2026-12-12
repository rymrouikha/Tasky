import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/utils/validators.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/logic/post_task_cubit.dart';
import 'package:tasky/features/tasks/logic/post_task_draft.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// T3 "Publier une tâche" in 3 steps (Description, Détails, Budget et délai).
///
/// - `PostTaskScreen()`: a public task.
/// - `PostTaskScreen(hire: user)`: a direct request to one provider (P2
///   "Engager", T1 "Engager à nouveau").
/// - `PostTaskScreen(editing: task)`: edits an open task (T1 "Modifier");
///   pops with `true` once saved.
///
/// A new task or request opens its T1 when published.
class PostTaskScreen extends StatelessWidget {
  const PostTaskScreen({
    super.key,
    this.hire,
    this.editing,
    this.initialCategory,
  }) : assert(hire == null || editing == null),
       assert(initialCategory == null || editing == null);

  final AppUser? hire;
  final Task? editing;

  /// H1 category tile: preselects the category on step 1.
  final TaskCategory? initialCategory;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) => PostTaskCubit(
        repos.tasks,
        ownerId: repos.auth.currentUser!.id,
        hire: hire,
        editing: editing,
        initialCategory: initialCategory,
      ),
      child: const _PostTaskView(),
    );
  }
}

class _PostTaskView extends StatefulWidget {
  const _PostTaskView();

  @override
  State<_PostTaskView> createState() => _PostTaskViewState();
}

class _PostTaskViewState extends State<_PostTaskView> {
  late final PostTaskState _initial = context.read<PostTaskCubit>().original;
  late final _title = TextEditingController(text: _initial.title);
  late final _description = TextEditingController(text: _initial.description);
  late final _city = TextEditingController(text: _initial.city ?? '');
  late final _budget = TextEditingController(
    text: _initial.budget?.toString() ?? '',
  );
  final _deadline = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Timer? _draftTimer;
  bool _draftRestored = false;
  bool _done = false;
  AppDatabase? _db;
  String? _draftKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cubit = context.read<PostTaskCubit>();
    final d = cubit.state.deadline;
    if (d != null) _deadline.text = AppFormat.of(context).date(d);

    _db ??= getIt<AppRepositories>().db;
    _draftKey ??= _keyFor(cubit);
    if (!_draftRestored) {
      _draftRestored = true;
      _restoreDraft();
    }
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    for (final c in [_title, _description, _city, _budget, _deadline]) {
      c.dispose();
    }
    super.dispose();
  }

  String _keyFor(PostTaskCubit cubit) {
    if (cubit.editing != null) return 'post_task/edit/${cubit.editing!.id}';
    if (cubit.hire != null) return 'post_task/direct/${cubit.hire!.id}';
    return 'post_task/new';
  }

  /// Loads the draft saved by a previous visit, then fills the cubit and the
  /// text controllers. A missing database (desktop/web) is a no-op.
  Future<void> _restoreDraft() async {
    final db = _db;
    final key = _draftKey;
    if (db == null || key == null) return;
    final draft = await db.getDraft(key);
    final restored = postTaskStateFromDraft(draft);
    if (!mounted || restored == null) return;

    context.read<PostTaskCubit>().restore(restored);
    _title.text = restored.title;
    _description.text = restored.description;
    _city.text = restored.city ?? '';
    _budget.text = restored.budget?.toString() ?? '';
    final deadline = restored.deadline;
    _deadline.text = deadline == null
        ? ''
        : AppFormat.of(context).date(deadline);

    AppSnackBar.show(
      context,
      AppLocalizations.of(context).postTaskDraftRestored,
    );
  }

  /// Writes the current form to sqflite after a short pause, so typing does
  /// not trigger one write per character.
  void _scheduleDraftSave() {
    final db = _db;
    final key = _draftKey;
    if (db == null || key == null || _done) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || _done) return;
      final state = context.read<PostTaskCubit>().state;
      db.putDraft(key, postTaskDraftMap(state));
    });
  }

  Future<void> _deleteDraft() async {
    final db = _db;
    final key = _draftKey;
    if (db == null || key == null) return;
    await db.deleteDraft(key);
  }

  Future<void> _pickCity() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PostTaskCubit>();
    final city = await AppBottomSheet.pickOne<String>(
      context,
      title: l10n.postTaskCity,
      options: kLaunchCities,
      labelOf: (c) => c,
      selected: cubit.state.city,
      icon: Icons.location_on_outlined,
    );
    if (city == null) return;
    _city.text = city;
    cubit.cityChanged(city);
    _scheduleDraftSave();
  }

  Future<void> _useLocation() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PostTaskCubit>();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) _locationMessage(l10n.postTaskLocationUnavailable);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) _locationMessage(l10n.postTaskLocationDenied);
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      final city = nearestLaunchCity(position.latitude, position.longitude);
      _city.text = city;
      cubit.cityChanged(city);
      _scheduleDraftSave();
    } on Exception {
      if (mounted) _locationMessage(l10n.postTaskLocationUnavailable);
    }
  }

  void _locationMessage(String message) =>
      AppSnackBar.show(context, message, isError: true);

  Future<void> _pickDeadline() async {
    final cubit = context.read<PostTaskCubit>();
    final fmt = AppFormat.of(context);
    final now = cubit.now;
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.deadline ?? today.add(const Duration(days: 3)),
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    _deadline.text = fmt.date(picked);
    cubit.deadlineChanged(picked);
    _scheduleDraftSave();
  }

  void _setBudget(int amount) {
    _budget.text = amount.toString();
    context.read<PostTaskCubit>().budgetChanged(_budget.text);
    _scheduleDraftSave();
  }

  /// Back button: previous step, or confirm before losing the draft.
  Future<void> _onBack() async {
    final cubit = context.read<PostTaskCubit>();
    final navigator = Navigator.of(context);
    if (cubit.state.step > 0) {
      cubit.goTo(cubit.state.step - 1);
      _scheduleDraftSave();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final discard = await AppConfirmDialog.show(
      context,
      title: cubit.isEditing
          ? l10n.profileEditDiscardTitle
          : l10n.postTaskDiscardTitle,
      message: l10n.postTaskDiscardMessage,
      confirmLabel: l10n.postTaskDiscardConfirm,
      cancelLabel: l10n.postTaskDiscardCancel,
    );
    if (discard ?? false) {
      await _deleteDraft();
      navigator.pop();
    }
  }

  void _onState(BuildContext context, PostTaskState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PostTaskCubit>();
    switch (state.status) {
      case PostTaskStatus.done:
        _done = true;
        unawaited(_deleteDraft());
        final saved = state.saved!;
        if (cubit.isEditing) {
          AppSnackBar.show(context, l10n.postTaskSaved);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(this.context).pop(true);
          });
        } else {
          AppSnackBar.show(
            context,
            cubit.hire == null ? l10n.postTaskPublished : l10n.postTaskSent,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(this.context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => buildTaskDetailsScreen(saved.id),
              ),
            );
          });
        }
      case PostTaskStatus.failed:
        AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
      case PostTaskStatus.editing:
      case PostTaskStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<PostTaskCubit, PostTaskState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: _onState,
      builder: (context, state) {
        final cubit = context.read<PostTaskCubit>();
        final hire = cubit.hire;
        final stepLabel = l10n.postTaskStepOf(state.step + 1, 3);
        final done = state.status == PostTaskStatus.done;
        final canLeave = done || (state.step == 0 && !cubit.hasChanges);

        final String finalLabel = cubit.isEditing
            ? l10n.postTaskSave
            : hire != null
            ? l10n.postTaskSendRequest
            : l10n.postTaskPublish;

        return PopScope(
          canPop: canLeave,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBack();
          },
          child: Scaffold(
            appBar: AppAppBar(
              title: cubit.isEditing
                  ? l10n.postTaskEditTitle
                  : l10n.postTaskTitle,
              subtitle: hire != null
                  ? l10n.postTaskDirectSubtitle(stepLabel)
                  : stepLabel,
              bottom: PreferredSize(
                // AppStepProgress: 12 + 16 (labels) + 12 + 4 (line) + 12.
                preferredSize: const Size.fromHeight(56),
                child: AppStepProgress(
                  steps: [
                    l10n.postTaskStepDescription,
                    l10n.postTaskStepDetails,
                    l10n.postTaskStepBudget,
                  ],
                  currentStep: state.step,
                  onStepTap: (step) {
                    cubit.goTo(step);
                    _scheduleDraftSave();
                  },
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              // Only the fields of the current step are on screen, so
              // validate() checks just that step.
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: switch (state.step) {
                  0 => _stepDescription(context, state, hire),
                  1 => _stepDetails(context, state),
                  _ => _stepBudget(context, state),
                },
              ),
            ),
            bottomNavigationBar: AppBottomActionBar(
              child: AppButton(
                label: state.step < PostTaskState.lastStep
                    ? l10n.postTaskContinue
                    : finalLabel,
                onPressed: state.status == PostTaskStatus.saving
                    ? null
                    : () {
                        // Text errors come from the Form; the cubit also
                        // checks the category, city and date, and moves on.
                        _formKey.currentState!.validate();
                        cubit.next();
                        _scheduleDraftSave();
                      },
              ),
            ),
          ),
        );
      },
    );
  }

  // ---- Step 1: category and title ----------------------------------------

  Widget _stepDescription(
    BuildContext context,
    PostTaskState state,
    AppUser? hire,
  ) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PostTaskCubit>();
    final errors = state.showErrors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hire != null) ...[
          _HiredProviderCard(user: hire),
          const SizedBox(height: AppDimensions.spacingS),
          Text(l10n.postTaskDirectHint, style: AppTextStyles.captionM),
          const SizedBox(height: AppDimensions.spacingXL),
        ],
        _StepHeading(
          title: l10n.postTaskStep1Title,
          subtitle: l10n.postTaskStep1Subtitle,
        ),
        const SizedBox(height: AppDimensions.spacingXL),
        _FieldLabel(l10n.postTaskCategory),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: AppDimensions.spacingS,
            crossAxisSpacing: AppDimensions.spacingS,
            mainAxisExtent: 88,
          ),
          children: [
            for (final c in TaskCategory.values)
              AppCategoryTile(
                icon: c.icon,
                label: c.label(l10n),
                style: AppCategoryTileStyle.picker,
                selected: state.category == c,
                onTap: () {
                  cubit.categoryChanged(c);
                  _scheduleDraftSave();
                },
              ),
          ],
        ),
        if (errors && state.category == null)
          _ErrorText(l10n.postTaskCategoryRequired),
        const SizedBox(height: AppDimensions.spacingXL),
        AppTextField(
          label: l10n.postTaskTaskTitle,
          required: true,
          hint: l10n.postTaskTaskTitleHint,
          helperText: l10n.postTaskTaskTitleHelper,
          controller: _title,
          maxLength: TaskLimits.maxTitle,
          showCounter: true,
          validator: Validators.required(l10n.postTaskTaskTitleRequired),
          errorText: errors && !state.titleValid
              ? l10n.postTaskTaskTitleRequired
              : null,
          onChanged: (value) {
            cubit.titleChanged(value);
            _scheduleDraftSave();
          },
        ),
      ],
    );
  }

  // ---- Step 2: description, mode, city ----------------------------------

  Widget _stepDetails(BuildContext context, PostTaskState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<PostTaskCubit>();
    final errors = state.showErrors;
    final inPerson = state.mode == WorkMode.inPerson;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepHeading(title: l10n.postTaskStep2Title),
        const SizedBox(height: AppDimensions.spacingXL),
        AppTextField(
          label: l10n.postTaskDescription,
          required: true,
          hint: l10n.postTaskDescriptionHint,
          controller: _description,
          maxLines: 4,
          maxLength: TaskLimits.maxDescription,
          showCounter: true,
          validator: Validators.required(l10n.postTaskDescriptionRequired),
          errorText: errors && !state.descriptionValid
              ? l10n.postTaskDescriptionRequired
              : null,
          onChanged: (value) {
            cubit.descriptionChanged(value);
            _scheduleDraftSave();
          },
        ),
        const SizedBox(height: AppDimensions.spacingL),
        _FieldLabel(l10n.postTaskMode),
        AppSegmentedControl(
          segments: [l10n.homeRemote, l10n.homeInPerson],
          selectedIndex: inPerson ? 1 : 0,
          onChanged: (i) {
            cubit.modeChanged(i == 0 ? WorkMode.remote : WorkMode.inPerson);
            _scheduleDraftSave();
          },
        ),
        if (inPerson) ...[
          const SizedBox(height: AppDimensions.spacingL),
          AppTextField(
            label: l10n.postTaskCity,
            required: true,
            hint: l10n.postTaskCityHint,
            controller: _city,
            readOnly: true,
            leadingIcon: Icons.location_on_rounded,
            trailingIcon: Icons.keyboard_arrow_down_rounded,
            errorText: errors && !state.cityValid
                ? l10n.postTaskCityRequired
                : null,
            onTap: _pickCity,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppTextButton(
              label: l10n.postTaskUseLocation,
              onPressed: _useLocation,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingL),
          AppSafetyBanner(
            title: l10n.taskDetailsSafetyTitle,
            message: l10n.taskDetailsSafetyMessage,
          ),
        ],
      ],
    );
  }

  // ---- Step 3: budget, deadline, summary ----------------------------------

  Widget _stepBudget(BuildContext context, PostTaskState state) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final cubit = context.read<PostTaskCubit>();
    final errors = state.showErrors;
    final deadline = state.deadline;
    final now = cubit.now;
    final daysLeft = deadline == null
        ? null
        : DateTime(
            deadline.year,
            deadline.month,
            deadline.day,
          ).difference(DateTime(now.year, now.month, now.day)).inDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepHeading(title: l10n.postTaskStep3Title),
        const SizedBox(height: AppDimensions.spacingXL),
        AppTextField(
          label: l10n.postTaskBudget,
          required: true,
          hint: l10n.postTaskBudgetHint,
          controller: _budget,
          suffixText: 'DZD',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(7),
          ],
          validator: Validators.positiveNumber(l10n.postTaskBudgetRequired),
          errorText: errors && !state.budgetValid
              ? l10n.postTaskBudgetRequired
              : null,
          onChanged: (value) {
            cubit.budgetChanged(value);
            _scheduleDraftSave();
          },
        ),
        const SizedBox(height: AppDimensions.spacingM),
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            for (final amount in TaskLimits.quickBudgets)
              AppChoiceChip(
                label: fmt.number(amount),
                selected: state.budget == amount,
                onSelected: (_) => _setBudget(amount),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppTextField(
          label: l10n.postTaskDeadline,
          required: true,
          hint: l10n.postTaskDeadlineHint,
          controller: _deadline,
          readOnly: true,
          leadingIcon: Icons.calendar_today_outlined,
          trailingIcon: Icons.keyboard_arrow_down_rounded,
          helperText: daysLeft == null
              ? null
              : l10n.postTaskDeadlineHelper(fmt.daysLeft(daysLeft)),
          errorText: errors && !state.deadlineValid(now)
              ? l10n.postTaskDeadlineRequired
              : null,
          onTap: _pickDeadline,
        ),
        const SizedBox(height: AppDimensions.spacingXL),
        Text(l10n.postTaskSummary, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingM),
        _Summary(state: state, onEdit: cubit.goTo),
      ],
    );
  }
}

class _StepHeading extends StatelessWidget {
  const _StepHeading({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppDimensions.spacingXS),
          Text(
            subtitle!,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
        ],
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      child: Text('$text *', style: AppTextStyles.label),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.spacingS),
      child: Text(
        text,
        style: AppTextStyles.captionM.copyWith(color: AppColors.primary700),
      ),
    );
  }
}

/// Figma "Prestataire sélectionné" (direct request).
class _HiredProviderCard extends StatelessWidget {
  const _HiredProviderCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.postTaskSelectedProvider, style: AppTextStyles.labelS),
          const SizedBox(height: AppDimensions.spacingM),
          Row(
            children: [
              AppAvatar(
                initials: user.initials,
                image: avatarImage(user.avatarAsset),
                size: 56,
                bordered: true,
              ),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: AppTextStyles.titleM),
                    Text(
                      l10n.profileCityCountry(user.city),
                      style: AppTextStyles.captionM,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma "Récapitulatif": category and title, then mode, city and the start
/// of the description; each pencil goes back to its step.
class _Summary extends StatelessWidget {
  const _Summary({required this.state, required this.onEdit});

  final PostTaskState state;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = state.mode == WorkMode.remote
        ? l10n.homeRemote
        : [l10n.homeInPerson, ?state.city].join(' · ');

    Widget row(int step, List<Widget> lines) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: lines,
          ),
        ),
        IconButton(
          tooltip: l10n.postTaskEditStep,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.edit_rounded, color: AppColors.primary700),
          onPressed: () => onEdit(step),
        ),
      ],
    );

    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(0, [
            if (state.category != null)
              Text(
                state.category!.label(l10n),
                style: AppTextStyles.captionM.copyWith(
                  color: AppColors.accent700,
                ),
              ),
            Text(state.title.trim(), style: AppTextStyles.label),
          ]),
          const SizedBox(height: AppDimensions.spacingS),
          row(1, [
            Text(place, style: AppTextStyles.label),
            Text(
              state.description.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionM,
            ),
          ]),
        ],
      ),
    );
  }
}
