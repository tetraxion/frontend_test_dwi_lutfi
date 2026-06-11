import 'package:flutter/material.dart';

import '../../features/tasks/domain/entities/task_entity.dart';
import '../theme/app_colors.dart';

enum StatusBadgeSize { small, large }

// Badge/pill status untuk Done (hijau) atau Pending (kuning)
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.size = StatusBadgeSize.small,
  });

  final TaskStatus status;
  final StatusBadgeSize size;

  bool get _isDone => status == TaskStatus.done;
  Color get _color => _isDone ? AppColors.done : AppColors.pending;
  Color get _bg    => _isDone ? AppColors.doneBg : AppColors.pendingBg;

  @override
  Widget build(BuildContext context) {
    final isLarge = size == StatusBadgeSize.large;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 12 : 8,
        vertical: isLarge ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dot(color: _color, size: isLarge ? 7 : 5),
          const SizedBox(width: 5),
          Text(
            _isDone ? 'Done' : 'Pending',
            style: TextStyle(
              color: _color,
              fontSize: isLarge ? 13 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
