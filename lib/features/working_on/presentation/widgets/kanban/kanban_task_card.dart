import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_handlers_badge.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/code_review_warning_banner.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/task_locked_banner.dart';

class KanbanTaskCard extends StatelessWidget {
  final TaskCardModel task;
  final VoidCallback onTap;
  final VoidCallback? onAdvance;
  final VoidCallback? onRegress;
  final bool canMove;
  final bool isDone;
  final bool needsReviewerWarning;

  const KanbanTaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.onAdvance,
    this.onRegress,
    this.canMove = true,
    this.isDone = false,
    this.needsReviewerWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue(isDone: isDone);
    final isLateDone = task.isFinishedLate(isDone: isDone);
    final hasRedAlert = isOverdue || isLateDone;
    final showDeadline = task.dueDate != null || isLateDone;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasRedAlert
              ? AppColors.urgentRed.withAlpha(210)
              : (needsReviewerWarning
                  ? AppColors.highOrange.withAlpha(190)
                  : AppColors.cardBorder),
          width: (hasRedAlert || needsReviewerWarning) ? 1.4 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IssueTypeBadge(issueType: task.issueType),
                    const SizedBox(width: 6),
                    PriorityBadge(priority: task.priority, showIcon: false),
                    const Spacer(),
                    if (task.storyPoints != null)
                      Text(
                        '${task.storyPoints}pt',
                        style: const TextStyle(
                          color: AppColors.softAqua,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (task.isLocked ||
                    needsReviewerWarning ||
                    showDeadline ||
                    task.isClientRequest) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (task.isClientRequest)
                        const ClientOriginBadge(compact: true),
                      if (showDeadline)
                        TaskDeadlineBadge(
                          task: task,
                          isDone: isDone,
                          compact: true,
                        ),
                      if (task.isLocked)
                        const TaskLockedChip(compact: true)
                      else if (needsReviewerWarning)
                        const CodeReviewFlagChip(compact: true),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (task.checklistTotal > 0) ...[
                      const Icon(
                        Icons.check_box_outlined,
                        size: 12,
                        color: AppColors.mutedSilver,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.checklistCompleted}/${task.checklistTotal}',
                        style: const TextStyle(
                          color: AppColors.mutedSilver,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    TaskHandlersBadge(
                      names: task.effectiveHandledByNames,
                      radius: 9,
                    ),
                    const Spacer(),
                    if (!canMove) ...[
                      Tooltip(
                        message: task.isLocked
                            ? 'Completed task locked by Admin'
                            : 'Watch only: no edit permissions',
                        child: Icon(
                          task.isLocked ? Icons.lock_rounded : Icons.visibility_outlined,
                          size: 14,
                          color: task.isLocked ? AppColors.softAqua : AppColors.mutedSilver,
                        ),
                      ),
                    ] else ...[
                      if (onRegress != null) ...[
                        InkWell(
                          onTap: onRegress,
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.darkTealSlate,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              size: 13,
                              color: AppColors.softAqua,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (onAdvance != null)
                        InkWell(
                          onTap: onAdvance,
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.darkTealSlate,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 13,
                              color: AppColors.softAqua,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
