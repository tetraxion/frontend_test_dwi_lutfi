import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';
import 'package:task_tracker_app/features/tasks/domain/usecases/create_task_usecase.dart';

import '../../../../helpers/mock_task_repository.dart';
import '../../../../helpers/task_fixtures.dart';

void main() {
  late MockTaskRepository mockRepo;
  late CreateTaskUseCase useCase;

  setUp(() {
    mockRepo = MockTaskRepository();
    useCase = CreateTaskUseCase(mockRepo);
  });

  group('CreateTaskUseCase', () {
    const params = CreateTaskParams(
      title: 'Write unit tests',
      description: 'Cover all use cases.',
    );

    test('returns created task on success', () async {
      when(
        () => mockRepo.createTask(
          title: params.title,
          description: params.description,
        ),
      ).thenAnswer((_) async => tTaskPending);

      final result = await useCase.call(params);

      expect(result, equals(tTaskPending));
      expect(result.status, TaskStatus.pending);
    });

    test('propagates exception when repository throws', () async {
      when(
        () => mockRepo.createTask(
          title: any(named: 'title'),
          description: any(named: 'description'),
        ),
      ).thenThrow(Exception('server error'));

      expect(() => useCase.call(params), throwsA(isA<Exception>()));
    });
  });
}
