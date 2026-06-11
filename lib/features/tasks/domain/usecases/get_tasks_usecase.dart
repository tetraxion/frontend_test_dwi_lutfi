import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

// Usecase untuk mendapatkan daftar semua task
class GetTasksUseCase {
  const GetTasksUseCase(this._repository);

  final TaskRepository _repository;

  Future<List<TaskEntity>> call() => _repository.getTasks();
}
