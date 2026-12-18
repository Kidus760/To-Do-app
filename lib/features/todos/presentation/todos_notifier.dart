import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_domain/todo_domain.dart';

class TodosNotifier extends Notifier<List<Todo>> {
  int _nextId = 1;

  @override
  List<Todo> build() => const [];

  void addTodo({
    required String title,
    String note = '',
    DateTime? dueDate,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    final todo = Todo(
      id: '${_nextId++}',
      title: cleanTitle,
      note: note.trim(),
      dueDate: dueDate,
    );

    state = [todo, ...state];
  }

  void updateTodo({
    required String id,
    required String title,
    String note = '',
    DateTime? dueDate,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(
            title: cleanTitle,
            note: note.trim(),
            dueDate: dueDate,
            clearDueDate: dueDate == null,
          )
        else
          todo,
    ];
  }

  void toggleTodo(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ];
  }

  ({Todo todo, int index})? deleteTodo(String id) {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return null;

    final removed = state[index];
    state = [
      for (var i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
    return (todo: removed, index: index);
  }

  void restoreTodo(Todo todo, {int index = 0}) {
    if (state.any((t) => t.id == todo.id)) return;
    final targetIndex = index.clamp(0, state.length);
    final next = [...state];
    next.insert(targetIndex, todo);
    state = next;
  }
}

final todosProvider =
    NotifierProvider<TodosNotifier, List<Todo>>(TodosNotifier.new);

final todoByIdProvider = Provider.family<Todo?, String>((ref, id) {
  final todos = ref.watch(todosProvider);
  for (final todo in todos) {
    if (todo.id == id) return todo;
  }
  return null;
});
