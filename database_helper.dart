import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        isDone INTEGER NOT NULL
      )
    ''');
  }

  
  Future<int> create(String title) async {
    final db = await instance.database;
    final data = {'title': title, 'isDone': 0}; // 0 = false, 1 = true
    return await db.insert('todos', data);
  }

  Future<List<Map<String, dynamic>>> readAllTodos() async {
    final db = await instance.database;
    return await db.query('todos', orderBy: 'id DESC');
  }

  
  Future<Map<String, dynamic>?> readTodoById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'todos',
      columns: ['id', 'title', 'isDone'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    } else {
      return null;
    }
  }

  Future<int> update(int id, String title, bool isDone) async {
    final db = await instance.database;
    final data = {
      'title': title,
      'isDone': isDone ? 1 : 0,
    };

    return await db.update(
      'todos',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'todos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}