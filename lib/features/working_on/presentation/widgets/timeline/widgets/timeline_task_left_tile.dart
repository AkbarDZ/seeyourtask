import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/badges/task_handlers_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import '../timeline_calendar_math.dart';

class TimelineTaskLeftTile extends StatelessWidget {
  final TaskCardModel task;
  final String stageTitle;
  final bool isDoneStage;
  final bool needsReviewerWarning;
  final VoidCallback onTap;

  const TimelineTaskLeftTile({
    super.key,
    required this.task,
    required this.stageTitle,
    this.isDoneStage = false,
    this.needsReviewerWarning = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = isDoneStage || stageTitle.toLowerCase().contains('done');
    final hasRedAlert =
        task.isOverdue(isDone: isDone) || task.isFinishedLate(isDone: isDone);

    return Container(
      width: TimelineCalendarMath.leftColumnWidth,
      height: TimelineCalendarMath.rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.darkTealSlate,
        border: Border(
          right: BorderSide(color: AppColors.cardBorder, width: 1.5),
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                _TimelineIssueIcon(type: task.issueType),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.deepMidnight,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isDone
                          ? AppColors.featureColor.withAlpha(120)
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Text(
                    stageTitle,
                    style: TextStyle(
                      color: isDone ? AppColors.featureColor : AppColors.mutedSilver,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (hasRedAlert) ...[
                  const SizedBox(width: 4),
                  Tooltip(
                    message: task.isFinishedLate(isDone: isDone)
                        ? 'Finished Late'
                        : 'Past Due',
                    child: const Icon(
                      Icons.schedule_rounded,
                      size: 12,
                      color: AppColors.urgentRed,
                    ),
                  ),
                ],
                if (needsReviewerWarning) ...[
                  const SizedBox(width: 4),
                  const Tooltip(
                    message: 'Needs Reviewer (Reporter / Watcher)',
                    child: Icon(
                      Icons.flag_rounded,
                      size: 12,
                      color: AppColors.highOrange,
                    ),
                  ),
                ],
                const Spacer(),
                TaskHandlersBadge(
                  names: task.effectiveHandledByNames,
                  radius: 7,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineIssueIcon extends StatelessWidget {
  final IssueType type;

  const _TimelineIssueIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case IssueType.bug:
        return const Icon(Icons.bug_report_rounded, size: 11, color: AppColors.bugColor);
      case IssueType.story:
        return const Icon(Icons.bookmark_rounded, size: 11, color: AppColors.featureColor);
      case IssueType.epic:
        return const Icon(Icons.flash_on_rounded, size: 11, color: AppColors.epicColor);
      case IssueType.task:
        return const Icon(Icons.check_box_outlined, size: 11, color: AppColors.electricTeal);
    }
  }
}
