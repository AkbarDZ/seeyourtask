import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class SprintHealthCard extends StatelessWidget {
  final BoardModel? activeBoard;
  final int overdueCount;
  final int completedLateCount;
  final VoidCallback onOpenWorkspace;

  const SprintHealthCard({
    super.key,
    required this.activeBoard,
    this.overdueCount = 0,
    this.completedLateCount = 0,
    required this.onOpenWorkspace,
  });

  @override
  Widget build(BuildContext context) {
    if (activeBoard == null) {
      return const SizedBox.shrink();
    }

    final percentage = (activeBoard!.progressPercentage * 100).toInt();

    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderColor: overdueCount > 0
          ? AppColors.urgentRed.withAlpha(110)
          : AppColors.cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sprint Progress (${activeBoard!.name})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: activeBoard!.progressPercentage,
              backgroundColor: AppColors.deepMidnight,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.electricTeal,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${activeBoard!.completedTasks}/${activeBoard!.totalTasks} done',
                      style: const TextStyle(
                        color: AppColors.mutedSilver,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (overdueCount > 0)
                      _SlaPill(
                        label: '$overdueCount Past Due',
                        color: AppColors.urgentRed,
                      ),
                    if (completedLateCount > 0)
                      _SlaPill(
                        label: '$completedLateCount Late',
                        color: AppColors.highOrange,
                      ),
                    if (overdueCount == 0 && completedLateCount == 0)
                      const _SlaPill(
                        label: 'On Track',
                        color: AppColors.featureColor,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onOpenWorkspace,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Open Board',
                      style: TextStyle(
                        color: AppColors.softAqua,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: AppColors.softAqua,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlaPill extends StatelessWidget {
  final String label;
  final Color color;

  const _SlaPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withAlpha(130)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
