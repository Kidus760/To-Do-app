import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';

class TasksNotifier extends Notifier<List<Task>> {
  int _nextId = 1;

  @override
  List<Task> build() => const [];

  void addTask({required String title, String description = ''}) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;

    final task = Task(
      id: '${_nextId++}',
      title: cleanTitle,
      description: description.trim(),
    );

    state = [task, ...state];
  }

  void toggleTask(String id) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(isCompleted: !task.isCompleted)
        else
          task,
    ];
  }

  void deleteTask(String id) {
    state = [
      for (final task in state)
        if (task.id != id) task,
    ];
  }
}

final tasksProvider =
    NotifierProvider<TasksNotifier, List<Task>>(TasksNotifier.new);

final taskByIdProvider = Provider.family<Task?, String>((ref, id) {
  final tasks = ref.watch(tasksProvider);
  for (final task in tasks) {
    if (task.id == id) return task;
  }
  return null;
});
