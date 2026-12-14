import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';

class MemberSettingTile extends StatelessWidget {
  final BoardMemberModel member;
  final bool isProjectOwner;
  final bool canManage;
  final VoidCallback onChangeRole;
  final VoidCallback onRemove;

  const MemberSettingTile({
    super.key,
    required this.member,
    required this.isProjectOwner,
    required this.canManage,
    required this.onChangeRole,
    required this.onRemove,
  });

  Color _getRoleColor(BoardMemberRole role) {
    switch (role) {
      case BoardMemberRole.owner:
        return AppColors.highOrange;
      case BoardMemberRole.lead:
        return AppColors.electricTeal;
      case BoardMemberRole.developer:
        return AppColors.softAqua;
      case BoardMemberRole.reporter:
        return AppColors.epicColor;
      case BoardMemberRole.client:
        return AppColors.featureColor;
      case BoardMemberRole.viewer:
        return AppColors.mutedSilver;
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = isProjectOwner ? AppColors.highOrange : _getRoleColor(member.role);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          UserAvatar(
            displayName: member.displayName,
            avatarUrl: member.avatarUrl,
            radius: 18,
            accentColor: roleColor,
            backgroundColor: roleColor.withAlpha(40),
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
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: roleColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: roleColor.withAlpha(90), width: 0.8),
                      ),
                      child: Text(
                        isProjectOwner ? 'Owner' : member.role.label,
                        style: TextStyle(
                          color: roleColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (member.email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    member.email,
                    style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          if (canManage) ...[
            IconButton(
              onPressed: onChangeRole,
              icon: const Icon(Icons.manage_accounts_rounded, size: 20, color: AppColors.softAqua),
              tooltip: 'Appoint Role',
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.person_remove_rounded, size: 18, color: AppColors.urgentRed),
              tooltip: 'Remove',
            ),
          ],
        ],
      ),
    );
  }
}
