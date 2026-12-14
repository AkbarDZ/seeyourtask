import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_handlers_badge.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/code_review_warning_banner.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/task_locked_banner.dart';

class HomeTaskTile extends StatelessWidget {
  final TaskCardModel task;
  final VoidCallback onTap;

  const HomeTaskTile({
    super.key,
    required this.task,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final isDone = state.isDoneList(task.listId);
    final stageTitle = state.getStageTitle(task.listId);
    final needsReviewer = state.taskNeedsReviewerWarning(task);
    final hasRedAlert =
        task.isOverdue(isDone: isDone) || task.isFinishedLate(isDone: isDone);

    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      borderColor: hasRedAlert
          ? AppColors.urgentRed.withAlpha(205)
          : (needsReviewer
              ? AppColors.highOrange.withAlpha(190)
              : AppColors.cardBorder),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IssueTypeBadge(issueType: task.issueType),
              const SizedBox(width: 6),
              PriorityBadge(priority: task.priority, showIcon: false),
              const Spacer(),
              TaskDeadlineBadge(
                task: task,
                isDone: isDone,
                compact: true,
                showOnTimeWhenDone: true,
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
              fontSize: 13.5,
            ),
          ),
          if (task.isLocked || needsReviewer || task.isClientRequest) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (task.isClientRequest)
                  const ClientOriginBadge(compact: true),
                if (task.isLocked) const TaskLockedChip(compact: true),
                if (needsReviewer) const CodeReviewFlagChip(compact: true),
              ],
            ),
          ],
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 11.5,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDone
                        ? AppColors.featureColor.withAlpha(110)
                        : AppColors.cardBorder,
                  ),
                ),
                child: Text(
                  stageTitle,
                  style: TextStyle(
                    color: isDone ? AppColors.featureColor : AppColors.softAqua,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              TaskHandlersBadge(names: task.effectiveHandledByNames, radius: 9),
            ],
          ),
        ],
      ),
    );
  }
}
