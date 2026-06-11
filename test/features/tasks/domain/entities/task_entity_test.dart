import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';

import '../../../../helpers/task_fixtures.dart';

void main() {
  group('TaskEntity', () {
    test('isDone returns true when status is done', () {
      expect(tTaskDone.isDone, isTrue);
    });

    test('isDone returns false when status is pending', () {
      expect(tTaskPending.isDone, isFalse);
    });

    test('copyWith updates only specified fields', () {
      final updated = tTaskPending.copyWith(status: TaskStatus.done);

      expect(updated.status, TaskStatus.done);
      expect(updated.id, tTaskPending.id);
      expect(updated.title, tTaskPending.title);
      expect(updated.description, tTaskPending.description);
    });

    test('copyWith without args returns equivalent entity', () {
      final copy = tTaskPending.copyWith();

      expect(copy.id, tTaskPending.id);
      expect(copy.title, tTaskPending.title);
      expect(copy.status, tTaskPending.status);
    });
  });
}
