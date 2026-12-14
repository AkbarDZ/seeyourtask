import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class RuleSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final bool enabled;
  final bool isUrgent;
  final ValueChanged<bool> onChanged;

  const RuleSwitchTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.enabled,
    this.isUrgent = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isUrgent ? AppColors.urgentRed : AppColors.electricTeal;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? activeColor.withAlpha(90) : AppColors.cardBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: value ? activeColor.withAlpha(30) : AppColors.darkTealSlate,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: value
                  ? (isUrgent ? AppColors.urgentRed : AppColors.softAqua)
                  : AppColors.mutedSilver,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeThumbColor: activeColor,
            activeTrackColor: activeColor.withAlpha(80),
            inactiveThumbColor: AppColors.mutedSilver,
            inactiveTrackColor: AppColors.darkTealSlate,
          ),
        ],
      ),
    );
  }
}

class InviteScopeSelectorCard extends StatelessWidget {
  final String whoCanInvite;
  final bool isLocked;
  final bool canEditRules;
  final ValueChanged<String> onChanged;

  const InviteScopeSelectorCard({
    super.key,
    required this.whoCanInvite,
    required this.isLocked,
    required this.canEditRules,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.group_add_rounded, color: AppColors.softAqua, size: 20),
              SizedBox(width: 8),
              Text(
                'Who Can Invite New Members',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Controls who sees the invite button and can generate single-use codes.',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(whoCanInvite),
            initialValue: whoCanInvite,
            dropdownColor: AppColors.darkTealSlate,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.darkTealSlate,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.electricTeal),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'owner_only',
                child: Text('Project Owner Only (Highest Security)'),
              ),
              DropdownMenuItem(
                value: 'admin_only',
                child: Text('Owner & Co-Admins'),
              ),
              DropdownMenuItem(
                value: 'anyone',
                child: Text('Anyone in Project (Open Collaboration)'),
              ),
            ],
            onChanged: canEditRules && !isLocked
                ? (val) {
                    if (val != null) onChanged(val);
                  }
                : null,
          ),
          if (isLocked) ...[
            const SizedBox(height: 8),
            const Text(
              'Project is currently locked; invitation permissions are suspended.',
              style: TextStyle(
                color: AppColors.urgentRed,
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
