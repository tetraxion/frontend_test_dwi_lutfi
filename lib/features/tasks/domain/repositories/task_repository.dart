import '../entities/task_entity.dart';

// Kontrak repositori untuk data Task
abstract interface class TaskRepository {
  Future<List<TaskEntity>> getTasks();

  Future<TaskEntity> getTaskById(String id);

  Future<TaskEntity> createTask({
    required String title,
    required String description,
  });

  Future<TaskEntity> updateTaskStatus({
    required String id,
    required TaskStatus status,
  });

  Future<void> deleteTask(String id);
}
