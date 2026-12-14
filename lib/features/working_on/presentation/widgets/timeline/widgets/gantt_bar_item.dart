import 'package:flutter/material.dart';
import 'package:seeyourtask/common/utils/app_date_picker_util.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import '../timeline_calendar_math.dart';

class GanttBarItem extends StatelessWidget {
  final TaskCardModel task;
  final TimelineCalendarMath math;
  final bool isDone;
  final bool canReschedule;
  final void Function(DateTime start, DateTime due) onReschedule;

  const GanttBarItem({
    super.key,
    required this.task,
    required this.math,
    required this.isDone,
    required this.canReschedule,
    required this.onReschedule,
  });

  Future<void> _handlePickDates(BuildContext context) async {
    if (!canReschedule) return;
    final now = DateTime.now();
    final start = task.startDate ?? now;
    final due = task.dueDate ?? start.add(const Duration(days: 3));

    final picked = await AppDatePickerUtil.pickDateRange(
      context,
      initialRange: DateTimeRange(start: start, end: due),
    );

    if (picked != null) {
      onReschedule(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDates = task.startDate != null && task.dueDate != null;

    final leftOffset = hasDates
        ? math.getOffsetForDate(task.startDate!)
        : math.todayOffset;
    final barWidth = hasDates
        ? math.getWidthForRange(task.startDate!, task.dueDate!)
        : TimelineCalendarMath.dayWidth * 3;

    final durationDays = hasDates
        ? (task.dueDate!.difference(task.startDate!).inDays + 1)
        : null;

    final hasRedAlert =
        task.isOverdue(isDone: isDone) || task.isFinishedLate(isDone: isDone);
    final barColor = hasRedAlert
        ? AppColors.urgentRed
        : (isDone
            ? AppColors.featureColor
            : (task.priority == TaskPriority.urgent
                ? AppColors.urgentRed
                : (task.priority == TaskPriority.high
                    ? AppColors.highOrange
                    : AppColors.electricTeal)));

    return Container(
      height: TimelineCalendarMath.rowHeight,
      width: math.totalTimelineWidth,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.cardBorder.withAlpha(60),
            width: 1,
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned.fill(
            child: Row(
              children: List.generate(math.totalDays, (i) {
                return Container(
                  width: TimelineCalendarMath.dayWidth,
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(
                        color: AppColors.cardBorder.withAlpha(40),
                        width: 1,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Positioned(
            left: math.todayOffset,
            top: 0,
            bottom: 0,
            child: Container(
              width: 1.5,
              color: AppColors.electricTeal.withAlpha(120),
            ),
          ),
          Positioned(
            left: leftOffset.clamp(0.0, math.totalTimelineWidth - 20),
            child: GestureDetector(
              onTap: canReschedule ? () => _handlePickDates(context) : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: barWidth.clamp(32.0, math.totalTimelineWidth),
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: barColor.withAlpha(hasDates ? 210 : 80),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: hasDates ? barColor : AppColors.mutedSilver,
                    width: 1,
                  ),
                  boxShadow: hasDates
                      ? [
                          BoxShadow(
                            color: barColor.withAlpha(60),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasDates
                            ? '${task.title} (${durationDays}d)'
                            : (canReschedule ? '+ Set period' : 'Unscheduled'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasDates
                              ? (isDone ? AppColors.deepMidnight : AppColors.offWhite)
                              : AppColors.mutedSilver,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (canReschedule)
                      const Icon(
                        Icons.edit_calendar_rounded,
                        size: 11,
                        color: AppColors.offWhite,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
