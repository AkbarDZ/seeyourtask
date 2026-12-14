import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/task_locked_banner.dart';

class ClientTaskDetailSheet extends StatelessWidget {
  final TaskCardModel task;
  final ClientPortalSnapshot snapshot;

  const ClientTaskDetailSheet({
    super.key,
    required this.task,
    required this.snapshot,
  });

  static Future<void> show(
    BuildContext context, {
    required TaskCardModel task,
    required ClientPortalSnapshot snapshot,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClientTaskDetailSheet(task: task, snapshot: snapshot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDone = snapshot.isDoneList(task.listId);
    final stageTitle = snapshot.stageTitle(task.listId);
    final activities = snapshot.activitiesForCard(task.id);
    final timeFormat = DateFormat('MMM d • HH:mm');

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (task.isClientRequest)
              ClientOriginBanner(requesterName: task.clientRequesterName),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                IssueTypeBadge(issueType: task.issueType),
                PriorityBadge(priority: task.priority),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.deepMidnight,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDone
                          ? AppColors.featureColor.withAlpha(120)
                          : AppColors.electricTeal.withAlpha(90),
                    ),
                  ),
                  child: Text(
                    stageTitle,
                    style: TextStyle(
                      color: isDone ? AppColors.featureColor : AppColors.softAqua,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (task.isLocked) const TaskLockedChip(compact: true),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              task.title,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.description,
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (task.dueDate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_month_rounded,
                            size: 14, color: AppColors.softAqua),
                        const SizedBox(width: 6),
                        Text(
                          '${task.startDate != null ? "${task.startDate!.day}/${task.startDate!.month} → " : ""}${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                          style: const TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                TaskDeadlineBadge(
                  task: task,
                  isDone: isDone,
                  showOnTimeWhenDone: true,
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder),
            const SizedBox(height: 8),
            _ReadOnlyRosterLine(
              icon: Icons.handyman_outlined,
              label: 'Handled By',
              value: task.effectiveHandledByNames.isNotEmpty
                  ? task.effectiveHandledByNames.join(', ')
                  : 'Unassigned',
            ),
            const SizedBox(height: 6),
            _ReadOnlyRosterLine(
              icon: Icons.visibility_outlined,
              label: 'Spotted By',
              value: task.spottedByName ?? 'Unassigned',
            ),
            const SizedBox(height: 6),
            _ReadOnlyRosterLine(
              icon: Icons.verified_outlined,
              label: 'Verified By',
              value: task.verifiedByNames.isNotEmpty
                  ? task.verifiedByNames.join(', ')
                  : 'None yet',
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder),
            const SizedBox(height: 8),
            Text(
              'RECENT ACTIVITY (${activities.length})',
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            if (activities.isEmpty)
              const Text(
                'No logged updates yet for this deliverable.',
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              )
            else
              ...activities.take(6).map(
                    (act) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 7, color: AppColors.electricTeal),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${act.actorName}: ${act.description}',
                                  style: const TextStyle(
                                    color: AppColors.offWhite,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  timeFormat.format(act.createdAt.toLocal()),
                                  style: const TextStyle(
                                    color: AppColors.mutedSilver,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyRosterLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ReadOnlyRosterLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.softAqua),
        const SizedBox(width: 8),
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

