import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:seeyourtask/common/utils/app_share_util.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class CollabCodeStrip extends StatelessWidget {
  final BoardModel board;

  const CollabCodeStrip({
    super.key,
    required this.board,
  });

  void _copyInviteCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: board.inviteCode));
    AppToast.success(context, 'Project Code "${board.inviteCode}" copied to clipboard!');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder.withAlpha(80)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.vpn_key_rounded,
            color: AppColors.softAqua,
            size: 18,
          ),
          const SizedBox(width: 8),
          const Text(
            'Project Code: ',
            style: TextStyle(
              color: AppColors.mutedSilver,
              fontSize: 12,
            ),
          ),
          Expanded(
            child: Text(
              board.inviteCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _copyInviteCode(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.electricTeal.withAlpha(25),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.copy_rounded,
                    color: AppColors.softAqua,
                    size: 13,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Copy',
                    style: TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => AppShareUtil.shareProjectInvite(
              context: context,
              projectName: board.name,
              inviteCode: board.inviteCode,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.electricTeal,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.share_rounded,
                    color: AppColors.deepMidnight,
                    size: 13,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Share',
                    style: TextStyle(
                      color: AppColors.deepMidnight,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CollabPendingRequestsAlert extends StatelessWidget {
  final int pendingCount;
  final VoidCallback onTap;

  const CollabPendingRequestsAlert({
    super.key,
    required this.pendingCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.highOrange.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.highOrange.withAlpha(120)),
        ),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, color: AppColors.highOrange, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$pendingCount Incoming Join Request${pendingCount > 1 ? "s" : ""}',
                style: const TextStyle(
                  color: AppColors.highOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Text(
              'Review',
              style: TextStyle(
                color: AppColors.softAqua,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.softAqua, size: 16),
          ],
        ),
      ),
    );
  }
}
