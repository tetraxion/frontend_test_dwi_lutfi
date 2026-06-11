import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTaskStatusParams {
  const UpdateTaskStatusParams({required this.id, required this.status});
  final String id;
  final TaskStatus status;
}

// Usecase untuk memperbarui status task
class UpdateTaskStatusUseCase {
  const UpdateTaskStatusUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(UpdateTaskStatusParams params) =>
      _repository.updateTaskStatus(id: params.id, status: params.status);
}
