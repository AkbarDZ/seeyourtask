import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';

class CollabMemberTile extends StatelessWidget {
  final BoardMemberModel member;

  const CollabMemberTile({
    super.key,
    required this.member,
  });

  Color _getRoleColor(BoardMemberRole role) {
    switch (role) {
      case BoardMemberRole.owner:
        return AppColors.electricTeal;
      case BoardMemberRole.lead:
        return AppColors.softAqua;
      case BoardMemberRole.client:
        return AppColors.highOrange;
      case BoardMemberRole.developer:
        return AppColors.softAqua;
      case BoardMemberRole.reporter:
        return AppColors.epicColor;
      case BoardMemberRole.viewer:
        return AppColors.mutedSilver;
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(member.role);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder.withAlpha(80)),
      ),
      child: Row(
        children: [
          UserAvatar(
            displayName: member.displayName,
            avatarUrl: member.avatarUrl,
            radius: 18,
            accentColor: roleColor,
            backgroundColor: AppColors.deepMidnight,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: roleColor.withAlpha(80), width: 0.8),
                      ),
                      child: Text(
                        member.role.label,
                        style: TextStyle(
                          color: roleColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  member.roleTitle.isNotEmpty ? member.roleTitle : member.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.mutedSilver,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
