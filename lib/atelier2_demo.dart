import 'models/task.dart';

Future<List<Task>> loadInitialTasks() async {
  await Future<void>.delayed(const Duration(seconds: 1));
  return const [
    Task(id: '1', title: 'Réviser SQL', done: true),
    Task(id: '2', title: 'Préparer le TP Flutter'),
    Task(id: '3', title: 'Tester l’application'),
  ];
}

Future<void> main() async {
  // Null safety et opérateur ??
  String? note;
  final String summaryNote = note ?? 'Sans détail';
  print('Note : $summaryNote');

  // Chargement simulé avec Future.delayed + gestion d'erreur
  try {
    final List<Task> loadedTasks = await loadInitialTasks();

    // Basculer l'état d'une tâche via toggle()
    final List<Task> updatedTasks = loadedTasks.map((task) {
      return task.id == '2' ? task.toggle() : task;
    }).toList();

    // Tâches terminées et nombre de tâches restantes
    final List<Task> completedTasks =
        updatedTasks.where((task) => task.done).toList();
    final int remainingCount =
        updatedTasks.where((task) => !task.done).length;

    print('Tâches terminées :');
    for (final task in completedTasks) {
      print('- [${task.id}] ${task.title}');
    }
    print('Nombre de tâches restantes : $remainingCount');
  } catch (e) {
    print('Erreur de chargement : $e');
  }
}