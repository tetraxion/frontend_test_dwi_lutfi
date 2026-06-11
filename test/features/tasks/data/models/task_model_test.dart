import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_app/features/tasks/data/models/task_model.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';

import '../../../../helpers/task_fixtures.dart';

void main() {
  final tJson = {
    'id': 'task-1',
    'title': 'Write unit tests',
    'description': 'Cover all use cases with table-driven tests.',
    'status': 'pending',
    'created_at': '2024-06-01T10:00:00.000',
    'updated_at': '2024-06-01T10:00:00.000',
  };

  group('TaskModel.fromJson', () {
    test('parses all fields correctly', () {
      final model = TaskModel.fromJson(tJson);

      expect(model.id, 'task-1');
      expect(model.title, 'Write unit tests');
      expect(model.description, 'Cover all use cases with table-driven tests.');
      expect(model.status, TaskStatus.pending);
    });

    test('parses done status correctly', () {
      final json = {...tJson, 'status': 'done'};
      final model = TaskModel.fromJson(json);

      expect(model.status, TaskStatus.done);
    });
  });

  group('TaskModel.toJson', () {
    test('serializes all fields correctly', () {
      final model = TaskModel.fromJson(tJson);
      final result = model.toJson();

      expect(result['id'], 'task-1');
      expect(result['title'], 'Write unit tests');
      expect(result['status'], 'pending');
      expect(result['created_at'], isA<String>());
      expect(result['updated_at'], isA<String>());
    });

    test('round-trip fromJson -> toJson -> fromJson preserves data', () {
      final original = TaskModel.fromJson(tJson);
      final json = original.toJson();
      final restored = TaskModel.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.status, original.status);
    });
  });

  group('TaskModel.fromEntity', () {
    test('converts TaskEntity to TaskModel correctly', () {
      final model = TaskModel.fromEntity(tTaskPending);

      expect(model.id, tTaskPending.id);
      expect(model.title, tTaskPending.title);
      expect(model.status, tTaskPending.status);
    });
  });

  group('TaskStatus Data-Layer Mapping', () {
    test('parseTaskStatus parses string to status correctly', () {
      expect(parseTaskStatus('done'), TaskStatus.done);
      expect(parseTaskStatus('DONE'), TaskStatus.done);
      expect(parseTaskStatus('pending'), TaskStatus.pending);
      expect(parseTaskStatus('unknown'), TaskStatus.pending);
    });

    test('toApiString maps status to string correctly', () {
      expect(TaskStatus.done.toApiString(), 'done');
      expect(TaskStatus.pending.toApiString(), 'pending');
    });
  });
}
