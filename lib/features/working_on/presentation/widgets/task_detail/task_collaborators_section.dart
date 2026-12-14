import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'task_collaborator_picker_dialog.dart';

class TaskCollaboratorsSection extends StatelessWidget {
  final TaskCardModel task;

  const TaskCollaboratorsSection({
    super.key,
    required this.task,
  });

  static Future<void> openVerifiedByPicker(BuildContext context, TaskCardModel task) async {
    final state = context.read<AppStateProvider>();
    final eligibleReviewers = state.getEligibleReviewersForTask(task);

    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Verified By (Reviewers / QA)',
      subtitle: 'Only Reporters or Watchers (never Handlers) can review this task.',
      emptyMessage:
          'No eligible Reporter or Watcher available yet. Set a member\'s role to Reporter or Watcher in Project Settings → Members (Handlers cannot be reviewers).',
      members: eligibleReviewers,
      initialSelectedIds: task.verifiedBy,
      isSingleSelect: false,
    );

    if (chosen != null && context.mounted) {
      final err = await state.updateCardCollaborators(
        cardId: task.id,
        verifiedBy: chosen.map((m) => m.userId).toList(),
        verifiedByNames: chosen.map((m) => m.displayName).toList(),
      );
      if (err != null && context.mounted) {
        AppToast.error(context, err);
      }
    }
  }

  Future<void> _editHandledBy(BuildContext context) async {
    final state = context.read<AppStateProvider>();
    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Handled By (Assignees)',
      members: state.boardMembers,
      initialSelectedIds: task.effectiveHandledBy,
      isSingleSelect: false,
    );

    if (chosen != null && context.mounted) {
      final err = await state.updateCardCollaborators(
        cardId: task.id,
        handledBy: chosen.map((m) => m.userId).toList(),
        handledByNames: chosen.map((m) => m.displayName).toList(),
      );
      if (err != null && context.mounted) {
        AppToast.error(context, err);
      }
    }
  }

  Future<void> _editSpottedBy(BuildContext context) async {
    final state = context.read<AppStateProvider>();
    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Spotted By (Reporter)',
      subtitle: 'Manually assigned by Project Owners or Co-Admins.',
      members: state.boardMembers,
      initialSelectedIds: task.spottedBy != null ? [task.spottedBy!] : const [],
      isSingleSelect: true,
      allowClear: true,
    );

    if (chosen != null && context.mounted) {
      final isClearing = chosen.isEmpty;
      final err = await state.updateCardCollaborators(
        cardId: task.id,
        spottedBy: isClearing ? null : chosen.first.userId,
        spottedByName: isClearing ? null : chosen.first.displayName,
        clearSpottedBy: isClearing,
      );
      if (err != null && context.mounted) {
        AppToast.error(context, err);
      }
    }
  }

  Future<void> _editWatchedBy(BuildContext context) async {
    final state = context.read<AppStateProvider>();
    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Watched By (Observers & Clients)',
      members: state.boardMembers,
      initialSelectedIds: task.watchedBy,
      isSingleSelect: false,
    );

    if (chosen != null && context.mounted) {
      final err = await state.updateCardCollaborators(
        cardId: task.id,
        watchedBy: chosen.map((m) => m.userId).toList(),
        watchedByNames: chosen.map((m) => m.displayName).toList(),
      );
      if (err != null && context.mounted) {
        AppToast.error(context, err);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final canManageHandlers = state.canManageTaskHandlersAndWatchers(task);
    final canAssignReporter = state.canAssignTaskReporterFor(task);
    final canAssignVerifier = state.canAssignTaskVerifierFor(task);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CollaboratorRow(
          icon: Icons.handyman_outlined,
          label: 'Handled By',
          values: task.effectiveHandledByNames.isNotEmpty
              ? task.effectiveHandledByNames
              : ['Unassigned'],
          isEditable: canManageHandlers,
          onEdit: () => _editHandledBy(context),
        ),
        const SizedBox(height: 8),
        _CollaboratorRow(
          icon: Icons.visibility_outlined,
          label: 'Spotted By',
          values: [task.spottedByName ?? 'Unassigned'],
          isEditable: canAssignReporter,
          onEdit: () => _editSpottedBy(context),
        ),
        const SizedBox(height: 8),
        _CollaboratorRow(
          icon: Icons.verified_outlined,
          label: 'Verified By',
          values: task.verifiedByNames.isNotEmpty ? task.verifiedByNames : ['None'],
          isEditable: canAssignVerifier,
          onEdit: () => openVerifiedByPicker(context, task),
        ),
        const SizedBox(height: 8),
        _CollaboratorRow(
          icon: Icons.remove_red_eye_outlined,
          label: 'Watched By',
          values: task.watchedByNames.isNotEmpty ? task.watchedByNames : ['None'],
          isEditable: canManageHandlers,
          onEdit: () => _editWatchedBy(context),
        ),
      ],
    );
  }
}

class _CollaboratorRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> values;
  final bool isEditable;
  final VoidCallback? onEdit;

  const _CollaboratorRow({
    required this.icon,
    required this.label,
    required this.values,
    this.isEditable = false,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.softAqua),
        const SizedBox(width: 8),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedSilver,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            values.join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (isEditable)
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.edit_outlined, size: 13, color: AppColors.softAqua),
            ),
          ),
      ],
    );
  }
}
