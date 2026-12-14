import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';

class ClientTeamTab extends StatelessWidget {
  final ClientPortalSnapshot snapshot;
  final Future<void> Function() onRefresh;

  const ClientTeamTab({
    super.key,
    required this.snapshot,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final contributions = snapshot.computeMemberContributions()
      ..sort((a, b) {
        final roleOrder = a.role.index.compareTo(b.role.index);
        if (roleOrder != 0) return roleOrder;
        return b.completedTasksCount.compareTo(a.completedTasksCount);
      });

    final totalReviews = snapshot.cards.fold<int>(0, (s, c) => s + c.verifiedBy.length);
    final totalDone = snapshot.cards.where((c) => snapshot.isDoneList(c.listId)).length;

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkTealSlate,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Project Team & Contribution',
                  style: TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${contributions.length} collaborators • $totalDone deliverables completed • $totalReviews peer reviews',
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (contributions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No team members listed for this project yet.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                ),
              ),
            )
          else
            ...contributions.map((m) => _ContributorImpactCard(member: m)),
        ],
      ),
    );
  }
}

class _ContributorImpactCard extends StatelessWidget {
  final TeamMemberContribution member;

  const _ContributorImpactCard({required this.member});

  @override
  Widget build(BuildContext context) {
    final percent = (member.completionRate * 100).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                displayName: member.displayName,
                avatarUrl: member.avatarUrl,
                radius: 18,
                backgroundColor: AppColors.deepMidnight,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      member.roleTitle,
                      style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.electricTeal.withAlpha(85)),
                ),
                child: Text(
                  member.role.label,
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${member.completedTasksCount}/${member.assignedTasksCount} assigned tasks completed',
                style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppColors.electricTeal,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: member.completionRate,
              backgroundColor: AppColors.deepMidnight,
              valueColor: const AlwaysStoppedAnimation(AppColors.electricTeal),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _StatChip(
                label: 'Active: ${member.inProgressTasksCount}',
                color: AppColors.softAqua,
              ),
              _StatChip(
                label: 'Done: ${member.completedTasksCount}',
                color: AppColors.featureColor,
              ),
              if (member.overdueTasksCount > 0)
                _StatChip(
                  label: 'Past Due: ${member.overdueTasksCount}',
                  color: AppColors.urgentRed,
                ),
              _StatChip(
                label: 'Verified QA: ${member.verifiedReviewsCount}',
                color: AppColors.electricTeal,
              ),
              _StatChip(
                label: 'Updates: ${member.activityCount}',
                color: AppColors.mutedSilver,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

