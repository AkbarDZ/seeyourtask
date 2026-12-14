import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'rule_switch_tile.dart';

class ProjectSettingsRulesTab extends StatefulWidget {
  final BoardModel board;

  const ProjectSettingsRulesTab({
    super.key,
    required this.board,
  });

  @override
  State<ProjectSettingsRulesTab> createState() => _ProjectSettingsRulesTabState();
}

class _ProjectSettingsRulesTabState extends State<ProjectSettingsRulesTab> {
  late bool _onlyAdminCreate;
  late bool _onlyCreatorOrAdminEdit;
  late bool _onlyAdminDelete;
  late bool _onlyHandledByMove;
  late bool _requireVerification;
  late String _whoCanInvite;
  late bool _isLocked;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _syncFromRules(widget.board.rules);
  }

  @override
  void didUpdateWidget(covariant ProjectSettingsRulesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.board.id != widget.board.id) {
      _syncFromRules(widget.board.rules);
    }
  }

  void _syncFromRules(ProjectRulesModel rules) {
    _onlyAdminCreate = rules.onlyAdminCanCreateTasks;
    _onlyCreatorOrAdminEdit = rules.onlyCreatorOrAdminCanEditTasks;
    _onlyAdminDelete = rules.onlyAdminCanDeleteTasks;
    _onlyHandledByMove = rules.onlyHandledByCanMoveTasks;
    _requireVerification = rules.requireVerificationToComplete;
    _whoCanInvite = rules.whoCanInvite;
    _isLocked = rules.isLocked;
  }

  Future<void> _saveRules(String boardId) async {
    setState(() => _isSaving = true);
    final newRules = ProjectRulesModel(
      onlyAdminCanCreateTasks: _onlyAdminCreate,
      onlyCreatorOrAdminCanEditTasks: !_onlyAdminCreate && _onlyCreatorOrAdminEdit,
      onlyAdminCanDeleteTasks: _onlyAdminDelete,
      onlyHandledByCanMoveTasks: _onlyHandledByMove,
      requireVerificationToComplete: _requireVerification,
      whoCanInvite: _whoCanInvite,
      isLocked: _isLocked,
    );

    final error = await context.read<AppStateProvider>().updateBoardRules(boardId, newRules);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error == null) {
      AppToast.success(context, 'Project governance rules saved!');
    } else {
      AppToast.error(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(widget.board.id) ?? widget.board;
    final canEditRules = state.isBoardAdmin(liveBoard);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        if (!canEditRules)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: AppColors.softAqua, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Read-only view. Only Project Owners and Co-Admins of this project can adjust rules.',
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        RuleSwitchTile(
          title: 'Restricted Task Creation',
          subtitle:
              'Only Owner, Co-Admins, and Reporters can create tasks. Also locks task & collaborator editing for Handlers.',
          icon: Icons.add_task_rounded,
          value: _onlyAdminCreate,
          enabled: canEditRules,
          onChanged: (val) => setState(() => _onlyAdminCreate = val),
        ),
        if (!_onlyAdminCreate) ...[
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.only(left: 14),
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: AppColors.electricTeal.withAlpha(130),
                  width: 2,
                ),
              ),
            ),
            child: RuleSwitchTile(
              title: 'Creator-Only Task Editing',
              subtitle:
                  'Block Handlers from editing tasks created by Admins or others; Handlers can still edit tasks they created themselves.',
              icon: Icons.edit_off_rounded,
              value: _onlyCreatorOrAdminEdit,
              enabled: canEditRules,
              onChanged: (val) => setState(() => _onlyCreatorOrAdminEdit = val),
            ),
          ),
        ],
        const SizedBox(height: 12),
        RuleSwitchTile(
          title: 'Protected Task Deletion',
          subtitle: 'Prevent accidental loss; only Owners and Co-Admins can delete issues.',
          icon: Icons.delete_forever_rounded,
          value: _onlyAdminDelete,
          enabled: canEditRules,
          onChanged: (val) => setState(() => _onlyAdminDelete = val),
        ),
        const SizedBox(height: 12),
        RuleSwitchTile(
          title: 'Strict Column Advancement',
          subtitle: 'Only assigned developers (Handled By) or Admins can advance a task.',
          icon: Icons.alt_route_rounded,
          value: _onlyHandledByMove,
          enabled: canEditRules,
          onChanged: (val) => setState(() => _onlyHandledByMove = val),
        ),
        const SizedBox(height: 12),
        RuleSwitchTile(
          title: 'Require Peer Verification to Complete',
          subtitle:
              'Tasks must have a Reporter or Watcher assigned to Verified By before marking Done.',
          icon: Icons.verified_user_rounded,
          value: _requireVerification,
          enabled: canEditRules,
          onChanged: (val) => setState(() => _requireVerification = val),
        ),
        const SizedBox(height: 16),
        const Divider(color: AppColors.cardBorder),
        const SizedBox(height: 12),
        const Text(
          'INVITATIONS & CAPACITY',
          style: TextStyle(
            color: AppColors.mutedSilver,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        RuleSwitchTile(
          title: 'Lock Project (Full Capacity / Closed)',
          subtitle: 'Disables all invitations, rejects pending requests, and blocks new joins.',
          icon: Icons.lock_person_rounded,
          value: _isLocked,
          enabled: canEditRules,
          isUrgent: true,
          onChanged: (val) => setState(() => _isLocked = val),
        ),
        const SizedBox(height: 12),
        InviteScopeSelectorCard(
          whoCanInvite: _whoCanInvite,
          isLocked: _isLocked,
          canEditRules: canEditRules,
          onChanged: (val) => setState(() => _whoCanInvite = val),
        ),
        if (canEditRules) ...[
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : () => _saveRules(liveBoard.id),
            icon: _isSaving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepMidnight,
                    ),
                  )
                : const Icon(Icons.save_rounded, size: 18),
            label: const Text(
              'Save Governance Rules',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricTeal,
              foregroundColor: AppColors.deepMidnight,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ],
    );
  }
}
