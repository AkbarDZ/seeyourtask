import 'package:flutter/material.dart';
import 'package:seeyourtask/common/utils/app_share_util.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class BoardOverviewCard extends StatelessWidget {
  final BoardModel board;
  const BoardOverviewCard({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  board.key,
                  style: const TextStyle(
                    color: AppColors.deepMidnight,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  board.name,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (board.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              board.description,
              style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.shield_outlined, size: 14, color: AppColors.mutedSilver),
              const SizedBox(width: 6),
              Text(
                'Created by ${board.ownerName}',
                style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LockedCapacityNotice extends StatelessWidget {
  const LockedCapacityNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.urgentRed.withAlpha(80)),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_rounded, color: AppColors.urgentRed, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Project is Locked (Full Capacity)',
                  style: TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'No new members can be invited or join. Unlock in the Rules tab to resume invitations.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InviteCodeSection extends StatelessWidget {
  final BoardModel board;
  final bool isOwner;
  final bool isRegenerating;
  final VoidCallback onCopy;
  final VoidCallback onRegenerate;

  const InviteCodeSection({
    super.key,
    required this.board,
    required this.isOwner,
    required this.isRegenerating,
    required this.onCopy,
    required this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.electricTeal.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.vpn_key_rounded, color: AppColors.softAqua, size: 18),
              SizedBox(width: 8),
              Text(
                'PROJECT INVITE CODE',
                style: TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.darkTealSlate,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    board.inviteCode,
                    style: const TextStyle(
                      color: AppColors.electricTeal,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, color: AppColors.offWhite),
                tooltip: 'Copy Code',
              ),
              IconButton(
                onPressed: () => AppShareUtil.shareProjectInvite(
                  context: context,
                  projectName: board.name,
                  inviteCode: board.inviteCode,
                ),
                icon: const Icon(Icons.share_rounded, color: AppColors.softAqua),
                tooltip: 'Share Invite',
              ),
            ],
          ),
          if (isOwner) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: isRegenerating ? null : onRegenerate,
              icon: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.softAqua),
              label: const Text(
                'Regenerate Invite Code',
                style: TextStyle(color: AppColors.softAqua, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

