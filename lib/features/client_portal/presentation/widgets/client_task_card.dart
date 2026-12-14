import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_handlers_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientTaskCard extends StatelessWidget {
  final TaskCardModel card;
  final String stageTitle;
  final bool isDone;
  final VoidCallback onTap;

  const ClientTaskCard({
    super.key,
    required this.card,
    required this.stageTitle,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasRedAlert =
        card.isOverdue(isDone: isDone) || card.isFinishedLate(isDone: isDone);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasRedAlert
              ? AppColors.urgentRed.withAlpha(205)
              : AppColors.cardBorder,
          width: hasRedAlert ? 1.3 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IssueTypeBadge(issueType: card.issueType),
                    const SizedBox(width: 6),
                    PriorityBadge(priority: card.priority, showIcon: false),
                    const Spacer(),
                    TaskDeadlineBadge(
                      task: card,
                      isDone: isDone,
                      compact: true,
                      showOnTimeWhenDone: true,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  card.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (card.isClientRequest) ...[
                  const SizedBox(height: 6),
                  const ClientOriginBadge(compact: true),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.darkTealSlate,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.cardBorder),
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
                    TaskHandlersBadge(names: card.effectiveHandledByNames, radius: 9),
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

