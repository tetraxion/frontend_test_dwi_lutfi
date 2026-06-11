import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_tracker_app/features/tasks/domain/usecases/get_tasks_usecase.dart';

import '../../../../helpers/mock_task_repository.dart';
import '../../../../helpers/task_fixtures.dart';

void main() {
  late MockTaskRepository mockRepo;
  late GetTasksUseCase useCase;

  setUp(() {
    mockRepo = MockTaskRepository();
    useCase = GetTasksUseCase(mockRepo);
  });

  group('GetTasksUseCase', () {
    test('returns task list from repository on success', () async {
      when(() => mockRepo.getTasks()).thenAnswer((_) async => tTaskList);

      final result = await useCase.call();

      expect(result, equals(tTaskList));
      verify(() => mockRepo.getTasks()).called(1);
    });

    test('propagates exception when repository throws', () async {
      when(() => mockRepo.getTasks()).thenThrow(Exception('network error'));

      expect(() => useCase.call(), throwsA(isA<Exception>()));
    });
  });
}
