import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/common/widgets/buttons/app_primary_button.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_invite_sheet.dart';
import 'project_settings/project_settings_sheet.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/project_join_requests_sheet.dart';
import 'project_members_row.dart';

class ProjectCardItem extends StatelessWidget {
  final BoardModel board;
  final bool isActive;
  final VoidCallback onWorkOnThis;

  const ProjectCardItem({
    super.key,
    required this.board,
    required this.isActive,
    required this.onWorkOnThis,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final isOwner = state.isBoardOwner(board);
    final isAdmin = state.isBoardAdmin(board);
    final myRole = state.getRoleOnBoard(board);
    final pendingCount = isAdmin
        ? state.pendingJoinRequests.where((r) => r.boardId == board.id).length
        : 0;
    final canInvite = state.canInviteOnBoard(board);

    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      borderColor: isActive ? AppColors.electricTeal : AppColors.cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.electricTeal : AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  board.key,
                  style: TextStyle(
                    color: isActive ? AppColors.deepMidnight : AppColors.softAqua,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  board.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (pendingCount > 0) ...[
                InkWell(
                  onTap: () => ProjectJoinRequestsSheet.show(context, board),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.highOrange.withAlpha(40),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.highOrange),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shield_outlined, size: 10, color: AppColors.highOrange),
                        const SizedBox(width: 4),
                        Text(
                          '$pendingCount PENDING',
                          style: const TextStyle(
                            color: AppColors.highOrange,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (isActive) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.electricTeal.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.electricTeal.withAlpha(100)),
                  ),
                  child: const Text(
                    'ACTIVE',
                    style: TextStyle(
                      color: AppColors.electricTeal,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (isOwner)
                InkWell(
                  onTap: () => ProjectSettingsSheet.show(context, board),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.mutedSilver,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shield_outlined, size: 12, color: AppColors.mutedSilver),
                  const SizedBox(width: 4),
                  Text(
                    'Owner: ${board.ownerName}',
                    style: const TextStyle(
                      color: AppColors.mutedSilver,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (myRole != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.deepMidnight,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    isOwner ? 'Owner' : myRole.label,
                    style: const TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (board.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              board.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: board.progressPercentage,
              backgroundColor: AppColors.deepMidnight,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.electricTeal,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${board.completedTasks}/${board.totalTasks} issues resolved',
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 11,
                ),
              ),
              Text(
                '${(board.progressPercentage * 100).toInt()}%',
                style: const TextStyle(
                  color: AppColors.softAqua,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ProjectMembersRow(members: board.memberNames),
              if (canInvite) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => CollabInviteSheet.show(context, board),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.electricTeal.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.electricTeal.withAlpha(70)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_add_rounded, size: 12, color: AppColors.electricTeal),
                        SizedBox(width: 3),
                        Text(
                          '+',
                          style: TextStyle(
                            color: AppColors.electricTeal,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              AppPrimaryButton(
                label: isActive ? 'Working Now' : 'Work on this',
                icon: isActive ? Icons.check_circle_rounded : Icons.bolt_rounded,
                isSecondary: isActive,
                height: 36,
                onPressed: onWorkOnThis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
