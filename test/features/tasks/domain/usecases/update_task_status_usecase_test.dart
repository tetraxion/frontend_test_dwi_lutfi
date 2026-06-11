import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';
import 'package:task_tracker_app/features/tasks/domain/usecases/update_task_status_usecase.dart';

import '../../../../helpers/mock_task_repository.dart';
import '../../../../helpers/task_fixtures.dart';

void main() {
  late MockTaskRepository mockRepo;
  late UpdateTaskStatusUseCase useCase;

  setUpAll(() {
    // Required by mocktail when using `any()` with enum types.
    registerFallbackValue(TaskStatus.pending);
  });

  setUp(() {
    mockRepo = MockTaskRepository();
    useCase = UpdateTaskStatusUseCase(mockRepo);
  });

  group('UpdateTaskStatusUseCase', () {
    test('marks pending task as done', () async {
      final doneTask = tTaskPending.copyWith(status: TaskStatus.done);
      final params = UpdateTaskStatusParams(
        id: tTaskPending.id,
        status: TaskStatus.done,
      );

      when(
        () => mockRepo.updateTaskStatus(
          id: tTaskPending.id,
          status: TaskStatus.done,
        ),
      ).thenAnswer((_) async => doneTask);

      final result = await useCase.call(params);

      expect(result.status, TaskStatus.done);
      expect(result.id, tTaskPending.id);
    });

    test('marks done task as pending', () async {
      final pendingTask = tTaskDone.copyWith(status: TaskStatus.pending);
      final params = UpdateTaskStatusParams(
        id: tTaskDone.id,
        status: TaskStatus.pending,
      );

      when(
        () => mockRepo.updateTaskStatus(
          id: tTaskDone.id,
          status: TaskStatus.pending,
        ),
      ).thenAnswer((_) async => pendingTask);

      final result = await useCase.call(params);

      expect(result.status, TaskStatus.pending);
    });

    test('propagates exception when repository throws', () async {
      when(
        () => mockRepo.updateTaskStatus(
          id: any(named: 'id'),
          status: any(named: 'status'),
        ),
      ).thenThrow(Exception('not found'));

      expect(
        () => useCase.call(
          UpdateTaskStatusParams(id: 'bad-id', status: TaskStatus.done),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
