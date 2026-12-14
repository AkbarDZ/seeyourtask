import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'distribution_row.dart';

class SummaryView extends StatelessWidget {
  final AppStateProvider state;

  const SummaryView({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final board = state.activeBoard;
    final total = state.cards.length;
    final completed = state.cards.where((c) => state.isDoneList(c.listId)).length;
    final progress = total > 0 ? (completed / total) : 0.0;

    final epicCount = state.cards.where((c) => c.issueType == IssueType.epic).length;
    final bugCount = state.cards.where((c) => c.issueType == IssueType.bug).length;
    final storyCount = state.cards.where((c) => c.issueType == IssueType.story).length;
    final taskCount = state.cards.where((c) => c.issueType == IssueType.task).length;

    final urgentCount = state.cards.where((c) => c.priority == TaskPriority.urgent).length;
    final highCount = state.cards.where((c) => c.priority == TaskPriority.high).length;
    final overdueCount = state.boardOverdueCount;
    final lateDoneCount = state.boardCompletedLateCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${board?.name ?? "Project"} Health',
                style: const TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.deepMidnight,
                          valueColor: const AlwaysStoppedAnimation(AppColors.electricTeal),
                          strokeWidth: 6,
                        ),
                        Center(
                          child: Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(
                              color: AppColors.offWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completed of $total issues resolved',
                          style: const TextStyle(
                            color: AppColors.offWhite,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${total - completed} remaining in active sprint workflow',
                          style: const TextStyle(
                            color: AppColors.mutedSilver,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Issue Distribution by Type',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              DistributionRow(
                label: 'Tasks',
                count: taskCount,
                total: total,
                color: AppColors.electricTeal,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'Stories',
                count: storyCount,
                total: total,
                color: AppColors.featureColor,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'Bugs',
                count: bugCount,
                total: total,
                color: AppColors.bugColor,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'Epics',
                count: epicCount,
                total: total,
                color: AppColors.epicColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Risk & Priority Overview',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              DistributionRow(
                label: 'Urgent Priority',
                count: urgentCount,
                total: total,
                color: AppColors.urgentRed,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'High Priority',
                count: highCount,
                total: total,
                color: AppColors.highOrange,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'Past Due (Active Overdue)',
                count: overdueCount,
                total: total,
                color: AppColors.urgentRed,
              ),
              const SizedBox(height: 8),
              DistributionRow(
                label: 'Finished Late (Past SLA)',
                count: lateDoneCount,
                total: total,
                color: AppColors.highOrange,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
