import 'package:flutter/material.dart';
import 'models/task.dart';
import 'repositories/task_repository.dart';
import 'services/local_task_database.dart';
import 'services/remote_task_service.dart';
import 'viewmodels/task_view_model.dart';
import 'views/task_list_screen.dart';

void main() {
  runApp(const CampusTaskApp());
}

class CampusTaskApp extends StatefulWidget {
  const CampusTaskApp({super.key});

  @override
  State<CampusTaskApp> createState() => _CampusTaskAppState();
}

class _CampusTaskAppState extends State<CampusTaskApp> {
  late final LocalTaskDatabase _database;
  late final RemoteTaskService _remoteService;
  late final TaskRepository _repository;
  late final TaskViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _database = LocalTaskDatabase();
    _remoteService = RemoteTaskService();
    _repository = TaskRepository(
      _database,
      remoteService: _remoteService,
    );
    _viewModel = TaskViewModel(_repository);

    _viewModel.loadTasks(
      seedTasks: const <Task>[
        Task(id: '1', title: 'Réviser SQL', done: true),
        Task(id: '2', title: 'Préparer le TP Flutter'),
        Task(id: '3', title: 'Tester l’application sur appareil'),
      ],
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: TaskListScreen(viewModel: _viewModel),
    );
  }
}