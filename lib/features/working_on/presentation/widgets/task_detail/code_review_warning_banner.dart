import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class CodeReviewWarningBanner extends StatelessWidget {
  final bool isAdmin;
  final VoidCallback? onAssignReviewer;

  const CodeReviewWarningBanner({
    super.key,
    required this.isAdmin,
    this.onAssignReviewer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.highOrange.withAlpha(22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.highOrange.withAlpha(190), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.highOrange.withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.highOrange,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'CODE REVIEW • NO REVIEWER ASSIGNED',
                  style: TextStyle(
                    color: AppColors.highOrange,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isAdmin
                ? 'This task reached Code Review without a verifier. Assign a Reporter or Watcher (never a Handler) so peer review can proceed.'
                : 'This task is in Code Review and has no verifier yet. Project Owners or Co-Admins must assign a Reporter or Watcher (no Handlers) to review it.',
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          if (isAdmin && onAssignReviewer != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onAssignReviewer,
                icon: const Icon(Icons.verified_user_outlined, size: 16),
                label: const Text(
                  'Assign Reviewer (Reporter / Watcher)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.highOrange,
                  foregroundColor: AppColors.deepMidnight,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CodeReviewFlagChip extends StatelessWidget {
  final bool compact;

  const CodeReviewFlagChip({
    super.key,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.highOrange.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.highOrange.withAlpha(180)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag_rounded,
            size: compact ? 10 : 12,
            color: AppColors.highOrange,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              compact
                  ? 'Needs Reviewer'
                  : 'Needs Reviewer • Admin: assign Reporter/Watcher',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.highOrange,
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

