import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/bloc/my_tasks_cubit.dart';
import 'package:tasky/features/tasks/screens/post_task_screen.dart';
import 'package:tasky/features/tasks/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// T6 "Mes Missions": four status tabs for the client and the provider.
class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = context.read<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          MyTasksCubit(repos, userId: repos.auth.currentUser!.id)..load(),
      child: const _MyTasksView(),
    );
  }
}

class _MyTasksView extends StatefulWidget {
  const _MyTasksView();

  @override
  State<_MyTasksView> createState() => _MyTasksViewState();
}

class _MyTasksViewState extends State<_MyTasksView> {
  MyTasksTab _tab = MyTasksTab.open;

  Future<void> _openTask(BuildContext context, Task task) async {
    final cubit = context.read<MyTasksCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => buildTaskDetailsScreen(task.id)),
    );
    await cubit.load();
  }

  Future<void> _postTask(BuildContext context) async {
    final cubit = context.read<MyTasksCubit>();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PostTaskScreen()));
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = context.select((SettingsCubit c) => c.state.mode);

    return BlocBuilder<MyTasksCubit, MyTasksState>(
      builder: (context, state) {
        final cubit = context.read<MyTasksCubit>();
        final tasks = state.tasksFor(mode, _tab);
        return Column(
          children: [
            AppPageHeader(
              title: l10n.homeTabTasks,
              subtitle: l10n.myTasksSubtitle,
            ),
            AppTabBar(
              tabs: [
                l10n.myTasksTabOpen,
                l10n.myTasksTabAssigned,
                l10n.myTasksTabCompleted,
                l10n.myTasksTabCancelled,
              ],
              selectedIndex: _tab.index,
              onChanged: (index) =>
                  setState(() => _tab = MyTasksTab.values[index]),
            ),
            if (mode == AppMode.client)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenPadding,
                  AppDimensions.spacingM,
                  AppDimensions.screenPadding,
                  0,
                ),
                child: AppButton(
                  label: l10n.homePostTask,
                  icon: Icons.add_rounded,
                  onPressed: () => _postTask(context),
                ),
              ),
            Expanded(
              child: switch (state.status) {
                MyTasksStatus.failed => AppErrorState(
                  title: l10n.commonErrorTitle,
                  message: l10n.commonErrorMessage,
                  retryLabel: l10n.commonRetry,
                  onRetry: cubit.load,
                ),
                MyTasksStatus.loading => const AppSkeletonList(count: 3),
                MyTasksStatus.loaded => RefreshIndicator(
                  onRefresh: cubit.load,
                  child: tasks.isEmpty
                      ? _EmptyTab(mode: mode, tab: _tab)
                      : ListView.separated(
                          padding: const EdgeInsets.all(
                            AppDimensions.screenPadding,
                          ),
                          itemCount: tasks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppDimensions.spacingM),
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return _TaskRow(
                              task: task,
                              applicationCount:
                                  state.applicationCounts[task.id] ?? 0,
                              application: state.applicationFor(task.id),
                              onTap: () => _openTask(context, task),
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

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.applicationCount,
    required this.application,
    required this.onTap,
  });

  final Task task;
  final int applicationCount;
  final TaskApplication? application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final mode = context.select((SettingsCubit c) => c.state.mode);

    final String highlight;
    if (task.status == TaskStatus.open) {
      if (mode == AppMode.client) {
        highlight =
            '${l10n.myTasksApplicationsShort(applicationCount)} · '
            '${task.isRemote ? l10n.homeRemote : l10n.homeInPerson}';
      } else if (task.isDirectRequest) {
        highlight = l10n.myTasksDirectRequest;
      } else if (application?.status == ApplicationStatus.notSelected) {
        highlight = l10n.myTasksNotSelected;
      } else {
        highlight = l10n.myTasksApplied;
      }
    } else if (task.status == TaskStatus.assigned) {
      highlight = l10n.myTasksAssigned;
    } else {
      highlight = task.isRemote ? l10n.homeRemote : l10n.homeInPerson;
    }

    return TaskCard.owner(
      title: task.title,
      statusChip: AppStatusChip(
        status: task.status.toApp(),
        label: task.status.label(l10n),
      ),
      budget: fmt.dzd(task.budget),
      highlight: highlight,
      meta:
          '${task.category.label(l10n)} · '
          '${l10n.myTasksDeadline(fmt.date(task.deadline))}',
      onTap: onTap,
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.mode, required this.tab});

  final AppMode mode;
  final MyTasksTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (IconData icon, String title, String message) = switch (tab) {
      MyTasksTab.open => (
        Icons.assignment_outlined,
        l10n.myTasksEmptyOpenTitle,
        mode == AppMode.client
            ? l10n.myTasksEmptyOpenClient
            : l10n.myTasksEmptyOpenProvider,
      ),
      MyTasksTab.assigned => (
        Icons.play_circle_outline_rounded,
        l10n.myTasksEmptyAssignedTitle,
        l10n.myTasksEmptyAssignedMessage,
      ),
      MyTasksTab.completed => (
        Icons.task_alt_rounded,
        l10n.myTasksEmptyCompletedTitle,
        l10n.myTasksEmptyCompletedMessage,
      ),
      MyTasksTab.cancelled => (
        Icons.cancel_outlined,
        l10n.myTasksEmptyCancelledTitle,
        l10n.myTasksEmptyCancelledMessage,
      ),
    };
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      children: [
        const SizedBox(height: AppDimensions.spacingXL),
        AppEmptyState(icon: icon, title: title, message: message),
      ],
    );
  }
}
