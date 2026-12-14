import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class TaskDetailHeaderRow extends StatelessWidget {
  final TaskCardModel task;
  final bool canEdit;
  final bool canDelete;
  final bool isLocked;
  final bool canToggleLock;
  final VoidCallback? onToggleLock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskDetailHeaderRow({
    super.key,
    required this.task,
    required this.canEdit,
    required this.canDelete,
    this.isLocked = false,
    this.canToggleLock = false,
    this.onToggleLock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IssueTypeBadge(issueType: task.issueType),
        const SizedBox(width: 8),
        PriorityBadge(priority: task.priority),
        const Spacer(),
        if (task.storyPoints != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Text(
              '${task.storyPoints} pts',
              style: const TextStyle(
                color: AppColors.softAqua,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (canToggleLock && onToggleLock != null) ...[
          Tooltip(
            message: isLocked ? 'Unlock completed task' : 'Lock completed task',
            child: InkWell(
              onTap: onToggleLock,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: isLocked
                      ? AppColors.electricTeal.withAlpha(35)
                      : AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isLocked
                        ? AppColors.electricTeal.withAlpha(140)
                        : AppColors.cardBorder,
                  ),
                ),
                child: Icon(
                  isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: isLocked ? AppColors.electricTeal : AppColors.softAqua,
                  size: 16,
                ),
              ),
            ),
          ),
          if (canEdit || canDelete) const SizedBox(width: 6),
        ] else if (isLocked) ...[
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.electricTeal.withAlpha(24),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.electricTeal.withAlpha(120)),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: AppColors.softAqua,
              size: 16,
            ),
          ),
          if (canEdit || canDelete) const SizedBox(width: 6),
        ],
        if (canEdit) ...[
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.electricTeal.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.electricTeal.withAlpha(90)),
              ),
              child: const Icon(
                Icons.edit_note_rounded,
                color: AppColors.softAqua,
                size: 16,
              ),
            ),
          ),
          if (canDelete) const SizedBox(width: 6),
        ],
        if (canDelete)
          InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.urgentRed.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.urgentRed.withAlpha(80)),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.urgentRed,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }
}

class TaskStageActionsBar extends StatelessWidget {
  final bool canMove;
  final bool isLocked;
  final VoidCallback? onRegress;
  final VoidCallback? onAdvance;

  const TaskStageActionsBar({
    super.key,
    required this.canMove,
    this.isLocked = false,
    this.onRegress,
    this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    if (isLocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.deepMidnight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.electricTeal.withAlpha(110)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_rounded, size: 16, color: AppColors.softAqua),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Task Locked: This completed issue has been locked by an Admin.',
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (!canMove) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.deepMidnight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.visibility_outlined, size: 16, color: AppColors.softAqua),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Read-Only: Your role does not have stage edit permissions.',
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (onRegress == null && onAdvance == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        if (onRegress != null)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRegress,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Previous Stage'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.softAqua,
                side: const BorderSide(color: AppColors.softAqua),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        if (onRegress != null && onAdvance != null) const SizedBox(width: 10),
        if (onAdvance != null)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onAdvance,
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Next Stage'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricTeal,
                foregroundColor: AppColors.deepMidnight,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
      ],
    );
  }
}
