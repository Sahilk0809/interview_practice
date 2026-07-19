import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:interview_practice/components/add_todo_sheet.dart';
import 'package:interview_practice/components/empty_state.dart';
import 'package:interview_practice/components/todo_card.dart';
import 'package:interview_practice/controller/todo_controller.dart';
import 'package:interview_practice/modal/todo_modal.dart';

/// Main screen of the Todo app with three tabs: All, Today, Favourite.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject the controller via Get.put
    final controller = Get.put(TodoController());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        // ── App Bar ──
        appBar: AppBar(
          title: const Text(
            'My Todos ✅',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 2,
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: '📋 All'),
              Tab(text: '📅 Today'),
              Tab(text: '⭐ Favourite'),
            ],
          ),
        ),

        // ── Body ──
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            children: [
              // ── Tab 1: All Todos ──
              _buildTodoList(
                todos: controller.allTodos,
                emptyIcon: Icons.checklist_rounded,
                emptyTitle: 'No Todos Yet',
                emptySubtitle: 'Tap + to add your first todo!',
              ),

              // ── Tab 2: Today / Date‑wise ──
              Column(
                children: [
                  // Date selector bar
                  _buildDateSelector(context, controller),

                  // Today's todos
                  Expanded(
                    child: _buildTodoList(
                      todos: controller.todayTodos,
                      emptyIcon: Icons.today_rounded,
                      emptyTitle: 'No Todos for This Date',
                      emptySubtitle: 'Enjoy your free time! 🎉',
                    ),
                  ),
                ],
              ),

              // ── Tab 3: Favourites ──
              _buildTodoList(
                todos: controller.favouriteTodos,
                emptyIcon: Icons.star_rounded,
                emptyTitle: 'No Favourites Yet',
                emptySubtitle: 'Star a todo to see it here ⭐',
              ),
            ],
          );
        }),

        // ── FAB ──
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Todo',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  // ─────────────────── TODO LIST BUILDER ────────

  Widget _buildTodoList({
    required RxList<TodoModal> todos,
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    if (todos.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 80),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        return TodoCard(todo: todos[index]);
      },
    );
  }

  // ─────────────────── DATE SELECTOR ────────────

  Widget _buildDateSelector(BuildContext context, TodoController controller) {
    final theme = Theme.of(context);

    return Obx(() {
      final date = controller.selectedDate.value;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final selected = DateTime(date.year, date.month, date.day);
      final isToday = selected == today;

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.08),
              theme.colorScheme.tertiary.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            // Calendar icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                color: theme.colorScheme.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Date text
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? 'Today' : DateFormat('EEEE').format(date),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  DateFormat('dd MMMM, yyyy').format(date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Navigation arrows & picker
            Row(
              children: [
                _dateNavButton(
                  icon: Icons.chevron_left_rounded,
                  onTap: () {
                    controller.selectedDate.value =
                        date.subtract(const Duration(days: 1));
                    controller.fetchTodayTodos();
                  },
                  theme: theme,
                ),
                const SizedBox(width: 4),
                _dateNavButton(
                  icon: Icons.today_rounded,
                  onTap: () => controller.pickDate(context),
                  theme: theme,
                ),
                const SizedBox(width: 4),
                _dateNavButton(
                  icon: Icons.chevron_right_rounded,
                  onTap: () {
                    controller.selectedDate.value =
                        date.add(const Duration(days: 1));
                    controller.fetchTodayTodos();
                  },
                  theme: theme,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  /// Small icon button for date navigation.
  Widget _dateNavButton({
    required IconData icon,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Icon(icon, size: 20, color: theme.colorScheme.primary),
      ),
    );
  }

  // ─────────────────── ADD BOTTOM SHEET ─────────

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTodoSheet(),
    );
  }
}
