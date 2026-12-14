import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class RemoteTaskService {
  final http.Client _client;
  final Uri endpoint;

  RemoteTaskService({
    http.Client? client,
    Uri? endpoint,
  })  : _client = client ?? http.Client(),
        endpoint = endpoint ??
            Uri.parse('https://jsonplaceholder.typicode.com/todos');

  Future<List<Task>> fetchRemoteTasks() async {
    final http.Response response = await _client
        .get(endpoint)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }

    final Object? decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Format JSON inattendu : liste attendue');
    }

    final List<Task> tasks = <Task>[];
    for (final Object? item in decoded) {
      if (item is Map<String, dynamic>) {
        tasks.add(Task.fromJson(item));
      }
    }
    return tasks.take(5).toList();
  }

  Future<Task> createTask(Task task) async {
    final http.Response response = await _client
        .post(
          endpoint,
          headers: const <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(task.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erreur POST HTTP ${response.statusCode}');
    }

    final Object? decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return Task(
        id: task.id,
        title: (decoded['title'] ?? task.title).toString(),
        done: decoded['done'] is bool
            ? decoded['done'] as bool
            : decoded['completed'] is bool
                ? decoded['completed'] as bool
                : task.done,
      );
    }

    return task;
  }

  Future<void> updateTask(Task task) async {
    final Uri itemUri = Uri.parse('${endpoint.toString()}/${task.id}');
    final http.Response response = await _client
        .put(
          itemUri,
          headers: const <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode(task.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur PUT HTTP ${response.statusCode}');
    }
  }

  Future<void> deleteTask(String id) async {
    final Uri itemUri = Uri.parse('${endpoint.toString()}/$id');
    final http.Response response = await _client
        .delete(itemUri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200 &&
        response.statusCode != 204 &&
        response.statusCode != 404) {
      throw Exception('Erreur DELETE HTTP ${response.statusCode}');
    }
  }
}