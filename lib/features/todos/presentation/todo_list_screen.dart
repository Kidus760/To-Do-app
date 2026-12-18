import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/status_pill.dart';
import '../../../core/undo_snackbar.dart';
import 'todos_notifier.dart';
import 'widgets/todo_card.dart';

class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  void _deleteTodo(BuildContext context, WidgetRef ref, String id) {
    final notifier = ref.read(todosProvider.notifier);
    final deleted = notifier.deleteTodo(id);
    if (deleted == null) return;

    showUndoSnackBar(
      context,
      message: 'Deleted "${deleted.todo.title}"',
      onUndo: () => notifier.restoreTodo(deleted.todo, index: deleted.index),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    final completedCount = todos.where((t) => t.isCompleted).length;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          if (todos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.m),
              child: StatusPill(
                label: '$completedCount of ${todos.length} done',
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: todos.isEmpty
            ? Center(
                key: const ValueKey('empty'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.checklist_rounded,
                        size: 56,
                        color: cs.primary.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        'No todos yet',
                        style: tt.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Text(
                        'Keep track of what matters today.',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.m),
                      FilledButton.icon(
                        onPressed: () => context.push('/todo/new'),
                        icon: const Icon(Icons.add),
                        label: const Text('Add your first todo'),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                key: const ValueKey('list'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.m,
                  AppSpacing.s,
                  AppSpacing.m,
                  96,
                ),
                itemCount: todos.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s),
                itemBuilder: (context, index) {
                  final todo = todos[index];
                  return TodoCard(
                    key: ValueKey(todo.id),
                    todo: todo,
                    onTap: () => context.push('/todo/${todo.id}'),
                    onToggle: () =>
                        ref.read(todosProvider.notifier).toggleTodo(todo.id),
                    onDelete: () => _deleteTodo(context, ref, todo.id),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add todo',
        onPressed: () => context.push('/todo/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
