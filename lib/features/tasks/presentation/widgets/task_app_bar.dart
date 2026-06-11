import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_providers.dart';
import 'stat_chip.dart';

class TaskAppBar extends ConsumerWidget {
  const TaskAppBar({super.key, this.tasks});

  final List<TaskEntity>? tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasStats = tasks != null && tasks!.isNotEmpty;

    return SliverAppBar(
      expandedHeight: hasStats ? 210 : 64,
      pinned: true,
      title: Row(
        children: [
          Image.asset(AppAssets.logo, width: 28, height: 28),
          const SizedBox(width: 8),
          const Text(
            'My Tasks',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => ref.read(taskListProvider.notifier).refresh(),
        ),
      ],
      flexibleSpace: hasStats
          ? FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _StatsHeader(totalCount: tasks!.length),
            )
          : null,
    );
  }
}

class _StatsHeader extends ConsumerWidget {
  const _StatsHeader({required this.totalCount});

  final int totalCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(taskStatsProvider);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${(stats.progress * 100).round()}% completed',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${stats.done} / ${stats.total}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: stats.progress,
                  minHeight: 6,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatChip(label: 'Total',   count: stats.total,   color: AppColors.primary, bg: const Color(0xFFEEF0FF)),
                  const SizedBox(width: 8),
                  StatChip(label: 'Done',    count: stats.done,    color: AppColors.done,    bg: AppColors.doneBg),
                  const SizedBox(width: 8),
                  StatChip(label: 'Pending', count: stats.pending, color: AppColors.pending, bg: AppColors.pendingBg),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
