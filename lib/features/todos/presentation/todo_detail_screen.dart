import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todo_list_screen.dart';
import 'todos_providers.dart';

class TodoDetailScreen extends ConsumerStatefulWidget {
  const TodoDetailScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends ConsumerState<TodoDetailScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime? _dueDate;
  bool _initialized = false;

  bool get _isEditing => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final existing = ref.read(todoByIdProvider(widget.id!));
      if (existing != null) {
        _titleController.text = existing.title;
        _noteController.text = existing.note;
        _dueDate = existing.dueDate;
        _initialized = true;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final notifier = ref.read(todosProvider.notifier);
    if (_isEditing) {
      notifier.updateTodo(
        id: widget.id!,
        title: title,
        note: _noteController.text,
        dueDate: _dueDate,
      );
    } else {
      notifier.addTodo(
        title: title,
        note: _noteController.text,
        dueDate: _dueDate,
      );
    }

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _delete() {
    if (!_isEditing) return;
    deleteTodoWithUndo(context: context, ref: ref, id: widget.id!);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final existing = _isEditing ? ref.watch(todoByIdProvider(widget.id!)) : null;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    if (_isEditing && existing == null && !_initialized) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/'),
          ),
          title: const Text('Todo Details'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Todo not found', style: tt.titleMedium),
                const SizedBox(height: AppSpacing.m),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to My Tasks'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(_isEditing ? 'Edit Todo' : 'New Todo'),
        actions: [
          if (_isEditing && existing != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.m),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: existing.isCompleted
                      ? cs.primaryContainer
                      : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  existing.isCompleted ? 'Completed' : 'Pending',
                  style: tt.labelMedium?.copyWith(
                    color: existing.isCompleted
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              autofocus: !_isEditing,
              maxLines: 1,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'What needs to get done?',
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              controller: _noteController,
              minLines: 4,
              maxLines: 8,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Add details or reminders...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickDueDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Due date (optional)',
                  prefixIcon: const Icon(Icons.calendar_today_outlined),
                  suffixIcon: _dueDate == null
                      ? null
                      : IconButton(
                          tooltip: 'Clear due date',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _dueDate = null),
                        ),
                ),
                child: Text(
                  _dueDate == null ? 'Tap to select a date' : _dueDate!.shortDate,
                  style: tt.bodyLarge?.copyWith(
                    color: _dueDate == null
                        ? cs.onSurfaceVariant
                        : cs.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            Row(
              children: [
                if (_isEditing) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                ],
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _titleController,
                    builder: (context, value, _) {
                      final canSave = value.text.trim().isNotEmpty;
                      return FilledButton.icon(
                        onPressed: canSave ? _save : null,
                        icon: const Icon(Icons.check),
                        label: const Text('Save'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
