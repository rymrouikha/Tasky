import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/tasks/logic/task_details_cubit.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/rate_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Opens another screen from T1 with the loaded task.
typedef TaskDetailsAction = void Function(BuildContext context, TaskDetails d);

/// T1 "Détails de la mission". The bottom bar follows
/// [TaskDetails.viewerState] (11 cases, worked out by the data layer).
///
/// Actions handled here: mark as completed, confirm completion, cancel or
/// close, accept or decline a direct request. Edit and hire again open T3,
/// rate opens T7.
///
/// The actions that open other features are callbacks supplied by
/// `buildTaskDetailsScreen`: apply (T2), applications (T4), chat (M2),
/// contact links (M3) and report (S1). While one is null, its button shows
/// "Bientôt disponible".
class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({
    super.key,
    required this.taskId,
    this.onApply,
    this.onViewApplications,
    this.onOpenChat,
    this.onContact,
    this.onReport,
    this.onEdit,
    this.onRate,
    this.onHireAgain,
  });

  final String taskId;
  final TaskDetailsAction? onApply;
  final TaskDetailsAction? onViewApplications;
  final TaskDetailsAction? onOpenChat;
  final TaskDetailsAction? onContact;
  final TaskDetailsAction? onReport;
  final TaskDetailsAction? onEdit;
  final TaskDetailsAction? onRate;
  final TaskDetailsAction? onHireAgain;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) => TaskDetailsCubit(
        repos,
        taskId: taskId,
        viewerId: repos.auth.currentUser!.id,
      )..load(),
      child: _TaskDetailsView(screen: this),
    );
  }
}

enum _MenuAction { edit, close, cancel, report }

class _TaskDetailsView extends StatelessWidget {
  const _TaskDetailsView({required this.screen});

  final TaskDetailsScreen screen;

