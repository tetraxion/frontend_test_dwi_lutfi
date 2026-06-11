import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_tracker_app/features/tasks/domain/usecases/delete_task_usecase.dart';

import '../../../../helpers/mock_task_repository.dart';

void main() {
  late MockTaskRepository mockRepo;
  late DeleteTaskUseCase useCase;

  setUp(() {
    mockRepo = MockTaskRepository();
    useCase = DeleteTaskUseCase(mockRepo);
  });

  group('DeleteTaskUseCase', () {
    test('calls repository.deleteTask with the correct id', () async {
      when(() => mockRepo.deleteTask(any())).thenAnswer((_) async {});

      await useCase.call('123');

      verify(() => mockRepo.deleteTask('123')).called(1);
    });

    test('propagates exception when repository throws', () async {
      when(() => mockRepo.deleteTask(any())).thenThrow(Exception('api error'));

      expect(() => useCase.call('123'), throwsA(isA<Exception>()));
    });
  });
}
