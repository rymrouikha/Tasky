import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/messages/logic/chat_cubit.dart';
import 'package:tasky/features/messages/presentation/widgets/contact_links_sheet.dart';
import 'package:tasky/features/messages/presentation/widgets/message_bubble.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/safety/presentation/widgets/block_dialog.dart';
import 'package:tasky/features/safety/presentation/widgets/report_sheet.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/config/service_locator.dart';

enum _ChatMenu { profile, report, block }

/// M2 "Chat": the task conversation, its status and the safety advice.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          ChatCubit(repos, taskId: taskId, viewerId: repos.auth.currentUser!.id)
            ..load(),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _canSendText = false;
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final sent = (await context.read<ChatCubit>().send(text)).state;
    if (!mounted || !sent) return;
    _input.clear();
    setState(() => _canSendText = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _openTask(TaskDetails details) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => buildTaskDetailsScreen(details.task.id),
      ),
    );
    if (mounted) await context.read<ChatCubit>().load();
  }

  Future<void> _openProfile(
    BuildContext context,
    AppUser user,
    ChatCubit cubit,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (profileContext) => PublicProfileScreen(
          userId: user.id,
          onReport: (target) => showReportSheet(
            profileContext,
            targetType: ReportTarget.user,
            targetId: target.id,
            targetName: target.name,
          ),
          onBlock: (target) => showBlockDialog(profileContext, user: target),
        ),
      ),
    );
    if (context.mounted) await cubit.load();
  }

  Future<void> _report(BuildContext context, AppUser user) async {
    await showReportSheet(
      context,
      targetType: ReportTarget.user,
      targetId: user.id,
      targetName: user.name,
    );
  }

  Future<void> _block(BuildContext context, AppUser user) async {
    final blocked = await showBlockDialog(context, user: user);
    if (blocked && context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<ChatCubit, ChatState>(
      listenWhen: (previous, current) =>
          current.failureCount > previous.failureCount,
      listener: (context, state) {
        if (state.failureCount > 0) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ChatCubit>();
        final details = state.details;
        final task = details?.task;
        final user = details == null
            ? null
            : details.viewerState.isOwner
            ? details.assignedProvider
            : details.owner;
        final me = getIt<AppRepositories>().auth.currentUser;

        if (state.messages.length != _lastMessageCount) {
          _lastMessageCount = state.messages.length;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scrollToBottom(),
          );
        }

        return Scaffold(
          appBar: AppAppBar(
            title: user?.name ?? l10n.chatFallbackTitle,
            subtitle: task?.title,
            leading: user == null
                ? null
                : AppAvatar(
                    initials: user.initials,
                    image: avatarImage(user.avatarAsset),
                    size: 32,
                  ),
            titleTrailing: user != null && user.badges.isNotEmpty
                ? const AppVerifiedTick(size: 14)
                : null,
            onTitleTap: user == null
                ? null
                : () => _openProfile(context, user, cubit),
            actions: [
              if (user != null)
                IconButton(
                  tooltip: l10n.chatContact,
                  icon: const Icon(Icons.contact_phone_outlined),
                  onPressed: task == null
                      ? null
                      : () => showContactLinksSheet(
                          context,
                          taskId: task.id,
                          name: user.name,
                        ),
                ),
              if (user != null)
                PopupMenuButton<_ChatMenu>(
                  tooltip: l10n.profileMoreTooltip,
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (action) => switch (action) {
                    _ChatMenu.profile => _openProfile(context, user, cubit),
                    _ChatMenu.report => _report(context, user),
                    _ChatMenu.block => _block(context, user),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _ChatMenu.profile,
                      child: Text(l10n.chatViewProfile),
                    ),
                    PopupMenuItem(
                      value: _ChatMenu.report,
                      child: Text(l10n.chatReport),
                    ),
                    PopupMenuItem(
                      value: _ChatMenu.block,
                      child: Text(l10n.chatBlock),
                    ),
                  ],
                ),
            ],
          ),
          body: switch (state.status) {
            ChatStatus.failed => AppErrorState(
              title: l10n.commonErrorTitle,
              message: l10n.commonErrorMessage,
              retryLabel: l10n.commonRetry,
              onRetry: cubit.load,
            ),
            ChatStatus.loading => const AppSkeletonList(),
            ChatStatus.ready => Column(
              children: [
                if (task != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenPadding,
                      vertical: AppDimensions.spacingS,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(bottom: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        AppStatusChip(
                          status: task.status.toApp(),
                          label: task.status.label(l10n),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: AppTextButton(
                              label: l10n.chatViewTask,
                              showChevron: true,
                              dense: true,
                              onPressed: details == null
                                  ? null
                                  : () => _openTask(details),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    children: [
                      if (task != null && !task.isRemote)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.spacingM,
                          ),
                          child: AppSafetyBanner(
                            title: l10n.taskDetailsSafetyTitle,
                            message: l10n.taskDetailsSafetyMessage,
                          ),
                        ),
                      if (state.messages.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.spacingXXL,
                          ),
                          child: Text(
                            l10n.chatEmpty,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.captionM,
                          ),
                        ),
                      for (final message in state.messages)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.spacingS,
                          ),
                          child: MessageBubble(
                            text: message.text,
                            isMine: message.senderId == me?.id,
                            timeLabel: MaterialLocalizations.of(context)
                                .formatTimeOfDay(
                                  TimeOfDay.fromDateTime(
                                    message.sentAt.toLocal(),
                                  ),
                                  alwaysUse24HourFormat: true,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (state.canSend)
                  _ChatInput(
                    controller: _input,
                    sending: state.sending,
                    canSend: _canSendText,
                    onChanged: (value) =>
                        setState(() => _canSendText = value.trim().isNotEmpty),
                    onSend: _send,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: AppSafetyBanner(
                      icon: Icons.lock_outline_rounded,
                      message: l10n.chatClosed,
                    ),
                  ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.sending,
    required this.canSend,
    required this.onChanged,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final bool canSend;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenPadding,
            AppDimensions.spacingS,
            AppDimensions.screenPadding,
            AppDimensions.spacingM,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  hint: l10n.chatInputHint,
                  controller: controller,
                  maxLines: 4,
                  minLines: 1,
                  textInputAction: TextInputAction.newline,
                  onChanged: onChanged,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              AppIconButton(
                icon: Icons.send_rounded,
                variant: AppIconButtonVariant.filled,
                tooltip: l10n.chatSend,
                onPressed: sending || !canSend ? null : onSend,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
