import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

enum TaskFilter { all, pending, completed }

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository;

  List<Task> _tasks = <Task>[];
  TaskFilter _filter = TaskFilter.all;
  bool _isLoading = false;
  String? _errorMessage;

  Task? _lastDeletedTask;
  int? _lastDeletedIndex;

  TaskViewModel(this._repository);

  List<Task> get tasks => List<Task>.unmodifiable(_tasks);
  TaskFilter get filter => _filter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get canUndoDelete => _lastDeletedTask != null;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((Task t) => t.done).length;

  List<Task> get filteredTasks {
    switch (_filter) {
      case TaskFilter.pending:
        return _tasks.where((Task t) => !t.done).toList();
      case TaskFilter.completed:
        return _tasks.where((Task t) => t.done).toList();
      case TaskFilter.all:
        return List<Task>.unmodifiable(_tasks);
    }
  }

  void setFilter(TaskFilter newFilter) {
    if (_filter == newFilter) {
      return;
    }
    _filter = newFilter;
    notifyListeners();
  }

  Future<void> loadTasks({List<Task> seedTasks = const <Task>[]}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (seedTasks.isNotEmpty) {
        await _repository.seedIfEmpty(seedTasks);
      }
      _tasks = await _repository.loadTasks();
    } catch (e) {
      _errorMessage = 'Impossible de charger les tâches : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncRemoteTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.syncFromRemote();
    } catch (e) {
      _errorMessage = 'Synchronisation distante impossible : $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      return;
    }

    final Task newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: cleanTitle,
    );

    try {
      await _repository.saveTask(newTask);
      _tasks = <Task>[..._tasks, newTask];
      _errorMessage = null;
      notifyListeners();

      await _repository.pushTaskToRemote(newTask);
    } catch (e) {
      _errorMessage = 'Tâche sauvée en local, envoi distant échoué : $e';
      notifyListeners();
    }
  }

  Future<void> toggle(String id) async {
    Task? updatedTask;
    _tasks = _tasks.map((Task task) {
      if (task.id == id) {
        updatedTask = task.toggle();
        return updatedTask!;
      }
      return task;
    }).toList();

    if (updatedTask == null) {
      return;
    }

    try {
      await _repository.updateTaskEverywhere(updatedTask!);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Mis à jour en local, sync distante échouée : $e';
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    final int index = _tasks.indexWhere((Task t) => t.id == id);
    if (index == -1) {
      return;
    }

    _lastDeletedIndex = index;
    _lastDeletedTask = _tasks[index];

    _tasks = <Task>[
      ..._tasks.sublist(0, index),
      ..._tasks.sublist(index + 1),
    ];
    notifyListeners();

    try {
      await _repository.removeTaskEverywhere(id);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Supprimée en local, suppression distante échouée : $e';
      notifyListeners();
    }
  }

  Future<void> undoDelete() async {
    final Task? restoredTask = _lastDeletedTask;
    if (restoredTask == null) {
      return;
    }

    final int insertAt = (_lastDeletedIndex ?? _tasks.length).clamp(0, _tasks.length);
    _tasks = <Task>[
      ..._tasks.sublist(0, insertAt),
      restoredTask,
      ..._tasks.sublist(insertAt),
    ];
    _lastDeletedTask = null;
    _lastDeletedIndex = null;
    notifyListeners();

    try {
      await _repository.saveTask(restoredTask);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors de la restauration : $e';
      notifyListeners();
    }
  }
}