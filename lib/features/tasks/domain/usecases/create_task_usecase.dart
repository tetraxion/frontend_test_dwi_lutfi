import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class CreateTaskParams {
  const CreateTaskParams({required this.title, required this.description});
  final String title;
  final String description;
}

// Usecase untuk membuat task baru
class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TaskRepository _repository;

  Future<TaskEntity> call(CreateTaskParams params) => _repository.createTask(
        title: params.title,
        description: params.description,
      );
}
