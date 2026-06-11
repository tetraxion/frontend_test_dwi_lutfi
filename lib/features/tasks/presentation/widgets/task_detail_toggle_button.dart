import 'package:flutter/material.dart';

import '../../domain/entities/task_entity.dart';

class TaskDetailToggleButton extends StatelessWidget {
  const TaskDetailToggleButton({
    super.key,
    required this.task,
    required this.isUpdating,
    required this.accentColor,
    required this.onPressed,
  });

  final TaskEntity task;
  final bool isUpdating;
  final Color accentColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isUpdating) {
      return const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(task.isDone
          ? Icons.radio_button_unchecked_rounded
          : Icons.check_circle_rounded),
      label: Text(task.isDone ? 'Mark as Pending' : 'Mark as Done'),
      style: FilledButton.styleFrom(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
