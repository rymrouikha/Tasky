import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/messages/bloc/messages_cubit.dart';
import 'package:tasky/features/messages/screens/chat_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// M1 "Messages": the conversations of the signed-in user, one per task.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = context.read<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          MessagesCubit(repos.messages, userId: repos.auth.currentUser!.id)
            ..load(),
      child: const _MessagesView(),
    );
  }
}

class _MessagesView extends StatelessWidget {
  const _MessagesView();

  Future<void> _openThread(BuildContext context, ChatThread thread) async {
    final cubit = context.read<MessagesCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatScreen(taskId: thread.task.id),
      ),
    );
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<MessagesCubit, MessagesState>(
      builder: (context, state) {
        final cubit = context.read<MessagesCubit>();
        return Column(
          children: [
            AppPageHeader(
              title: l10n.homeTabMessages,
              subtitle: l10n.messagesSubtitle,
              trailing: state.unreadCount == 0
                  ? null
                  : AppCountBadge(
                      count: state.unreadCount,
                      style: AppCountBadgeStyle.soft,
                    ),
            ),
            Expanded(
              child: switch (state.status) {
                MessagesStatus.failed => AppErrorState(
                  title: l10n.commonErrorTitle,
                  message: l10n.commonErrorMessage,
                  retryLabel: l10n.commonRetry,
                  onRetry: cubit.load,
                ),
                MessagesStatus.loading => const AppSkeletonList(count: 4),
                MessagesStatus.loaded when state.threads.isEmpty =>
                  AppEmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: l10n.messagesEmptyTitle,
                    message: l10n.messagesEmptyMessage,
                  ),
                MessagesStatus.loaded => RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    itemCount: state.threads.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppDimensions.spacingM),
                    itemBuilder: (context, index) {
                      final thread = state.threads[index];
                      return _ThreadTile(
                        thread: thread,
                        onTap: () => _openThread(context, thread),
                      );
                    },
                  ),
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.thread, required this.onTap});

  final ChatThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final me = context.read<AppRepositories>().auth.currentUser;
    final last = thread.lastMessage;
    final lastText = last == null
        ? l10n.messagesNoMessage
        : last.senderId == me?.id
        ? l10n.messagesYou(last.text)
        : last.text;
    final time = last?.sentAt ?? thread.task.createdAt;

    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      child: Row(
        children: [
          AppAvatar(
            initials: thread.otherUser.initials,
            image: thread.otherUser.avatarAsset == null
                ? null
                : AssetImage(thread.otherUser.avatarAsset!),
            size: 48,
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
                        thread.otherUser.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                    if (thread.otherUser.badges.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      const AppVerifiedTick(size: 14),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  thread.task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM.copyWith(
                    color: AppColors.accent700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lastText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(fmt.timeAgo(time), style: AppTextStyles.micro),
              if (thread.unreadCount > 0) ...[
                const SizedBox(height: 6),
                AppCountBadge(count: thread.unreadCount, size: 18),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
