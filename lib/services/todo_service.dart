import 'package:interview_practice/modal/todo_modal.dart';
import 'package:interview_practice/services/db_helper.dart';

/// Service class that performs all CRUD operations on the 'todos' table.
/// Acts as the data‑access layer between the controller and SQLite.
class TodoService {
  final DbHelper _dbHelper = DbHelper.instance;

  // ─────────────────── CREATE ───────────────────

  /// Inserts a new todo into the database.
  /// Returns the id of the newly inserted row.
  Future<int> insertTodo(TodoModal todo) async {
    final db = await _dbHelper.database;
    return await db.insert('todos', todo.toMap());
  }

  // ─────────────────── READ ─────────────────────

  /// Fetches all todos, ordered by date descending (newest first).
  Future<List<TodoModal>> getAllTodos() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'todos',
      orderBy: 'date DESC, created_at DESC',
    );
    return result.map((map) => TodoModal.fromMap(map)).toList();
  }

  /// Fetches todos for a specific date (format: yyyy-MM-dd).
  Future<List<TodoModal>> getTodosByDate(String date) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'todos',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => TodoModal.fromMap(map)).toList();
  }

  /// Fetches only favourite todos.
  Future<List<TodoModal>> getFavouriteTodos() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'todos',
      where: 'is_favourite = ?',
      whereArgs: [1],
      orderBy: 'date DESC, created_at DESC',
    );
    return result.map((map) => TodoModal.fromMap(map)).toList();
  }

  // ─────────────────── UPDATE ───────────────────

  /// Updates an existing todo by its id.
  Future<int> updateTodo(TodoModal todo) async {
    final db = await _dbHelper.database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  /// Toggles the completion status of a todo.
  Future<int> toggleComplete(int id, bool value) async {
    final db = await _dbHelper.database;
    return await db.update(
      'todos',
      {'is_completed': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Toggles the favourite status of a todo.
  Future<int> toggleFavourite(int id, bool value) async {
    final db = await _dbHelper.database;
    return await db.update(
      'todos',
      {'is_favourite': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ─────────────────── DELETE ───────────────────

  /// Deletes a todo by its id.
  Future<int> deleteTodo(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }
}
