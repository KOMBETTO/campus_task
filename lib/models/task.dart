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

  factory Task.fromJson(Map<String, dynamic> json) {
    final Object? rawDone = json['done'] ?? json['completed'];
    final bool isDone = rawDone is bool
        ? rawDone
        : rawDone is int
            ? rawDone == 1
            : false;

    return Task(
      id: json['id'].toString(),
      title: (json['title'] ?? '').toString(),
      done: isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'done': done,
    };
  }
}