import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/task.dart';

class LocalTaskDatabase {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) {
      return _db!;
    }
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final String dbPath = join(await getDatabasesPath(), 'campus.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            done INTEGER NOT NULL CHECK(done IN (0, 1))
          )
        ''');
      },
    );
  }

  Future<List<Task>> fetchTasks() async {
    final Database db = await database;
    final rows = await db.query('tasks');
    return rows.map((row) {
      return Task(
        id: row['id'] as String,
        title: row['title'] as String,
        done: (row['done'] as int) == 1,
      );
    }).toList();
  }

  Future<void> upsertTask(Task task) async {
    final Database db = await database;
    await db.insert(
      'tasks',
      <String, Object?>{
        'id': task.id,
        'title': task.title,
        'done': task.done ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTask(String id) async {
    final Database db = await database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }
}