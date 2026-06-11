import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_error_widget.dart';
import '../../../../core/widgets/app_loading_widget.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';
import '../widgets/section_label.dart';
import '../widgets/task_detail_description_box.dart';
import '../widgets/task_detail_hero_app_bar.dart';
import '../widgets/task_detail_meta_card.dart';
import '../widgets/task_detail_toggle_button.dart';

class TaskDetailPage extends ConsumerWidget {
  const TaskDetailPage({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailProvider(taskId));

    return Scaffold(
      body: taskAsync.when(
        loading: () => const CustomScrollView(
          slivers: [
            SliverAppBar(pinned: true, title: Text('Task Detail')),
            SliverFillRemaining(child: AppLoadingWidget()),
          ],
        ),
        error: (e, _) => CustomScrollView(
          slivers: [
            const SliverAppBar(pinned: true, title: Text('Task Detail')),
            SliverFillRemaining(
              child: AppErrorWidget(
                message: e.toString(),
                onRetry: () => ref.invalidate(taskDetailProvider(taskId)),
              ),
            ),
          ],
        ),
        data: (task) => _DetailView(task: task),
      ),
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.task});

  final TaskEntity task;

  Color get _accent => task.isDone ? AppColors.done : AppColors.pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen event update status task
    ref.listen<AsyncValue<void>>(toggleTaskStatusProvider, (_, next) {
      next.whenOrNull(
        data: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Status updated successfully!'),
                ],
              ),
              backgroundColor: AppColors.done,
            ),
          );
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
      );
    });

    // Listen event hapus task
    ref.listen<AsyncValue<void>>(deleteTaskProvider, (_, next) {
      next.whenOrNull(
        data: (_) {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      );
    });

    final isUpdating = ref.watch(
      taskUpdatingProvider.select((ids) => ids.contains(task.id)),
    );
    final theme = Theme.of(context);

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
                backgroundColor: theme.colorScheme.error,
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

    return CustomScrollView(
      slivers: [
        TaskDetailHeroAppBar(
          task: task,
          accentColor: _accent,
          onDelete: confirmDelete,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          sliver: SliverList.list(
            children: [
              SectionLabel(
                label: 'Description',
                icon: Icons.notes_rounded,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 10),
              TaskDetailDescriptionBox(text: task.description),
              const SizedBox(height: 24),
              SectionLabel(
                label: 'Details',
                icon: Icons.info_outline_rounded,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 10),
              TaskDetailMetaCard(task: task),
              const SizedBox(height: 36),
              TaskDetailToggleButton(
                task: task,
                isUpdating: isUpdating,
                accentColor: _accent,
                onPressed: () =>
                    ref.read(toggleTaskStatusProvider.notifier).toggle(task),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