  /// Runs [action] when wired, then reloads (the task may have changed).
  /// Runs [action] when wired; otherwise opens [fallback] (T3, T7) and
  /// reloads when coming back, or says "Bientôt disponible".
  Future<void> _open(
    BuildContext context,
    TaskDetailsAction? action,
    TaskDetails details, {
    Widget Function()? fallback,
  }) async {
    if (action != null) {
      action(context, details);
      return;
    }
    if (fallback == null) {
      AppSnackBar.show(context, AppLocalizations.of(context).commonComingSoon);
      return;
    }
    final cubit = context.read<TaskDetailsCubit>();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => fallback()));
    await cubit.load();
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ok = await AppConfirmDialog.show(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: l10n.taskDetailsBack,
    );
    return ok ?? false;
  }

  Future<void> _markDone(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    if (await _confirm(
      context,
      title: l10n.taskDetailsMarkDoneTitle,
      message: l10n.taskDetailsMarkDoneMessage,
      confirmLabel: l10n.taskDetailsMarkDone,
    )) {
      await cubit.markCompleted();
    }
  }

  Future<void> _confirmDone(BuildContext context, TaskDetailsData data) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    if (await _confirm(
      context,
      title: l10n.taskDetailsConfirmDoneTitle,
      message: l10n.taskDetailsConfirmDoneMessage(data.otherParty?.name ?? ''),
      confirmLabel: l10n.taskDetailsConfirmDone,
    )) {
      await cubit.confirmCompletion();
    }
  }

  Future<void> _close(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    if (await _confirm(
      context,
      title: l10n.taskDetailsCloseTitle,
      message: l10n.taskDetailsCloseMessage,
      confirmLabel: l10n.taskDetailsClose,
    )) {
      await cubit.cancel();
    }
  }

  /// An assigned task needs a reason, asked in a sheet.
  Future<void> _cancelAssigned(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    final reason = await AppBottomSheet.show<String>(
      context,
      title: l10n.taskDetailsCancelTitle,
      builder: (sheetContext) =>
          _CancelReasonForm(onSubmit: (r) => Navigator.of(sheetContext).pop(r)),
    );
    if (reason != null) await cubit.cancel(reason: reason);
  }

  Future<void> _respond(BuildContext context, {required bool accept}) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    if (!accept &&
        !await _confirm(
          context,
          title: l10n.taskDetailsDeclineTitle,
          message: l10n.taskDetailsDeclineMessage,
          confirmLabel: l10n.taskDetailsDecline,
        )) {
      return;
    }
    await cubit.respondToDirectRequest(accept: accept);
  }

  Future<void> _withdraw(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TaskDetailsCubit>();
    if (await _confirm(
      context,
      title: l10n.taskDetailsWithdrawTitle,
      message: l10n.taskDetailsWithdrawMessage,
      confirmLabel: l10n.taskDetailsWithdraw,
    )) {
      await cubit.withdrawApplication();
    }
  }

  String _actionMessage(AppLocalizations l10n, TaskAction action) =>
      switch (action) {
        TaskAction.markedDone => l10n.taskDetailsMarkedDone,
        TaskAction.confirmed => l10n.taskDetailsConfirmed,
        TaskAction.cancelled => l10n.taskDetailsCancelled,
        TaskAction.closed => l10n.taskDetailsClosed,
        TaskAction.directAccepted => l10n.taskDetailsAccepted,
        TaskAction.directDeclined => l10n.taskDetailsDeclined,
        TaskAction.withdrawn => l10n.taskDetailsWithdrawn,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<TaskDetailsCubit, TaskDetailsState>(
          listenWhen: (p, c) => c.actionCount > p.actionCount,
          listener: (context, state) => AppSnackBar.show(
            context,
            _actionMessage(l10n, state.lastAction!),
          ),
        ),
        BlocListener<TaskDetailsCubit, TaskDetailsState>(
          listenWhen: (p, c) => c.failureCount > p.failureCount,
          listener: (context, _) =>
              AppSnackBar.show(context, l10n.commonErrorMessage, isError: true),
        ),
      ],
      child: BlocBuilder<TaskDetailsCubit, TaskDetailsState>(
        builder: (context, state) {
          final data = state.data;
          return Scaffold(
            appBar: AppAppBar(
              title: l10n.taskDetailsTitle,
              subtitle: data == null
                  ? null
                  : l10n.taskDetailsReference(_reference(data.task)),
              actions: [if (data != null) _menu(context, data)],
            ),
            body: switch (data) {
              null when state.status == TaskDetailsStatus.failed =>
                AppErrorState(
                  title: l10n.commonErrorTitle,
                  message: l10n.commonErrorMessage,
                  retryLabel: l10n.commonRetry,
                  onRetry: context.read<TaskDetailsCubit>().load,
                ),
              null => const AppSkeletonList(count: 3),
              _ => _TaskBody(
                data: data,
                onOpenPerson: (user) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PublicProfileScreen(userId: user.id),
                  ),
                ),
                onApplications: data.viewerState.isOwner
                    ? () => _open(
                        context,
                        screen.onViewApplications,
                        data.details,
                      )
                    : null,
              ),
            },
            bottomNavigationBar: data == null
                ? null
                : _bottomBar(context, data, busy: state.busy),
          );
        },
      ),
    );
  }

  /// Short, readable reference: "Réf. #TSK-POSTER".
  static String _reference(Task task) {
    final id = task.id.replaceFirst(RegExp(r'^t_'), '').toUpperCase();
    return 'TSK-$id';
  }

  Widget _menu(BuildContext context, TaskDetailsData data) {
    final l10n = AppLocalizations.of(context);
    final state = data.viewerState;
    final items = [
      if (state == TaskViewerState.ownerOpen) ...[
        PopupMenuItem(
          value: _MenuAction.edit,
          child: Text(l10n.taskDetailsEdit),
        ),
        PopupMenuItem(
          value: _MenuAction.close,
          child: Text(l10n.taskDetailsClose),
        ),
      ],
      if (state == TaskViewerState.ownerAssigned ||
          state == TaskViewerState.providerAssigned)
        PopupMenuItem(
          value: _MenuAction.cancel,
          child: Text(l10n.taskDetailsCancel),
        ),
      if (!state.isOwner)
        PopupMenuItem(
          value: _MenuAction.report,
          child: Text(l10n.taskDetailsReport),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.profileMoreTooltip,
      icon: const Icon(Icons.more_vert_rounded),
      itemBuilder: (_) => items,
      onSelected: (action) => switch (action) {
        _MenuAction.edit => _open(
          context,
          screen.onEdit,
          data.details,
          fallback: () => PostTaskScreen(editing: data.task),
        ),
        _MenuAction.close => _close(context),
        _MenuAction.cancel => _cancelAssigned(context),
        _MenuAction.report => _open(context, screen.onReport, data.details),
      },
    );
  }

  Widget _bottomBar(
    BuildContext context,
    TaskDetailsData data, {
    required bool busy,
  }) {
    final l10n = AppLocalizations.of(context);
    final d = data.details;
    final other = data.otherParty;
    final otherFirstName = other == null
        ? ''
        : other.name.trim().split(RegExp(r'\s+')).first;

    VoidCallback? enabled(VoidCallback action) => busy ? null : action;
    AppButton primary(
      String label,
      VoidCallback? onPressed, {
      IconData? icon,
    }) => AppButton(label: label, icon: icon, onPressed: onPressed);
    Widget link(String label, VoidCallback onPressed) => AppTextButton(
      label: label,
      color: AppColors.ink600,
      onPressed: busy ? null : onPressed,
    );
    Widget rateOrReviewed() => d.hasReviewed
        ? primary(l10n.taskDetailsReviewed, null)
        : primary(
            l10n.taskDetailsRate(otherFirstName),
            enabled(
              () => _open(
                context,
                screen.onRate,
                d,
                fallback: () => RateScreen(taskId: d.task.id),
              ),
            ),
            icon: Icons.star_outline_rounded,
          );

    final (Widget child, Widget? secondary) = switch (data.viewerState) {
      TaskViewerState.ownerOpen => (
        primary(
          l10n.taskDetailsViewApplications(d.applicationCount),
          enabled(() => _open(context, screen.onViewApplications, d)),
        ),
        null,
      ),
      TaskViewerState.ownerAssigned => (
        primary(
          l10n.taskDetailsOpenChat,
          enabled(() => _open(context, screen.onOpenChat, d)),
        ),
        link(
          l10n.taskDetailsContact,
          () => _open(context, screen.onContact, d),
        ),
      ),
      TaskViewerState.ownerAwaitingConfirmation => (
        primary(
          l10n.taskDetailsConfirmDone,
          enabled(() => _confirmDone(context, data)),
        ),
        link(
          l10n.taskDetailsOpenChat,
          () => _open(context, screen.onOpenChat, d),
        ),
      ),
      TaskViewerState.ownerCompleted => (
        rateOrReviewed(),
        link(
          l10n.taskDetailsHireAgain,
          () => _open(
            context,
            screen.onHireAgain,
            d,
            fallback: other == null ? null : () => PostTaskScreen(hire: other),
          ),
        ),
      ),
      TaskViewerState.providerCanApply => (
        primary(
          l10n.taskDetailsApply,
          enabled(() => _open(context, screen.onApply, d)),
        ),
        null,
      ),
      TaskViewerState.providerApplied => (
        primary(l10n.taskDetailsApplied, null),
        link(l10n.taskDetailsWithdraw, () => _withdraw(context)),
      ),
      TaskViewerState.providerDirectRequest => (
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.taskDetailsDecline,
                variant: AppButtonVariant.secondary,
                onPressed: enabled(() => _respond(context, accept: false)),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(
              child: AppButton(
                label: l10n.taskDetailsAccept,
                onPressed: enabled(() => _respond(context, accept: true)),
              ),
            ),
          ],
        ),
        null,
      ),
      TaskViewerState.providerAssigned => (
        primary(
          l10n.taskDetailsMarkDone,
          enabled(() => _markDone(context)),
          icon: Icons.check_rounded,
        ),
        link(
          l10n.taskDetailsOpenChat,
          () => _open(context, screen.onOpenChat, d),
        ),
      ),
      TaskViewerState.providerAwaitingConfirmation => (
        primary(l10n.taskDetailsAwaitingConfirmation, null),
        null,
      ),
      TaskViewerState.providerCompleted => (rateOrReviewed(), null),
      TaskViewerState.unavailable => (
        primary(l10n.taskDetailsUnavailable, null),
        null,
      ),
    };

    return AppBottomActionBar(secondary: secondary, child: child);
  }
}

