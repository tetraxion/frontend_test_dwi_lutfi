import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';
import 'pagination_footer.dart';
import 'task_app_bar.dart';
import 'task_card_wrapper.dart';


class TaskListView extends ConsumerWidget {
  const TaskListView({super.key, required this.tasks});

  final List<TaskEntity> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<void>>(toggleTaskStatusProvider, (_, next) {
      next.whenOrNull(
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

    ref.listen<AsyncValue<void>>(deleteTaskProvider, (_, next) {
      next.whenOrNull(
        data: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Task deleted successfully!'),
                ],
              ),
              backgroundColor: AppColors.done,
            ),
          );
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        },
      );
    });

    if (tasks.isEmpty) {
      return CustomScrollView(
        slivers: [
          TaskAppBar(tasks: tasks),
          const SliverFillRemaining(
            child: EmptyStateWidget(
              title: 'No tasks yet',
              subtitle: 'Tap the button below to create your first task.',
            ),
          ),
        ],
      );
    }

    final visibleCount = ref.watch(taskVisibleCountProvider);
    final visible      = tasks.take(visibleCount).toList();
    final hasMore      = visibleCount < tasks.length;

    return RefreshIndicator(
      onRefresh: () => ref.read(taskListProvider.notifier).refresh(),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 200) {
            ref.read(taskVisibleCountProvider.notifier).loadMore(tasks.length);
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            TaskAppBar(tasks: tasks),
            SliverPadding(
              padding: const EdgeInsets.only(top: 4, bottom: 100),
              sliver: SliverList.builder(
                itemCount: visible.length + 1,
                itemBuilder: (context, i) {
                  if (i == visible.length) {
                    return PaginationFooter(
                      hasMore: hasMore,
                      loaded: visible.length,
                      total: tasks.length,
                    );
                  }
                  final task = visible[i];
                  return TaskCardWrapper(task: task);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


