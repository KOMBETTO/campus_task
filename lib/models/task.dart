class Task {
  final String id;
  final String title;
  final bool done;

  const Task({
    required this.id,
    required this.title,
    this.done = false,
  });

  Task toggle() => Task(
        id: id,
        title: title,
        done: !done,
      );
}