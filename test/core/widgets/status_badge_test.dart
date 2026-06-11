import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_app/core/widgets/status_badge.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';

void main() {
  Widget buildBadge(TaskStatus status) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: StatusBadge(status: status)),
      ),
    );
  }

  group('StatusBadge', () {
    testWidgets('shows "Done" label when status is done', (tester) async {
      await tester.pumpWidget(buildBadge(TaskStatus.done));

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Pending'), findsNothing);
    });

    testWidgets('shows "Pending" label when status is pending', (tester) async {
      await tester.pumpWidget(buildBadge(TaskStatus.pending));

      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Done'), findsNothing);
    });
  });
}