/// The scrolling content of T1 (Figma "Détails de la mission").
class _TaskBody extends StatefulWidget {
  const _TaskBody({
    required this.data,
    required this.onOpenPerson,
    required this.onApplications,
  });

  final TaskDetailsData data;
  final ValueChanged<AppUser> onOpenPerson;

  /// Owner only: opens the applications (T4).
  final VoidCallback? onApplications;

  @override
  State<_TaskBody> createState() => _TaskBodyState();
}

class _TaskBodyState extends State<_TaskBody> {
  bool _fullDescription = false;

  static const int _collapsedLines = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final data = widget.data;
    final task = data.task;
    final state = data.viewerState;
    final daysLeft = task.daysLeft(DateTime.now());
    final person = data.person;

    final (String placeValue, String? placeSub) = task.isRemote
        ? (l10n.homeRemote, task.city)
        : (task.city ?? l10n.homeInPerson, l10n.homeInPerson);

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppTag(
              label: task.category.label(l10n),
              style: AppTagStyle.info,
              icon: Icons.sell_outlined,
            ),
            AppTag(
              label: task.isRemote ? l10n.homeRemote : l10n.homeInPerson,
              style: AppTagStyle.info,
              icon: task.isRemote
                  ? Icons.desktop_windows_outlined
                  : Icons.location_on_outlined,
            ),
            AppStatusChip(
              status: task.status.toApp(),
              label: task.isWaitingForConfirmation
                  ? l10n.taskDetailsStatusWaiting
                  : task.status.label(l10n),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingM),
        Text(task.title, style: AppTextStyles.title),
        const SizedBox(height: AppDimensions.spacingL),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppInfoTile(
                  icon: Icons.payments_outlined,
                  label: l10n.taskDetailsBudget,
                  value: fmt.dzd(task.budget),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: AppInfoTile(
                  icon: Icons.calendar_today_outlined,
                  label: l10n.taskDetailsDeadline,
                  value: fmt.date(task.deadline),
                  subtitle: fmt.daysLeft(daysLeft),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: AppInfoTile(
                  icon: Icons.location_on_outlined,
                  label: l10n.taskDetailsPlace,
                  value: placeValue,
                  subtitle: placeSub,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXL),
        Text(l10n.taskDetailsDescription, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        LayoutBuilder(
          builder: (context, constraints) {
            final style = AppTextStyles.bodyM.copyWith(color: AppColors.ink600);
            final painter = TextPainter(
              text: TextSpan(text: task.description, style: style),
              maxLines: _collapsedLines,
              textDirection: Directionality.of(context),
            )..layout(maxWidth: constraints.maxWidth);
            final long = painter.didExceedMaxLines;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.description,
                  style: style,
                  maxLines: _fullDescription ? null : _collapsedLines,
                  overflow: _fullDescription
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                ),
                if (long)
                  AppTextButton(
                    label: _fullDescription
                        ? l10n.taskDetailsReadLess
                        : l10n.taskDetailsReadMore,
                    onPressed: () =>
                        setState(() => _fullDescription = !_fullDescription),
                  ),
              ],
            );
          },
        ),
        if (task.cancelReason != null &&
            task.status == TaskStatus.cancelled) ...[
          const SizedBox(height: AppDimensions.spacingM),
          AppSafetyBanner(
            icon: Icons.info_outline_rounded,
            title: l10n.taskDetailsCancelReasonTitle,
            message: task.cancelReason!,
          ),
        ],
        if (person != null) ...[
          const SizedBox(height: AppDimensions.spacingXL),
          _PersonCard(
            user: person,
            label: state.isOwner
                ? l10n.taskDetailsAssignedProvider
                : l10n.taskDetailsClient,
            stats: data.personStats,
            ownerTaskCount: state.isOwner ? null : data.ownerTaskCount,
            onTap: () => widget.onOpenPerson(person),
          ),
        ],
        if (state.isOwner ||
            state == TaskViewerState.providerCanApply ||
            state == TaskViewerState.providerApplied) ...[
          const SizedBox(height: AppDimensions.spacingM),
          AppActionTile(
            icon: Icons.group_outlined,
            title: l10n.homeApplicationsReceived(data.details.applicationCount),
            onTap: widget.onApplications,
          ),
        ],
        if (!task.isRemote &&
            (state == TaskViewerState.ownerAssigned ||
                state == TaskViewerState.providerAssigned ||
                state == TaskViewerState.providerDirectRequest ||
                state == TaskViewerState.providerCanApply)) ...[
          const SizedBox(height: AppDimensions.spacingM),
          AppSafetyBanner(
            title: l10n.taskDetailsSafetyTitle,
            message: l10n.taskDetailsSafetyMessage,
          ),
        ],
      ],
    );
  }
}

