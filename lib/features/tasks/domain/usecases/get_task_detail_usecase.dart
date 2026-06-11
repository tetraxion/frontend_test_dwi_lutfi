import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

// Usecase untuk mendapatkan detail task berdasarkan ID
class GetTaskDetailUseCase {
  const GetTaskDetailUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(String id) => _repository.getTaskById(id);
}
