import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/screens/task_details_screen.dart';

/// Opens T1 on the completed task "Logo pour une association", signed in as
/// the seed user Yacine Benali (the client). "Noter Amina" opens T7.
///
///   flutter run -t lib/dev/task_main.dart
///
/// Until "Mes Missions" (T6) exists, completed tasks are not listed anywhere
/// else in the app. Change the id below to open another seed task, e.g.
/// SeedData.taskNoticeId (assigned to me) or SeedData.taskDirectId (direct
/// request to me).
void main() {
  runApp(const TaskyApp(home: TaskDetailsScreen(taskId: SeedData.taskLogoId)));
}
