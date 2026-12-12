import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/logic/post_task_cubit.dart';
import 'package:tasky/features/tasks/logic/post_task_draft.dart';

/// T3 keeps its form in sqflite: the map stored in the drafts table must
/// round-trip into the cubit state (Sprint 1 local database requirement).
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('a T3 state survives the draft map round trip', () {
    final state = PostTaskState(
      step: 1,
      category: TaskCategory.design,
      title: 'Draft title',
      description: 'Draft description',
      mode: WorkMode.inPerson,
      city: 'Oran',
      budget: 2500,
      deadline: DateTime(2026, 12, 20),
    );

    final restored = postTaskStateFromDraft(postTaskDraftMap(state))!;

    expect(restored.step, 1);
    expect(restored.category, TaskCategory.design);
    expect(restored.title, 'Draft title');
    expect(restored.description, 'Draft description');
    expect(restored.mode, WorkMode.inPerson);
    expect(restored.city, 'Oran');
    expect(restored.budget, 2500);
    expect(restored.deadline, DateTime(2026, 12, 20));
  });

  test('AppDatabase saves and reloads the draft', () async {
    final db = await AppDatabase.open(path: inMemoryDatabasePath);
    addTearDown(db.close);

    await db.putDraft('post_task/new', {
      'step': 0,
      'category': TaskCategory.design.name,
      'title': 'Draft title',
      'description': 'Draft description',
      'mode': WorkMode.remote.name,
      'city': null,
      'budget': 2500,
      'deadline': DateTime(2026, 12, 20).millisecondsSinceEpoch,
    });

    final restored = postTaskStateFromDraft(
      await db.getDraft('post_task/new'),
    )!;
    expect(restored.title, 'Draft title');
    expect(restored.budget, 2500);
    expect(restored.deadline, DateTime(2026, 12, 20));

    await db.deleteDraft('post_task/new');
    expect(await db.getDraft('post_task/new'), isNull);
  });
}
