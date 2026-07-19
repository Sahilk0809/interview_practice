import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:interview_practice/components/add_todo_sheet.dart';
import 'package:interview_practice/controller/todo_controller.dart';
import 'package:interview_practice/modal/todo_modal.dart';

/// A card widget representing a single Todo item.
/// Supports: checkbox toggle, favourite toggle, swipe‑to‑delete, tap‑to‑edit.
class TodoCard extends StatelessWidget {
  final TodoModal todo;

  const TodoCard({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<TodoController>();

    return Dismissible(
      key: Key('todo_${todo.id}'),
      direction: DismissDirection.endToStart,
      // ── Confirm before deleting ──
      confirmDismiss: (direction) async {
        return await _showDeleteDialog(context);
      },
      onDismissed: (_) => controller.deleteTodo(todo.id!),
      
      background: _buildDeleteBackground(theme),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openEditSheet(context),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                color: todo.isCompleted
                    ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: todo.isCompleted
                      ? theme.colorScheme.outline.withValues(alpha: 0.1)
                      : theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
                boxShadow: [
                  if (!todo.isCompleted)
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Row(
                children: [
                  // ── Checkbox ──
                  _buildCheckbox(theme, controller),
                  const SizedBox(width: 4),

                  // ── Title + Description + Date ──
                  Expanded(child: _buildContent(theme)),

                  // ── Favourite button ──
                  _buildFavouriteButton(theme, controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────── CHECKBOX ─────────────────

  Widget _buildCheckbox(ThemeData theme, TodoController controller) {
    return Transform.scale(
      scale: 1.15,
      child: Checkbox(
        value: todo.isCompleted,
        onChanged: (_) => controller.toggleComplete(todo),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        activeColor: theme.colorScheme.primary,
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.4),
          width: 1.8,
        ),
      ),
    );
  }

  // ─────────────────── CONTENT ──────────────────

  Widget _buildContent(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          todo.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            color: todo.isCompleted
                ? theme.colorScheme.onSurface.withValues(alpha: 0.4)
                : theme.colorScheme.onSurface,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Description (if exists)
        if (todo.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            todo.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        const SizedBox(height: 8),

        // Date chip
        _buildDateChip(theme),
      ],
    );
  }

  // ─────────────────── DATE CHIP ────────────────

  Widget _buildDateChip(ThemeData theme) {
    final date = DateTime.parse(todo.date);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todoDate = DateTime(date.year, date.month, date.day);

    String label;
    Color chipColor;

    if (todoDate == today) {
      label = 'Today';
      chipColor = theme.colorScheme.primary;
    } else if (todoDate == today.add(const Duration(days: 1))) {
      label = 'Tomorrow';
      chipColor = theme.colorScheme.tertiary;
    } else if (todoDate.isBefore(today)) {
      label = DateFormat('dd MMM').format(date);
      chipColor = theme.colorScheme.error;
    } else {
      label = DateFormat('dd MMM').format(date);
      chipColor = theme.colorScheme.secondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 12, color: chipColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: chipColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────── FAVOURITE BUTTON ─────────

  Widget _buildFavouriteButton(ThemeData theme, TodoController controller) {
    return IconButton(
      onPressed: () => controller.toggleFavourite(todo),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          todo.isFavourite ? Icons.star_rounded : Icons.star_outline_rounded,
          key: ValueKey(todo.isFavourite),
          color: todo.isFavourite
              ? const Color(0xFFFFB800)
              : theme.colorScheme.onSurface.withValues(alpha: 0.3),
          size: 26,
        ),
      ),
    );
  }

  // ─────────────────── DELETE BACKGROUND ────────

  Widget _buildDeleteBackground(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(
        Icons.delete_rounded,
        color: theme.colorScheme.error,
        size: 28,
      ),
    );
  }

  // ─────────────────── DELETE DIALOG ────────────

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Todo?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ─────────────────── EDIT SHEET ───────────────

  void _openEditSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoSheet(existingTodo: todo),
    );
  }
}
