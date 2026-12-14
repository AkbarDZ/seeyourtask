import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/projects/presentation/widgets/project_settings/project_settings_sheet.dart';
import 'collab_code_strip.dart';
import 'project_join_requests_sheet.dart';

class CollabHeaderCard extends StatelessWidget {
  final BoardModel board;
  final VoidCallback onInviteTap;

  const CollabHeaderCard({
    super.key,
    required this.board,
    required this.onInviteTap,
  });

  void _confirmLeaveProject(
    BuildContext context,
    AppStateProvider state,
    BoardModel targetBoard,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkTealSlate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Leave Project?', style: TextStyle(color: AppColors.offWhite)),
        content: Text(
          'Are you sure you want to leave "${targetBoard.name}"? You will need a fresh invite code and owner approval to rejoin.',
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
              final err = await state.removeMemberFromBoard(targetBoard.id, state.user.id);
              if (!context.mounted) return;
              if (err == null) {
                AppToast.info(context, 'You left "${targetBoard.name}".');
              } else {
                AppToast.error(context, err);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgentRed),
            child: const Text('Leave Project', style: TextStyle(color: AppColors.offWhite)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(board.id) ?? board;
    final isOwner = state.isBoardOwner(liveBoard);
    final isAdmin = state.isBoardAdmin(liveBoard);
    final myRole = state.getRoleOnBoard(liveBoard) ?? BoardMemberRole.client;
    final pendingCount = isAdmin
        ? state.pendingJoinRequests.where((r) => r.boardId == liveBoard.id).length
        : 0;
    final canInvite = state.canInviteOnBoard(liveBoard);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  liveBoard.key,
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  liveBoard.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (isOwner)
                IconButton(
                  onPressed: () => ProjectSettingsSheet.show(context, liveBoard),
                  icon: const Icon(Icons.settings_outlined, color: AppColors.softAqua, size: 20),
                  tooltip: 'Project Settings',
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shield_outlined, size: 13, color: AppColors.mutedSilver),
                  const SizedBox(width: 4),
                  Text(
                    'Owner: ${liveBoard.ownerName}',
                    style: const TextStyle(
                      color: AppColors.mutedSilver,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.electricTeal.withAlpha(80)),
                ),
                child: Text(
                  'Your Role: ${isOwner ? "Project Owner" : myRole.label}',
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (pendingCount > 0) ...[
            const SizedBox(height: 10),
            CollabPendingRequestsAlert(
              pendingCount: pendingCount,
              onTap: () => ProjectJoinRequestsSheet.show(context, liveBoard),
            ),
          ],
          if (liveBoard.rules.isLocked) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.urgentRed.withAlpha(80)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_rounded, color: AppColors.urgentRed, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Project is at full capacity (Private / Closed)',
                      style: TextStyle(
                        color: AppColors.mutedSilver,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (canInvite) ...[
            const SizedBox(height: 12),
            CollabCodeStrip(board: liveBoard),
          ],
          if (canInvite || !isOwner) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (canInvite)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onInviteTap,
                      icon: const Icon(Icons.person_add_rounded, size: 16),
                      label: const Text('Invite Member'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricTeal,
                        foregroundColor: AppColors.deepMidnight,
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                if (canInvite && !isOwner) const SizedBox(width: 10),
                if (!isOwner)
                  Expanded(
                    flex: canInvite ? 0 : 1,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmLeaveProject(context, state, liveBoard),
                      icon: const Icon(Icons.logout_rounded, size: 15),
                      label: const Text('Leave Project'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.urgentRed,
                        side: BorderSide(color: AppColors.urgentRed.withAlpha(140)),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
