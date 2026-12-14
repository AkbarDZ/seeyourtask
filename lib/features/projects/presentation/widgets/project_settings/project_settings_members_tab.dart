import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_invite_sheet.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'member_setting_tile.dart';
import 'pending_board_requests_card.dart';
import 'role_selector_sheet.dart';

class ProjectSettingsMembersTab extends StatelessWidget {
  final BoardModel board;

  const ProjectSettingsMembersTab({
    super.key,
    required this.board,
  });

  void _confirmRemove(
    BuildContext context,
    BoardMemberModel member,
    BoardModel targetBoard,
    AppStateProvider state,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkTealSlate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Remove ${member.displayName}?',
          style: const TextStyle(color: AppColors.offWhite),
        ),
        content: Text(
          'Are you sure you want to remove ${member.displayName} from "${targetBoard.name}"?',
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
              final err = await state.removeMemberFromBoard(targetBoard.id, member.userId);
              if (!context.mounted) return;
              if (err == null) {
                AppToast.success(context, 'Removed ${member.displayName} from workspace.');
              } else {
                AppToast.error(context, err);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgentRed),
            child: const Text('Remove', style: TextStyle(color: AppColors.offWhite)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(board.id) ?? board;
    final members = state.membersForBoard(liveBoard.id);
    final pendingRequests = state.pendingJoinRequests
        .where((r) => r.boardId == liveBoard.id)
        .toList();
    final canManageMembers = state.isBoardAdmin(liveBoard);
    final canInvite = state.canInviteOnBoard(liveBoard);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        if (canManageMembers && pendingRequests.isNotEmpty)
          PendingBoardRequestsCard(
            requests: pendingRequests,
            onDeclineTap: (req) async {
              final err = await state.rejectJoinRequest(req.id);
              if (!context.mounted) return;
              if (err == null) {
                AppToast.info(context, 'Join request from ${req.userDisplayName} declined.');
              } else {
                AppToast.error(context, err);
              }
            },
            onApproveTap: (req) => RoleSelectorSheet.show(
              context: context,
              heading: 'Approve ${req.userDisplayName}?',
              subheading: 'Select role to assign upon accepting into "${liveBoard.name}".',
              selectedRole: BoardMemberRole.client,
              onSelectRole: (role) async {
                final err = await state.approveJoinRequest(req.id, role);
                if (!context.mounted) return;
                if (err == null) {
                  AppToast.success(
                    context,
                    'Approved ${req.userDisplayName} as ${role.label}.',
                  );
                } else {
                  AppToast.error(context, err);
                }
              },
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TEAM COLLABORATORS (${members.length})',
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            if (canInvite)
              TextButton.icon(
                onPressed: () => CollabInviteSheet.show(context, liveBoard),
                icon: const Icon(
                  Icons.person_add_rounded,
                  size: 16,
                  color: AppColors.electricTeal,
                ),
                label: const Text(
                  'Invite',
                  style: TextStyle(color: AppColors.electricTeal, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (members.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(
              child: Text(
                'Loading project collaborators...',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
              ),
            ),
          )
        else
          ...members.map(
            (member) => MemberSettingTile(
              member: member,
              isProjectOwner: member.userId == liveBoard.createdBy,
              canManage: canManageMembers &&
                  member.userId != liveBoard.createdBy &&
                  member.userId != state.user.id,
              onChangeRole: () => RoleSelectorSheet.show(
                context: context,
                heading: 'Appoint Role for ${member.displayName}',
                subheading: 'Select permission tier in "${liveBoard.name}".',
                selectedRole: member.role,
                onSelectRole: (role) async {
                  final err = await state.updateBoardMemberRole(
                    liveBoard.id,
                    member.userId,
                    role,
                  );
                  if (!context.mounted) return;
                  if (err == null) {
                    AppToast.success(
                      context,
                      'Updated ${member.displayName} to ${role.label}.',
                    );
                  } else {
                    AppToast.error(context, err);
                  }
                },
              ),
              onRemove: () => _confirmRemove(context, member, liveBoard, state),
            ),
          ),
      ],
    );
  }
}
