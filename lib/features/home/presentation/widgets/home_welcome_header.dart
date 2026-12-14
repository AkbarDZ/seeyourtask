import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class HomeWelcomeHeader extends StatelessWidget {
  final UserProfile user;
  final BoardModel? activeBoard;
  final String? roleLabel;
  final int notificationCount;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProjectBadgeTap;

  const HomeWelcomeHeader({
    super.key,
    required this.user,
    required this.activeBoard,
    required this.roleLabel,
    required this.notificationCount,
    required this.onNotificationsTap,
    required this.onProjectBadgeTap,
  });

  @override
  Widget build(BuildContext context) {
    final firstName = user.displayName.trim().split(' ').first;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          UserAvatar(
            displayName: user.displayName,
            avatarUrl: user.avatarUrl,
            radius: 21,
            backgroundColor: AppColors.deepMidnight,
            borderColor: AppColors.electricTeal,
            borderWidth: 1.5,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, $firstName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                if (activeBoard != null)
                  GestureDetector(
                    onTap: onProjectBadgeTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.deepMidnight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.electricTeal.withAlpha(80)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            activeBoard!.key,
                            style: const TextStyle(
                              color: AppColors.electricTeal,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (roleLabel != null) ...[
                            const Text(
                              ' • ',
                              style: TextStyle(color: AppColors.mutedSilver, fontSize: 10.5),
                            ),
                            Flexible(
                              child: Text(
                                roleLabel!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.softAqua,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  const Text(
                    'Select or create a project to begin',
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 11.5),
                  ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: onNotificationsTap,
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.softAqua,
                  size: 23,
                ),
                tooltip: 'Notifications',
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.electricTeal,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$notificationCount',
                      style: const TextStyle(
                        color: AppColors.deepMidnight,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Image.asset(
            AppAssets.logoNoTextTransparent,
            height: 30,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

