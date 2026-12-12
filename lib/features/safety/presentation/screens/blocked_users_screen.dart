import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/safety/logic/blocked_users_cubit.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// P6 "Utilisateurs bloqués": the people this account blocked, with Unblock.
class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    final me = repos.auth.currentUser;
    return BlocProvider(
      create: (_) =>
          BlockedUsersCubit(repos.safety, actorId: me?.id ?? '')..load(),
      child: const _BlockedUsersView(),
    );
  }
}

class _BlockedUsersView extends StatelessWidget {
  const _BlockedUsersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<BlockedUsersCubit, BlockedUsersState>(
      listenWhen: (previous, current) =>
          current.unblockedCount > previous.unblockedCount ||
          current.failureCount > previous.failureCount,
      listener: (context, state) {
        if (state.failureCount > 0) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
          return;
        }
        final name = state.lastUnblockedName;
        if (name != null) {
          AppSnackBar.show(context, l10n.blockedUsersUnblocked(name));
        }
      },
      builder: (context, state) {
        final cubit = context.read<BlockedUsersCubit>();
        return Scaffold(
          appBar: AppAppBar(title: l10n.settingsBlockedUsers),
          body: switch (state.status) {
            BlockedUsersStatus.failed => AppErrorState(
              title: l10n.commonErrorTitle,
              message: l10n.commonErrorMessage,
              retryLabel: l10n.commonRetry,
              onRetry: cubit.load,
            ),
            BlockedUsersStatus.loading => const AppSkeletonList(count: 3),
            BlockedUsersStatus.loaded when state.users.isEmpty => AppEmptyState(
              icon: Icons.block_rounded,
              title: l10n.blockedUsersEmptyTitle,
              message: l10n.blockedUsersEmptyMessage,
            ),
            BlockedUsersStatus.loaded => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView.separated(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                itemCount: state.users.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppDimensions.spacingM),
                itemBuilder: (context, index) {
                  final user = state.users[index];
                  return _BlockedUserRow(
                    user: user,
                    busy: state.unblockingId == user.id,
                    onUnblock: () => cubit.unblock(user),
                  );
                },
              ),
            ),
          },
        );
      },
    );
  }
}

class _BlockedUserRow extends StatelessWidget {
  const _BlockedUserRow({
    required this.user,
    required this.busy,
    required this.onUnblock,
  });

  final AppUser user;
  final bool busy;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      radius: AppDimensions.radiusL,
      child: Row(
        children: [
          AppAvatar(
            initials: user.initials,
            image: avatarImage(user.avatarAsset),
            size: 48,
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppTextStyles.titleM),
                const SizedBox(height: 2),
                Text(user.city, style: AppTextStyles.captionM),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          AppButton(
            label: l10n.blockedUsersUnblock,
            variant: AppButtonVariant.secondary,
            height: 40,
            expanded: false,
            onPressed: busy ? null : onUnblock,
          ),
        ],
      ),
    );
  }
}
