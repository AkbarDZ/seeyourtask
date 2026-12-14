import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';

class RoleSelectorSheet extends StatelessWidget {
  final String heading;
  final String subheading;
  final BoardMemberRole selectedRole;
  final ValueChanged<BoardMemberRole> onSelectRole;

  const RoleSelectorSheet({
    super.key,
    required this.heading,
    required this.subheading,
    required this.selectedRole,
    required this.onSelectRole,
  });

  static Future<void> show({
    required BuildContext context,
    required String heading,
    required String subheading,
    BoardMemberRole selectedRole = BoardMemberRole.client,
    required ValueChanged<BoardMemberRole> onSelectRole,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => RoleSelectorSheet(
        heading: heading,
        subheading: subheading,
        selectedRole: selectedRole,
        onSelectRole: (role) {
          Navigator.of(ctx).pop();
          onSelectRole(role);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            heading,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subheading,
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
          const SizedBox(height: 16),
          _RoleOptionItem(
            title: 'Watcher / Client (Watched By)',
            subtitle: 'Read-only observer; monitors milestones without modifying tasks.',
            icon: Icons.visibility_rounded,
            color: AppColors.featureColor,
            isSelected: selectedRole == BoardMemberRole.client,
            onTap: () => onSelectRole(BoardMemberRole.client),
          ),
          const SizedBox(height: 8),
          _RoleOptionItem(
            title: 'Member (Handled By)',
            subtitle: 'Active developer; can be assigned and advance issues.',
            icon: Icons.code_rounded,
            color: AppColors.softAqua,
            isSelected: selectedRole == BoardMemberRole.developer,
            onTap: () => onSelectRole(BoardMemberRole.developer),
          ),
          const SizedBox(height: 8),
          _RoleOptionItem(
            title: 'Reporter (Spotted By)',
            subtitle: 'Can file bug reports, spotted issues, and create tasks.',
            icon: Icons.bug_report_rounded,
            color: AppColors.epicColor,
            isSelected: selectedRole == BoardMemberRole.reporter,
            onTap: () => onSelectRole(BoardMemberRole.reporter),
          ),
          const SizedBox(height: 8),
          _RoleOptionItem(
            title: 'Co-Admin (Squad Lead)',
            subtitle: 'Can adjust rules, appoint roles, and manage tasks.',
            icon: Icons.admin_panel_settings_rounded,
            color: AppColors.electricTeal,
            isSelected: selectedRole == BoardMemberRole.lead,
            onTap: () => onSelectRole(BoardMemberRole.lead),
          ),
        ],
      ),
    );
  }
}

class _RoleOptionItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleOptionItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(25) : AppColors.deepMidnight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? color : AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: color, size: 18),
          ],
        ),
      ),
    );
  }
}

