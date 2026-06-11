import 'package:flutter/material.dart';

import '../../../../core/utils/datetime_extension.dart';
import '../../domain/entities/task_entity.dart';
import 'meta_tile.dart';

class TaskDetailMetaCard extends StatelessWidget {
  const TaskDetailMetaCard({super.key, required this.task});

  final TaskEntity task;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          MetaTile(
            icon: Icons.fingerprint_rounded,
            label: 'Task ID',
            value: task.id,
            iconColor: Colors.deepPurple.shade300,
          ),
          Divider(height: 1, color: Colors.grey.shade100),
          MetaTile(
            icon: Icons.calendar_today_rounded,
            label: 'Created',
            value: task.createdAt.toAppFormat(),
            iconColor: Colors.blue.shade300,
          ),
          Divider(height: 1, color: Colors.grey.shade100),
          MetaTile(
            icon: Icons.update_rounded,
            label: 'Last updated',
            value: task.updatedAt.toAppFormat(),
            iconColor: Colors.teal.shade300,
          ),
        ],
      ),
    );
  }
}
