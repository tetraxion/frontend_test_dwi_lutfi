import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/update_task_status_usecase.dart';
import '../providers/task_providers.dart';

// State notifier untuk list task utama (ambil data, refresh, tambah, & toggle status)
class TaskListNotifier extends AsyncNotifier<List<TaskEntity>> {
  @override
  Future<List<TaskEntity>> build() => _fetch();

  Future<List<TaskEntity>> _fetch() =>
      ref.read(getTasksUseCaseProvider).call();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    final task = await ref.read(createTaskUseCaseProvider).call(
          CreateTaskParams(title: title, description: description),
        );
    state = state.whenData((list) => [task, ...list]);
  }

  void removeLocal(String id) {
    state = state.whenData((list) => list.where((t) => t.id != id).toList());
  }

  Future<void> toggleStatus(TaskEntity task) async {
    ref.read(taskUpdatingProvider.notifier).startUpdating(task.id);
    try {
      final newStatus = task.isDone ? TaskStatus.pending : TaskStatus.done;
      final updated = await ref.read(updateTaskStatusUseCaseProvider).call(
            UpdateTaskStatusParams(id: task.id, status: newStatus),
          );
      state = state.whenData(
        (list) => list.map((t) => t.id == updated.id ? updated : t).toList(),
      );
    } finally {
      ref.read(taskUpdatingProvider.notifier).stopUpdating(task.id);
    }
  }
}
