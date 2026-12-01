import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/bloc/profile_cubit.dart';
import 'package:tasky/features/profile/widgets/profile_body.dart';
import 'package:tasky/features/tasks/screens/post_task_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// What the ⋮ menu of P2 offers.
enum _MenuAction { report, block }

/// P2 "Public profile": someone else's page, with Hire and Report / Block.
///
/// The three actions open screens owned by teammates, so they are passed in:
///
/// ```dart
/// PublicProfileScreen(
///   userId: id,
///   onReport: (user) => showReportSheet(context, ...),                    // S1
///   onBlock: (user) => showBlockDialog(context, ...),                     // S2
/// )
/// ```
///
/// Hire opens T3 as a direct request unless [onHire] is given. While
/// [onReport] or [onBlock] is null, tapping it shows a "coming soon" message.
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
    final repos = context.read<AppRepositories>();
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

  void _run(BuildContext context, ValueChanged<AppUser>? action, AppUser user) {
    if (action != null) {
      action(user);
    } else {
      AppSnackBar.show(context, AppLocalizations.of(context).commonComingSoon);
    }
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
                  onSelected: (action) => _run(
                    context,
                    action == _MenuAction.report ? onReport : onBlock,
                    user,
                  ),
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