/// "Client" / "Prestataire assigné" card: avatar, name, tick, city and
/// numbers, badges. Opens the public profile.
class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.user,
    required this.label,
    required this.stats,
    required this.ownerTaskCount,
    required this.onTap,
  });

  final AppUser user;
  final String label;
  final UserStats stats;

  /// For the client card ("12 missions publiées"); null for a provider.
  final int? ownerTaskCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final rating = ownerTaskCount == null
        ? stats.providerRating
        : stats.clientRating;
    final numbers = ownerTaskCount == null
        ? l10n.taskDetailsTasksDone(stats.tasksCompletedAsProvider)
        : l10n.taskDetailsTasksPosted(ownerTaskCount!);

    return AppCard(
      radius: AppDimensions.radiusL,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.captionM),
          const SizedBox(height: AppDimensions.spacingS),
          Row(
            children: [
              AppAvatar(
                initials: user.initials,
                image: avatarImage(user.avatarAsset),
                size: 56,
              ),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleM,
                          ),
                        ),
                        if (user.badges.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          const AppVerifiedTick(),
                        ],
                      ],
                    ),
                    Text(
                      '${user.city} • $numbers',
                      style: AppTextStyles.captionM,
                    ),
                    if (rating.hasReviews) ...[
                      const SizedBox(height: 2),
                      AppRating(
                        value: fmt.rating(rating.average),
                        countLabel: l10n.profileReviewsCount(rating.count),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.ink500),
            ],
          ),
          if (user.badges.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingS,
              children: [
                for (final b in BadgeType.values)
                  if (user.badges.contains(b))
                    AppVerificationBadge(
                      type: b.toApp(),
                      label: b.label(l10n),
                      compact: true,
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Sheet content: why an assigned task is cancelled (required).
class _CancelReasonForm extends StatefulWidget {
  const _CancelReasonForm({required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<_CancelReasonForm> createState() => _CancelReasonFormState();
}

class _CancelReasonFormState extends State<_CancelReasonForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid => _controller.text.trim().length >= 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.taskDetailsCancelMessage,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppTextField(
          label: l10n.taskDetailsCancelReasonLabel,
          hint: l10n.taskDetailsCancelReasonHint,
          controller: _controller,
          maxLines: 3,
          maxLength: 200,
          showCounter: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppButton(
          label: l10n.taskDetailsCancel,
          onPressed: _valid
              ? () => widget.onSubmit(_controller.text.trim())
              : null,
        ),
      ],
    );
  }
}
