import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';

// Shared test fixtures — single source of truth for test data.

final tNow = DateTime(2024, 6, 1, 10, 0);

final tTaskPending = TaskEntity(
  id: 'task-1',
  title: 'Write unit tests',
  description: 'Cover all use cases with table-driven tests.',
  status: TaskStatus.pending,
  createdAt: tNow,
  updatedAt: tNow,
);

final tTaskDone = TaskEntity(
  id: 'task-2',
  title: 'Design database schema',
  description: 'Draft the ER diagram.',
  status: TaskStatus.done,
  createdAt: tNow.subtract(const Duration(hours: 2)),
  updatedAt: tNow.subtract(const Duration(hours: 1)),
);

final tTaskList = [tTaskPending, tTaskDone];
