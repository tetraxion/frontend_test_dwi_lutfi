import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import '../pages/task_detail_page.dart';
import '../providers/task_providers.dart';
import 'task_action_sheet.dart';
import 'task_card.dart';

class TaskCardWrapper extends ConsumerWidget {
  const TaskCardWrapper({super.key, required this.task});

  final TaskEntity task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(
      taskUpdatingProvider.select((ids) => ids.contains(task.id)),
    );

    Future<void> confirmDelete() async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirm == true && context.mounted) {
        ref.read(deleteTaskProvider.notifier).delete(task.id);
      }
    }

    void showActionMenu() {
      TaskActionSheet.show(
        context,
        task: task,
        onConfirmDelete: confirmDelete,
        ref: ref,
      );
    }

    return TaskCard(
      task: task,
      isUpdating: isUpdating,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TaskDetailPage(taskId: task.id)),
      ),
      onToggleStatus: () =>
          ref.read(toggleTaskStatusProvider.notifier).toggle(task),
      onLongPress: showActionMenu,
    );
  }
}
