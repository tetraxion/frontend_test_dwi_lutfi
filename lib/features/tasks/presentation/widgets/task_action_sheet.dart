import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';

class TaskActionSheet extends ConsumerWidget {
  const TaskActionSheet({
    super.key,
    required this.task,
    required this.onConfirmDelete,
  });

  final TaskEntity task;
  final VoidCallback onConfirmDelete;

  static void show(
    BuildContext context, {
    required TaskEntity task,
    required VoidCallback onConfirmDelete,
    required WidgetRef ref,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => TaskActionSheet(
        task: task,
        onConfirmDelete: onConfirmDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                task.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            // Ubah Status tile
            ListTile(
              leading: Icon(
                task.isDone
                    ? Icons.radio_button_unchecked_rounded
                    : Icons.check_circle_outline_rounded,
                color: task.isDone ? Colors.grey : AppColors.done,
              ),
              title: Text(task.isDone ? 'Mark as Pending' : 'Mark as Done'),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(toggleTaskStatusProvider.notifier).toggle(task);
              },
            ),
            // Hapus Task tile
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
              title: Text(
                'Delete Task',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: () {
                Navigator.of(context).pop();
                onConfirmDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
