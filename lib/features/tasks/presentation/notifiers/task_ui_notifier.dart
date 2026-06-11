import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';

// Tracking ID task yang sedang di-update biar loading spinner muncul per card
class TaskUiNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void startUpdating(String id) => state = {...state, id};
  void stopUpdating(String id)  => state = {...state}..remove(id);
}

// State pagination client-side
class TaskVisibleCountNotifier extends Notifier<int> {
  static const _pageSize = 10;

  @override
  int build() => _pageSize;

  void loadMore(int total) {
    if (state < total) state = (state + _pageSize).clamp(0, total);
  }

  void reset(int total) => state = _pageSize.clamp(0, total);
}

// State notifier buat handle toggle status task
class ToggleTaskStatusNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> toggle(TaskEntity task) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(taskListProvider.notifier).toggleStatus(task),
    );
  }
}

// State notifier buat handle delete task
class DeleteTaskNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> delete(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(deleteTaskUseCaseProvider).call(id);
      ref.read(taskListProvider.notifier).removeLocal(id);
    });
  }
}
