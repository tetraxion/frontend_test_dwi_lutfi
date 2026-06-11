import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_app/features/tasks/domain/entities/task_entity.dart';
import 'package:task_tracker_app/features/tasks/presentation/widgets/task_card.dart';

import '../../helpers/task_fixtures.dart';

void main() {
  Widget buildCard({
    TaskEntity? task,
    VoidCallback? onTap,
    VoidCallback? onToggle,
    VoidCallback? onLongPress,
    bool isUpdating = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TaskCard(
          task: task ?? tTaskPending,
          onTap: onTap ?? () {},
          onToggleStatus: onToggle ?? () {},
          onLongPress: onLongPress ?? () {},
          isUpdating: isUpdating,
        ),
      ),
    );
  }

  group('TaskCard', () {
    testWidgets('renders task title and description', (tester) async {
      await tester.pumpWidget(buildCard());

      expect(find.text(tTaskPending.title), findsOneWidget);
      expect(find.text(tTaskPending.description), findsOneWidget);
    });

    testWidgets('shows Pending badge for pending task', (tester) async {
      await tester.pumpWidget(buildCard());

      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('shows Done badge for done task', (tester) async {
      await tester.pumpWidget(buildCard(task: tTaskDone));

      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('calls onTap when card body is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildCard(onTap: () => tapped = true));

      // Tap the InkWell (card body), not the toggle icon
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('calls onToggleStatus when status icon is tapped',
        (tester) async {
      var toggled = false;
      await tester.pumpWidget(buildCard(onToggle: () => toggled = true));

      // The toggle is the radio_button_unchecked icon for pending tasks
      await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded));
      await tester.pump();

      expect(toggled, isTrue);
    });

    testWidgets('shows check_circle icon for done task', (tester) async {
      await tester.pumpWidget(buildCard(task: tTaskDone));

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('shows CircularProgressIndicator when isUpdating is true',
        (tester) async {
      await tester.pumpWidget(buildCard(isUpdating: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Toggle icon should be hidden while updating
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsNothing);
    });

    testWidgets('applies strikethrough to title for done task', (tester) async {
      await tester.pumpWidget(buildCard(task: tTaskDone));

      final textWidget = tester.widget<Text>(find.text(tTaskDone.title));
      expect(
        textWidget.style?.decoration,
        TextDecoration.lineThrough,
      );
    });

    testWidgets('calls onLongPress when card is long pressed', (tester) async {
      var longPressed = false;
      await tester.pumpWidget(buildCard(onLongPress: () => longPressed = true));

      await tester.longPress(find.byType(InkWell).first);
      await tester.pump();

      expect(longPressed, isTrue);
    });
  });
}
