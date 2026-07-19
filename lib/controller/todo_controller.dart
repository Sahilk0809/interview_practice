import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:interview_practice/modal/todo_modal.dart';
import 'package:interview_practice/services/todo_service.dart';

/// GetX Controller that holds all business logic for the Todo app.
/// Manages three observable lists — all, today, and favourite todos.
class TodoController extends GetxController {
  final TodoService _todoService = TodoService();

  // ── Observable state ──
  final allTodos = <TodoModal>[].obs;
  final todayTodos = <TodoModal>[].obs;
  final favouriteTodos = <TodoModal>[].obs;
  final isLoading = false.obs;

  // Selected date for the "Today" / date‑wise tab
  final selectedDate = DateTime.now().obs;

  // Form controllers (reused for add & edit)
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchAllTodos();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  // ─────────────────── FETCH ────────────────────

  /// Fetches all todos from the database and refreshes every list.
  Future<void> fetchAllTodos() async {
    isLoading.value = true;
    try {
      allTodos.value = await _todoService.getAllTodos();
      await fetchTodayTodos();
      await fetchFavouriteTodos();
    } catch (e) {
      _showSnackbar('Error', 'Failed to load todos: $e', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetches todos matching [selectedDate].
  Future<void> fetchTodayTodos() async {
    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate.value);
    todayTodos.value = await _todoService.getTodosByDate(dateStr);
  }

  /// Fetches all favourite todos.
  Future<void> fetchFavouriteTodos() async {
    favouriteTodos.value = await _todoService.getFavouriteTodos();
  }

  // ─────────────────── ADD ──────────────────────

  /// Adds a new todo to the database.
  Future<void> addTodo(String title, String description, DateTime date) async {
    final todo = TodoModal(
      title: title.trim(),
      description: description.trim(),
      date: DateFormat('yyyy-MM-dd').format(date),
      createdAt: DateTime.now().toIso8601String(),
    );

    await _todoService.insertTodo(todo);
    await fetchAllTodos();
    _showSnackbar('Success', 'Todo added successfully! ✅');
  }

  // ─────────────────── UPDATE ───────────────────

  /// Updates an existing todo.
  Future<void> updateTodo(
    TodoModal existingTodo,
    String title,
    String description,
    DateTime date,
  ) async {
    final updated = existingTodo.copyWith(
      title: title.trim(),
      description: description.trim(),
      date: DateFormat('yyyy-MM-dd').format(date),
    );

    await _todoService.updateTodo(updated);
    await fetchAllTodos();
    _showSnackbar('Updated', 'Todo updated successfully! ✏️');
  }

  // ─────────────────── TOGGLE ───────────────────

  /// Toggles completion status.
  Future<void> toggleComplete(TodoModal todo) async {
    await _todoService.toggleComplete(todo.id!, !todo.isCompleted);
    await fetchAllTodos();
  }

  /// Toggles favourite status.
  Future<void> toggleFavourite(TodoModal todo) async {
    await _todoService.toggleFavourite(todo.id!, !todo.isFavourite);
    await fetchAllTodos();

    final msg = !todo.isFavourite ? 'Added to favourites ⭐' : 'Removed from favourites';
    _showSnackbar('Favourite', msg);
  }

  // ─────────────────── DELETE ───────────────────

  /// Deletes a todo by id.
  Future<void> deleteTodo(int id) async {
    await _todoService.deleteTodo(id);
    await fetchAllTodos();
    _showSnackbar('Deleted', 'Todo deleted successfully! 🗑️');
  }

  // ─────────────────── DATE PICKER ──────────────

  /// Opens a date picker and updates [selectedDate].
  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      selectedDate.value = picked;
      await fetchTodayTodos();
    }
  }

  // ─────────────────── FORM HELPERS ─────────────

  /// Clears the form fields.
  void clearForm() {
    titleController.clear();
    descriptionController.clear();
  }

  /// Pre‑fills form fields for editing an existing todo.
  void fillForm(TodoModal todo) {
    titleController.text = todo.title;
    descriptionController.text = todo.description;
  }

  // ─────────────────── SNACKBAR ─────────────────

  void _showSnackbar(String title, String message, {bool isError = false}) {
    if (Get.isSnackbarOpen) return;

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? const Color(0xFFFF5252) : const Color(0xFF6C63FF),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: Colors.white,
      ),
    );
  }
}
