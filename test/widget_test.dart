import 'package:campus_task/models/task.dart';
import 'package:campus_task/repositories/task_repository.dart';
import 'package:campus_task/services/local_task_database.dart';
import 'package:campus_task/viewmodels/task_view_model.dart';
import 'package:campus_task/views/task_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryRepository extends TaskRepository {
  final List<Task> items = <Task>[
    const Task(id: '1', title: 'Valider le TP Flutter'),
  ];

  InMemoryRepository() : super(LocalTaskDatabase());

  @override
  Future<List<Task>> loadTasks() async => List<Task>.from(items);

  @override
  Future<void> seedIfEmpty(List<Task> defaultTasks) async {}

  @override
  Future<void> updateTaskEverywhere(Task task) async {
    final int idx = items.indexWhere((Task t) => t.id == task.id);
    if (idx != -1) {
      items[idx] = task;
    }
  }
}

void main() {
  testWidgets('affiche une tâche et met à jour l icône au clic',
      (WidgetTester tester) async {
    final TaskViewModel viewModel = TaskViewModel(InMemoryRepository());
    await viewModel.loadTasks();

    await tester.pumpWidget(
      MaterialApp(
        home: TaskListScreen(viewModel: viewModel),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Valider le TP Flutter'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);

    await tester.tap(find.text('Valider le TP Flutter'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
