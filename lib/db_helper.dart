import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'todo_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // Membuat tabel untuk akun pengguna
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');
        // Membuat tabel untuk kegiatan per pengguna
        await db.execute('''
          CREATE TABLE todos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            title TEXT,
            notes TEXT,
            time TEXT,
            is_done INTEGER,
            FOREIGN KEY (user_id) REFERENCES users (id)
          )
        ''');
      },
    );
  }

  // Fungsi Register & Login
  Future<int> registerUser(String username, String password) async {
    final dbClient = await db;
    try {
      return await dbClient.insert('users', {'username': username, 'password': password});
    } catch (e) {
      return -1; // Jika username sudah ada
    }
  }

  Future<Map<String, dynamic>?> loginUser(String username, String password) async {
    final dbClient = await db;
    var res = await dbClient.query('users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password]);
    if (res.isNotEmpty) return res.first;
    return null;
  }

  // Fungsi Kegiatan (To-Do)
  Future<int> insertTodo(Map<String, dynamic> todo) async {
    final dbClient = await db;
    return await dbClient.insert('todos', todo);
  }

  Future<List<Map<String, dynamic>>> getTodos(int userId) async {
    final dbClient = await db;
    return await dbClient.query('todos', where: 'user_id = ?', whereArgs: [userId]);
  }

  Future<int> updateTodoStatus(int id, int isDone) async {
    final dbClient = await db;
    return await dbClient.update('todos', {'is_done': isDone}, where: 'id = ?', whereArgs: [id]);
  }
}