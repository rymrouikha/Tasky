import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/screens/applications_screen.dart';
import 'package:tasky/features/applications/widgets/apply_sheet.dart';
import 'package:tasky/features/messages/screens/chat_screen.dart';
import 'package:tasky/features/messages/widgets/contact_links_sheet.dart';
import 'package:tasky/features/safety/widgets/report_sheet.dart';
import 'package:tasky/features/tasks/bloc/task_details_cubit.dart';
import 'package:tasky/features/tasks/screens/task_details_screen.dart';

/// T1 with every action of Maissa's screens already wired: T2 apply, T4
/// applications, M2 chat, M3 contact links and S1 report.
///
/// The existing H1/H2 keep their own `TaskDetailsScreen` call sites; this
/// launcher is the entry point used by the new H3/T6/M1/H5 screens.
TaskDetailsScreen buildTaskDetailsScreen(String taskId) {
  return TaskDetailsScreen(
    taskId: taskId,
    onApply: (context, details) => _apply(context, details),
    onViewApplications: (context, details) => _applications(context, details),
    onOpenChat: (context, details) => _chat(context, details),
    onContact: (context, details) => _contact(context, details),
    onReport: (context, details) => _report(context, details),
  );
}

Future<void> _reload(BuildContext context) async {
  if (context.mounted) {
    await context.read<TaskDetailsCubit>().load();
  }
}

Future<void> _apply(BuildContext context, TaskDetails details) async {
  final sent = await showApplySheet(context, task: details.task);
  if (sent && context.mounted) await _reload(context);
}

Future<void> _applications(BuildContext context, TaskDetails details) async {
  final changed = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => ApplicationsScreen(taskId: details.task.id),
    ),
  );
  if (changed == true && context.mounted) await _reload(context);
}

Future<void> _chat(BuildContext context, TaskDetails details) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChatScreen(taskId: details.task.id),
    ),
  );
  if (context.mounted) await _reload(context);
}

Future<void> _contact(BuildContext context, TaskDetails details) async {
  final other = details.viewerState.isOwner
      ? details.assignedProvider
      : details.owner;
  await showContactLinksSheet(
    context,
    taskId: details.task.id,
    name: other?.name,
  );
}

Future<void> _report(BuildContext context, TaskDetails details) async {
  await showReportSheet(
    context,
    targetType: ReportTarget.task,
    targetId: details.task.id,
    targetName: details.task.title,
  );
}
