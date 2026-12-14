import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'widgets/collab_header_card.dart';
import 'widgets/collab_member_tile.dart';
import 'widgets/collab_invite_sheet.dart';
import 'widgets/collab_join_sheet.dart';
import 'widgets/incoming_invitations_banner.dart';
import 'widgets/pending_join_requests_banner.dart';

class CollabScreen extends StatelessWidget {
  const CollabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activeBoard = state.activeBoard;
    final members = state.boardMembers;

    if (activeBoard == null) {
      return RefreshIndicator(
        color: AppColors.electricTeal,
        backgroundColor: AppColors.darkTealSlate,
        onRefresh: () => state.refreshData(),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            const IncomingInvitationsBanner(),
            const PendingJoinRequestsBanner(),
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.darkTealSlate,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.electricTeal.withAlpha(80)),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.softAqua,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Join or Select a Project',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Have an invite code from your teammate? Enter it below to join the workspace immediately.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => CollabJoinSheet.show(context),
                    icon: const Icon(Icons.vpn_key_rounded, size: 18),
                    label: const Text('Enter Invite Code', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricTeal,
                      foregroundColor: AppColors.deepMidnight,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  if (state.boards.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => state.setNavigationTab(AppNavigationTab.projects),
                      icon: const Icon(Icons.folder_open_rounded, size: 18),
                      label: Text('Select from ${state.boards.length} Projects'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.softAqua,
                        side: const BorderSide(color: AppColors.softAqua),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: () => state.refreshData(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const IncomingInvitationsBanner(),
          CollabHeaderCard(
            board: activeBoard,
            onInviteTap: () => CollabInviteSheet.show(context, activeBoard),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Icon(
                Icons.group_outlined,
                color: AppColors.softAqua,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'TEAM ROSTER (${members.length})',
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        if (members.isEmpty)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.darkTealSlate,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(
              child: Text(
                'No collaborators yet. Invite teammates using the button above!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
              ),
            ),
          )
        else
          ...members.map((member) => CollabMemberTile(member: member)),
        ],
      ),
    );
  }
}
