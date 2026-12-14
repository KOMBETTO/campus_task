import 'package:campus_task/models/task.dart';
import 'package:campus_task/repositories/task_repository.dart';
import 'package:campus_task/services/local_task_database.dart';
import 'package:campus_task/viewmodels/task_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTaskRepository extends TaskRepository {
  final List<Task> storage = <Task>[];
  bool shouldFail = false;

  FakeTaskRepository() : super(LocalTaskDatabase());

  @override
  Future<List<Task>> loadTasks() async {
    if (shouldFail) {
      throw Exception('Erreur simulée');
    }
    return List<Task>.from(storage);
  }

  @override
  Future<void> seedIfEmpty(List<Task> defaultTasks) async {
    if (storage.isEmpty) {
      storage.addAll(defaultTasks);
    }
  }

  @override
  Future<void> saveTask(Task task) async {
    if (shouldFail) {
      throw Exception('Erreur sauvegarde');
    }
    final int index = storage.indexWhere((Task t) => t.id == task.id);
    if (index >= 0) {
      storage[index] = task;
    } else {
      storage.add(task);
    }
  }

  @override
  Future<Task> pushTaskToRemote(Task task) async {
    if (shouldFail) {
      throw Exception('Réseau indisponible');
    }
    return task;
  }

  @override
  Future<void> updateTaskEverywhere(Task task) async {
    await saveTask(task);
  }

  @override
  Future<void> removeTaskEverywhere(String id) async {
    storage.removeWhere((Task t) => t.id == id);
  }
}

void main() {
  group('TaskViewModel', () {
    late FakeTaskRepository repository;
    late TaskViewModel viewModel;

    setUp(() {
      repository = FakeTaskRepository();
      viewModel = TaskViewModel(repository);
    });

    test('charge les tâches initiales et ajoute une nouvelle tâche', () async {
      await viewModel.loadTasks(
        seedTasks: const <Task>[
          Task(id: '1', title: 'Tâche initiale'),
        ],
      );

      expect(viewModel.tasks.length, 1);
      expect(viewModel.errorMessage, isNull);

      await viewModel.addTask('Nouvelle tâche');
      expect(viewModel.tasks.length, 2);
      expect(viewModel.tasks.last.title, 'Nouvelle tâche');
    });

    test('bascule et supprime une tâche correctement', () async {
      await viewModel.loadTasks(
        seedTasks: const <Task>[
          Task(id: '1', title: 'Tâche à tester'),
        ],
      );

      await viewModel.toggle('1');
      expect(viewModel.tasks.first.done, isTrue);

      await viewModel.deleteTask('1');
      expect(viewModel.tasks, isEmpty);
    });
  });
}