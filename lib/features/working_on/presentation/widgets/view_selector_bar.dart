import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';

class ViewSelectorBar extends StatelessWidget {
  final WorkingOnViewType activeView;
  final ValueChanged<WorkingOnViewType> onViewChanged;
  final VoidCallback? onInviteTap;
  final VoidCallback? onSettingsTap;

  const ViewSelectorBar({
    super.key,
    required this.activeView,
    required this.onViewChanged,
    this.onInviteTap,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.deepMidnight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _ViewPillButton(
              label: 'Kanban',
              icon: Icons.view_column_rounded,
              isSelected: activeView == WorkingOnViewType.kanban,
              onTap: () => onViewChanged(WorkingOnViewType.kanban),
            ),
            const SizedBox(width: 8),
            _ViewPillButton(
              label: 'List View',
              icon: Icons.format_list_bulleted_rounded,
              isSelected: activeView == WorkingOnViewType.list,
              onTap: () => onViewChanged(WorkingOnViewType.list),
            ),
            const SizedBox(width: 8),
            _ViewPillButton(
              label: 'Summary',
              icon: Icons.pie_chart_outline_rounded,
              isSelected: activeView == WorkingOnViewType.summary,
              onTap: () => onViewChanged(WorkingOnViewType.summary),
            ),
            const SizedBox(width: 8),
            _ViewPillButton(
              label: 'Timeline',
              icon: Icons.timeline_rounded,
              isSelected: activeView == WorkingOnViewType.timeline,
              onTap: () => onViewChanged(WorkingOnViewType.timeline),
            ),
            if (onInviteTap != null || onSettingsTap != null) ...[
              const SizedBox(width: 8),
              Container(height: 16, width: 1, color: AppColors.cardBorder),
              const SizedBox(width: 8),
            ],
            if (onInviteTap != null)
              InkWell(
                onTap: onInviteTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.electricTeal.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.electricTeal.withAlpha(60)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add_rounded, size: 14, color: AppColors.electricTeal),
                      SizedBox(width: 5),
                      Text(
                        'Invite',
                        style: TextStyle(
                          color: AppColors.electricTeal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (onSettingsTap != null) ...[
              const SizedBox(width: 8),
              InkWell(
                onTap: onSettingsTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.darkTealSlate,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.settings_outlined, size: 14, color: AppColors.softAqua),
                      SizedBox(width: 5),
                      Text(
                        'Settings',
                        style: TextStyle(
                          color: AppColors.softAqua,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ViewPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ViewPillButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.electricTeal : AppColors.darkTealSlate,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.electricTeal : AppColors.cardBorder,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? AppColors.deepMidnight : AppColors.mutedSilver,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.deepMidnight : AppColors.offWhite,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
