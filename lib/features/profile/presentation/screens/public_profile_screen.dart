import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/logic/profile_cubit.dart';
import 'package:tasky/features/profile/presentation/widgets/profile_body.dart';
import 'package:tasky/features/safety/presentation/widgets/block_dialog.dart';
import 'package:tasky/features/safety/presentation/widgets/report_sheet.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// What the ⋮ menu of P2 offers.
enum _MenuAction { report, block }

/// P2 "Public profile": someone else's page, with Hire and Report / Block.
///
/// [onReport] and [onBlock] let the caller override S1 / S2. When they are
/// omitted (the usual case) this screen opens the real sheets itself, so
/// every entry point is wired:
///
/// ```dart
/// PublicProfileScreen(userId: id) // Report / Block already work
/// ```
///
/// Hire opens T3 as a direct request unless [onHire] is given.
class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({
    super.key,
    required this.userId,
    this.onHire,
    this.onReport,
    this.onBlock,
  });

  final String userId;
  final ValueChanged<AppUser>? onHire;
  final ValueChanged<AppUser>? onReport;
  final ValueChanged<AppUser>? onBlock;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          ProfileCubit(repos.users, repos.reviews, userId: userId)..load(),
      child: _PublicProfileView(
        viewerId: repos.auth.currentUser?.id,
        onHire: onHire,
        onReport: onReport,
        onBlock: onBlock,
      ),
    );
  }
}

class _PublicProfileView extends StatelessWidget {
  const _PublicProfileView({
    required this.viewerId,
    required this.onHire,
    required this.onReport,
    required this.onBlock,
  });

  final String? viewerId;
  final ValueChanged<AppUser>? onHire;
  final ValueChanged<AppUser>? onReport;
  final ValueChanged<AppUser>? onBlock;

  void _report(BuildContext context, AppUser user) {
    final action = onReport;
    if (action != null) {
      action(user);
      return;
    }
    showReportSheet(
      context,
      targetType: ReportTarget.user,
      targetId: user.id,
      targetName: user.name,
    );
  }

  void _block(BuildContext context, AppUser user) {
    final action = onBlock;
    if (action != null) {
      action(user);
      return;
    }
    showBlockDialog(context, user: user);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final data = state.data;
        final user = data?.user;
        // No actions on your own page or on a deleted account.
        final canAct = user != null && user.id != viewerId && !user.isDeleted;

        return Scaffold(
          appBar: AppAppBar(
            title: l10n.profilePublicTitle,
            actions: [
              if (canAct)
                PopupMenuButton<_MenuAction>(
                  tooltip: l10n.profileMoreTooltip,
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (action) {
                    switch (action) {
                      case _MenuAction.report:
                        _report(context, user);
                      case _MenuAction.block:
                        _block(context, user);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _MenuAction.report,
                      child: Text(l10n.profileReport),
                    ),
                    PopupMenuItem(
                      value: _MenuAction.block,
                      child: Text(l10n.profileBlock),
                    ),
                  ],
                ),
            ],
          ),
          body: switch (data) {
            null when state.status == ProfileStatus.failed => AppErrorState(
              title: l10n.commonErrorTitle,
              message: l10n.commonErrorMessage,
              retryLabel: l10n.commonRetry,
              onRetry: context.read<ProfileCubit>().load,
            ),
            null => const AppSkeletonList(count: 3),
            _ => SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: ProfileBody(
                data: data,
                role: state.role,
                onRoleChanged: context.read<ProfileCubit>().selectRole,
              ),
            ),
          },
          bottomNavigationBar: canAct && user.canBeHired
              ? AppBottomActionBar(
                  child: AppButton(
                    label: l10n.profileHire,
                    onPressed: () => onHire == null
                        ? Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PostTaskScreen(hire: user),
                            ),
                          )
                        : onHire!(user),
                  ),
                )
              : null,
        );
      },
    );
  }
}
