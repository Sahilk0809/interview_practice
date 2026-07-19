import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton class that manages the SQLite database connection.
/// Call [initDb] once at app startup to initialize the database.
class DbHelper {
  // ── Singleton pattern ──
  DbHelper._privateConstructor();
  static final DbHelper instance = DbHelper._privateConstructor();

  static Database? _database;

  /// Returns the database instance. Creates it if it doesn't exist yet.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDb();
    return _database!;
  }

  /// Initializes the database and creates the 'todos' table.
  Future<Database> initDb() async {
    // Get the default databases path
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'todo_app.db');

    return await openDatabase(path, version: 1, onCreate: _createDb);
  }

  /// Creates the 'todos' table when the database is first created.
  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        date TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0,
        is_favourite INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
