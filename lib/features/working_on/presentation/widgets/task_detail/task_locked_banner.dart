import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class TaskLockedBanner extends StatelessWidget {
  final bool canUnlock;
  final VoidCallback? onUnlock;

  const TaskLockedBanner({
    super.key,
    required this.canUnlock,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.electricTeal.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.electricTeal.withAlpha(150), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.softAqua,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'COMPLETED TASK LOCKED',
                  style: TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              if (canUnlock && onUnlock != null)
                TextButton.icon(
                  onPressed: onUnlock,
                  icon: const Icon(Icons.lock_open_rounded, size: 14),
                  label: const Text(
                    'Unlock',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.electricTeal,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Finalized by Admin. Stage changes, edits, and deletions are disabled until unlocked.',
            style: TextStyle(
              color: AppColors.offWhite,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class TaskLockedChip extends StatelessWidget {
  final bool compact;

  const TaskLockedChip({
    super.key,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.electricTeal.withAlpha(24),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.electricTeal.withAlpha(140)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_rounded,
            size: compact ? 10 : 11,
            color: AppColors.softAqua,
          ),
          const SizedBox(width: 4),
          Text(
            'Locked',
            style: TextStyle(
              color: AppColors.softAqua,
              fontSize: compact ? 9.5 : 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

