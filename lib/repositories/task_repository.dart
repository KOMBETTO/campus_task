import '../models/task.dart';
import '../services/local_task_database.dart';
import '../services/remote_task_service.dart';

class TaskRepository {
  final LocalTaskDatabase _database;
  final RemoteTaskService _remoteService;

  TaskRepository(
    this._database, {
    RemoteTaskService? remoteService,
  }) : _remoteService = remoteService ?? RemoteTaskService();

  Future<List<Task>> loadTasks() {
    return _database.fetchTasks();
  }

  Future<void> saveTask(Task task) {
    return _database.upsertTask(task);
  }

  Future<void> seedIfEmpty(List<Task> defaultTasks) async {
    final List<Task> existing = await _database.fetchTasks();
    if (existing.isNotEmpty) {
      return;
    }
    for (final Task task in defaultTasks) {
      await _database.upsertTask(task);
    }
  }

  Future<List<Task>> syncFromRemote() async {
    final List<Task> remoteTasks = await _remoteService.fetchRemoteTasks();
    for (final Task task in remoteTasks) {
      await _database.upsertTask(task);
    }
    return _database.fetchTasks();
  }

  Future<Task> pushTaskToRemote(Task task) async {
    await _database.upsertTask(task);
    return _remoteService.createTask(task);
  }

  Future<void> updateTaskEverywhere(Task task) async {
    await _database.upsertTask(task);
    await _remoteService.updateTask(task);
  }

  Future<void> removeTaskEverywhere(String id) async {
    await _database.deleteTask(id);
    await _remoteService.deleteTask(id);
  }
}