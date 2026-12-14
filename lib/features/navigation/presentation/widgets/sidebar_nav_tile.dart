import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class SidebarNavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? iconColor;

  const SidebarNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.trailing,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = isSelected
        ? AppColors.electricTeal
        : (iconColor ?? AppColors.mutedSilver);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.electricTeal.withAlpha(25)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border.all(color: AppColors.electricTeal.withAlpha(80), width: 1)
            : null,
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        leading: Icon(
          icon,
          size: 20,
          color: effectiveColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.offWhite : AppColors.mutedSilver,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}
