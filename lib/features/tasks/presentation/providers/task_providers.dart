import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_task_detail_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/update_task_status_usecase.dart';
import '../notifiers/add_task_notifier.dart';
import '../notifiers/task_list_notifier.dart';
import '../notifiers/task_ui_notifier.dart';

// Infrastructure

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(
    dio: DioClient.instance.dio,
    prefs: ref.watch(sharedPreferencesProvider),
  );
});

// Use cases

final getTasksUseCaseProvider = Provider(
  (ref) => GetTasksUseCase(ref.watch(taskRepositoryProvider)),
);

final getTaskDetailUseCaseProvider = Provider(
  (ref) => GetTaskDetailUseCase(ref.watch(taskRepositoryProvider)),
);

final createTaskUseCaseProvider = Provider(
  (ref) => CreateTaskUseCase(ref.watch(taskRepositoryProvider)),
);

final updateTaskStatusUseCaseProvider = Provider(
  (ref) => UpdateTaskStatusUseCase(ref.watch(taskRepositoryProvider)),
);

final deleteTaskUseCaseProvider = Provider(
  (ref) => DeleteTaskUseCase(ref.watch(taskRepositoryProvider)),
);

// Domain state

// State async list task
final taskListProvider =
    AsyncNotifierProvider<TaskListNotifier, List<TaskEntity>>(
  TaskListNotifier.new,
);

// State detail task berdasarkan ID
final taskDetailProvider =
    FutureProvider.autoDispose.family<TaskEntity, String>((ref, id) async {
  final tasks = ref.watch(taskListProvider).valueOrNull ?? [];
  final cached = tasks.where((t) => t.id == id).firstOrNull;
  if (cached != null) return cached;
  return ref.read(getTaskDetailUseCaseProvider).call(id);
});

// Derived state untuk kalkulasi statistik task
final taskStatsProvider = Provider<TaskStats>((ref) {
  final tasks = ref.watch(taskListProvider).valueOrNull ?? [];
  final done = tasks.where((t) => t.isDone).length;
  return TaskStats(
    total: tasks.length,
    done: done,
    pending: tasks.length - done,
    progress: tasks.isEmpty ? 0.0 : done / tasks.length,
  );
});

// Set ID task yang sedang di-update statusnya (untuk loading per card)
final taskUpdatingProvider =
    NotifierProvider<TaskUiNotifier, Set<String>>(TaskUiNotifier.new);

// Jumlah task yang tampil untuk pagination
final taskVisibleCountProvider =
    NotifierProvider<TaskVisibleCountNotifier, int>(
  TaskVisibleCountNotifier.new,
);

// State submit form tambah task
final addTaskProvider =
    AsyncNotifierProvider<AddTaskNotifier, void>(AddTaskNotifier.new);

// State toggle status task
final toggleTaskStatusProvider =
    AsyncNotifierProvider<ToggleTaskStatusNotifier, void>(
  ToggleTaskStatusNotifier.new,
);

// State delete task
final deleteTaskProvider =
    AsyncNotifierProvider<DeleteTaskNotifier, void>(
  DeleteTaskNotifier.new,
);

// Models

// Model data statistik task
class TaskStats {
  const TaskStats({
    required this.total,
    required this.done,
    required this.pending,
    required this.progress,
  });

  final int total;
  final int done;
  final int pending;
  final double progress;
}
