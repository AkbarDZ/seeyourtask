import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class TaskDeadlineBadge extends StatelessWidget {
  final TaskCardModel task;
  final bool isDone;
  final bool compact;
  final bool showOnTimeWhenDone;

  const TaskDeadlineBadge({
    super.key,
    required this.task,
    required this.isDone,
    this.compact = false,
    this.showOnTimeWhenDone = false,
  });

  @override
  Widget build(BuildContext context) {
    final finishedLate = task.isFinishedLate(isDone: isDone);
    if (task.dueDate == null && !finishedLate) {
      return const SizedBox.shrink();
    }

    if (finishedLate) {
      return _BadgePill(
        icon: Icons.flag_rounded,
        label: compact ? 'Finished Late' : 'Finished Late • Past Deadline',
        color: AppColors.urgentRed,
        fillAlpha: 34,
        borderAlpha: 190,
        compact: compact,
      );
    }

    if (isDone) {
      if (!showOnTimeWhenDone) return const SizedBox.shrink();
      return _BadgePill(
        icon: Icons.check_circle_outline_rounded,
        label: compact ? 'On Time' : 'Completed On Time',
        color: AppColors.featureColor,
        fillAlpha: 26,
        borderAlpha: 150,
        compact: compact,
      );
    }

    if (task.isOverdue(isDone: false)) {
      final overdueDays = -(task.daysUntilDue ?? -1);
      return _BadgePill(
        icon: Icons.warning_amber_rounded,
        label: compact ? 'Past Due (${overdueDays}d)' : 'Past Due • ${overdueDays}d overdue',
        color: AppColors.urgentRed,
        fillAlpha: 34,
        borderAlpha: 200,
        compact: compact,
      );
    }

    if (task.isDueToday(isDone: false)) {
      return _BadgePill(
        icon: Icons.schedule_rounded,
        label: 'Due Today',
        color: AppColors.highOrange,
        fillAlpha: 30,
        borderAlpha: 180,
        compact: compact,
      );
    }

    final days = task.daysUntilDue ?? 0;
    return _BadgePill(
      icon: Icons.event_outlined,
      label: 'Due in ${days}d',
      color: AppColors.mutedSilver,
      fillAlpha: 18,
      borderAlpha: 90,
      compact: compact,
      backgroundColor: AppColors.deepMidnight,
    );
  }
}

class _BadgePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final int fillAlpha;
  final int borderAlpha;
  final bool compact;
  final Color? backgroundColor;

  const _BadgePill({
    required this.icon,
    required this.label,
    required this.color,
    required this.fillAlpha,
    required this.borderAlpha,
    required this.compact,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withAlpha(fillAlpha),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(borderAlpha)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 10.5 : 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

