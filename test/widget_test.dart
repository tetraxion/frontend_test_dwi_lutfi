import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_tracker_app/features/tasks/presentation/pages/task_list_page.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';
import 'package:task_tracker_app/features/tasks/presentation/providers/task_providers.dart';

import 'helpers/mock_task_repository.dart';
import 'helpers/task_fixtures.dart';

void main() {
  late MockTaskRepository mockRepo;

  setUpAll(() {
    registerFallbackValue(TaskStatus.pending);
  });

  setUp(() {
    mockRepo = MockTaskRepository();
    // Return the task list so TaskListPage renders data instead of hitting network
    when(() => mockRepo.getTasks()).thenAnswer((_) async => tTaskList);
  });

  testWidgets('App renders TaskListPage AppBar with correct title',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: TaskListPage()),
      ),
    );

    // First frame: loading state
    expect(find.text('My Tasks'), findsOneWidget);

    // Settle all async work (provider fetch)
    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
  });

  testWidgets('App shows task titles after data loads', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: TaskListPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(tTaskPending.title), findsOneWidget);
    expect(find.text(tTaskDone.title), findsOneWidget);
  });

  testWidgets('App shows empty state when task list is empty', (tester) async {
    when(() => mockRepo.getTasks()).thenAnswer((_) async => []);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: TaskListPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No tasks yet'), findsOneWidget);
  });
}
