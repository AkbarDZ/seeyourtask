import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'project_info_sections.dart';

class ProjectSettingsInfoTab extends StatefulWidget {
  final BoardModel board;

  const ProjectSettingsInfoTab({
    super.key,
    required this.board,
  });

  @override
  State<ProjectSettingsInfoTab> createState() => _ProjectSettingsInfoTabState();
}

class _ProjectSettingsInfoTabState extends State<ProjectSettingsInfoTab> {
  bool _isRegenerating = false;

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    AppToast.success(context, 'Project code "$code" copied to clipboard!');
  }

  Future<void> _regenerateCode(AppStateProvider state, String boardId) async {
    setState(() => _isRegenerating = true);
    final newCode = await state.regenerateBoardInviteCode(boardId);
    if (!mounted) return;
    setState(() => _isRegenerating = false);

    if (newCode != null) {
      AppToast.success(context, 'New single-use code "$newCode" generated!');
    } else {
      AppToast.error(context, 'Could not regenerate invite code.');
    }
  }

  void _confirmDelete(BuildContext context, AppStateProvider state, BoardModel targetBoard) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkTealSlate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Project?', style: TextStyle(color: AppColors.urgentRed)),
        content: Text(
          'Are you sure you want to delete "${targetBoard.name}"? All stages, tasks, and audit activities will be permanently deleted.',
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
              final ok = await state.deleteBoardById(targetBoard.id);
              if (!context.mounted) return;
              if (ok) {
                AppToast.success(context, 'Project "${targetBoard.name}" deleted.');
              } else {
                AppToast.error(context, 'Failed to delete project.');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgentRed),
            child: const Text(
              'Delete Permanently',
              style: TextStyle(color: AppColors.offWhite),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(widget.board.id) ?? widget.board;
    final isOwner = state.isBoardOwner(liveBoard);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        BoardOverviewCard(board: liveBoard),
        const SizedBox(height: 16),
        if (liveBoard.rules.isLocked)
          const LockedCapacityNotice()
        else
          InviteCodeSection(
            board: liveBoard,
            isOwner: isOwner,
            isRegenerating: _isRegenerating,
            onCopy: () => _copyCode(liveBoard.inviteCode),
            onRegenerate: () => _regenerateCode(state, liveBoard.id),
          ),
        if (isOwner) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.urgentRed.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.urgentRed.withAlpha(60)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DANGER ZONE',
                  style: TextStyle(
                    color: AppColors.urgentRed,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Deleting this project workspace is permanent and cannot be undone.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _confirmDelete(context, state, liveBoard),
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: const Text('Delete Project Workspace'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.urgentRed,
                    foregroundColor: AppColors.offWhite,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
