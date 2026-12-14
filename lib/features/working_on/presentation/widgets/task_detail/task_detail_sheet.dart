import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_date_picker_util.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'code_review_warning_banner.dart';
import 'edit_task_sheet.dart';
import 'task_artifacts_section.dart';
import 'task_audit_trail_section.dart';
import 'task_collaborators_section.dart';
import 'task_locked_banner.dart';
import 'task_stage_actions_bar.dart';

class TaskDetailSheet extends StatelessWidget {
  final TaskCardModel task;
  final VoidCallback? onAdvance;
  final VoidCallback? onRegress;

  const TaskDetailSheet({
    super.key,
    required this.task,
    this.onAdvance,
    this.onRegress,
  });

  Future<void> _reschedule(BuildContext context, TaskCardModel liveTask) async {
    final now = DateTime.now();
    final currentStart = liveTask.startDate ?? now;
    final currentDue = liveTask.dueDate ?? currentStart.add(const Duration(days: 3));

    final picked = await AppDatePickerUtil.pickDateRange(
      context,
      initialRange: DateTimeRange(start: currentStart, end: currentDue),
    );

    if (picked != null && context.mounted) {
      final err = await context.read<AppStateProvider>().updateTaskDates(
            liveTask.id,
            picked.start,
            picked.end,
          );
      if (err != null && context.mounted) {
        AppToast.error(context, err);
      }
    }
  }

  void _confirmDeleteTask(
    BuildContext context,
    AppStateProvider state,
    TaskCardModel liveTask,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkTealSlate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task?', style: TextStyle(color: AppColors.urgentRed)),
        content: Text(
          'Are you sure you want to permanently delete "${liveTask.title}"?',
          style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.mutedSilver)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
              final success = await state.deleteTask(liveTask.id);
              if (context.mounted) {
                if (success) {
                  AppToast.success(context, 'Task deleted successfully.');
                } else {
                  AppToast.error(context, 'Failed to delete task.');
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgentRed),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveTask = state.getCardById(task.id) ?? task;
    final isDone = state.isDoneList(liveTask.listId);
    final canEdit = state.canEditTaskDetails(liveTask);
    final canReschedule = state.canRescheduleTask(liveTask);
    final canMove = state.canMoveTask(liveTask);
    final canToggleLock = state.canLockOrUnlockTask(liveTask);
    final needsReviewer = state.taskNeedsReviewerWarning(liveTask);
    final listIndex = state.lists.indexWhere((l) => l.id == liveTask.listId);
    final canAdvanceStage = listIndex != -1 && listIndex < state.lists.length - 1;
    final canRegressStage = listIndex > 0;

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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 16),
            if (liveTask.isLocked)
              TaskLockedBanner(
                canUnlock: canToggleLock,
                onUnlock: canToggleLock
                    ? () async {
                        final err = await state.toggleTaskLock(liveTask.id);
                        if (!context.mounted) return;
                        if (err != null) {
                          AppToast.error(context, err);
                        } else {
                          AppToast.info(context, 'Task unlocked.');
                        }
                      }
                    : null,
              )
            else if (needsReviewer)
              CodeReviewWarningBanner(
                isAdmin: state.canAssignTaskVerifierFor(liveTask),
                onAssignReviewer: state.canAssignTaskVerifierFor(liveTask)
                    ? () => TaskCollaboratorsSection.openVerifiedByPicker(context, liveTask)
                    : null,
              ),
            if (liveTask.isClientRequest)
              ClientOriginBanner(requesterName: liveTask.clientRequesterName),
            TaskDetailHeaderRow(
              task: liveTask,
              canEdit: canEdit,
              canDelete: state.canDeleteSpecificTask(liveTask),
              isLocked: liveTask.isLocked,
              canToggleLock: canToggleLock,
              onToggleLock: canToggleLock
                  ? () async {
                      final wasLocked = liveTask.isLocked;
                      final err = await state.toggleTaskLock(liveTask.id);
                      if (!context.mounted) return;
                      if (err != null) {
                        AppToast.error(context, err);
                      } else {
                        AppToast.info(
                          context,
                          wasLocked ? 'Task unlocked.' : 'Completed task locked.',
                        );
                      }
                    }
                  : null,
              onEdit: () => EditTaskSheet.show(context, liveTask),
              onDelete: () => _confirmDeleteTask(context, state, liveTask),
            ),
            const SizedBox(height: 14),
            Text(
              liveTask.title,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (liveTask.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                liveTask.description,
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
                InkWell(
                  onTap: canReschedule ? () => _reschedule(context, liveTask) : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 15,
                          color: AppColors.softAqua,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          liveTask.dueDate != null
                              ? '${liveTask.startDate != null ? "${liveTask.startDate!.day}/${liveTask.startDate!.month} → " : ""}${liveTask.dueDate!.day}/${liveTask.dueDate!.month}'
                              : (canReschedule ? 'Set schedule timeline' : 'No schedule set'),
                          style: const TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (canReschedule) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.edit_outlined, size: 12, color: AppColors.softAqua),
                        ] else if (isDone || liveTask.completedLate) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.lock_outline_rounded, size: 12, color: AppColors.mutedSilver),
                          const SizedBox(width: 3),
                          const Text(
                            'Owner only',
                            style: TextStyle(color: AppColors.mutedSilver, fontSize: 10),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                TaskDeadlineBadge(
                  task: liveTask,
                  isDone: isDone,
                  showOnTimeWhenDone: true,
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder),
            const SizedBox(height: 8),
            TaskCollaboratorsSection(task: liveTask),
            const SizedBox(height: 10),
            const Divider(color: AppColors.cardBorder),
            const SizedBox(height: 8),
            TaskArtifactsSection(task: liveTask),
            const SizedBox(height: 10),
            const Divider(color: AppColors.cardBorder),
            TaskAuditTrailSection(cardId: liveTask.id),
            const SizedBox(height: 16),
            TaskStageActionsBar(
              canMove: canMove,
              isLocked: liveTask.isLocked,
              onRegress: (canMove && canRegressStage)
                  ? () async {
                      if (onRegress != null) {
                        Navigator.of(context).pop();
                        onRegress!();
                        return;
                      }
                      final err = await state.regressCardToPreviousList(liveTask.id);
                      if (!context.mounted) return;
                      if (err != null) {
                        AppToast.error(context, err);
                      } else {
                        Navigator.of(context).pop();
                      }
                    }
                  : null,
              onAdvance: (canMove && canAdvanceStage)
                  ? () async {
                      if (onAdvance != null) {
                        Navigator.of(context).pop();
                        onAdvance!();
                        return;
                      }
                      final err = await state.advanceCardToNextList(liveTask.id);
                      if (!context.mounted) return;
                      if (err != null) {
                        AppToast.error(context, err);
                      } else {
                        Navigator.of(context).pop();
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
