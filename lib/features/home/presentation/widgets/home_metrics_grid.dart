import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'metric_stat_tile.dart';

class HomeMetricsGrid extends StatelessWidget {
  final AppStateProvider state;
  final VoidCallback? onMyOverdueTap;
  final VoidCallback? onCompletedTap;

  const HomeMetricsGrid({
    super.key,
    required this.state,
    this.onMyOverdueTap,
    this.onCompletedTap,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount =
        state.cards.where((c) => state.isDoneList(c.listId)).length;
    final inProgressCount =
        state.cards.where((c) => state.isInProgressList(c.listId)).length;
    final myOverdueCount = state.myOverdueTasks.length;
    final boardOverdueCount = state.boardOverdueCount;
    final lateDoneCount = state.boardCompletedLateCount;

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.42,
      children: [
        MetricStatTile(
          title: 'Total Projects',
          value: '${state.boards.length}',
          icon: Icons.folder_open_rounded,
          accentColor: AppColors.electricTeal,
          subtitle: state.activeBoard != null
              ? 'Active: ${state.activeBoard!.key}'
              : 'No active project',
          subtitleColor: AppColors.softAqua,
          onTap: () => state.setNavigationTab(AppNavigationTab.projects),
        ),
        MetricStatTile(
          title: 'My Tasks',
          value: '${state.myAssignedTasks.length}',
          icon: Icons.assignment_ind_rounded,
          accentColor: myOverdueCount > 0 ? AppColors.urgentRed : AppColors.softAqua,
          subtitle: myOverdueCount > 0
              ? '$myOverdueCount past due!'
              : 'All on schedule',
          subtitleColor:
              myOverdueCount > 0 ? AppColors.urgentRed : AppColors.featureColor,
          onTap: onMyOverdueTap,
        ),
        MetricStatTile(
          title: 'In Progress',
          value: '$inProgressCount',
          icon: Icons.timelapse_rounded,
          accentColor:
              boardOverdueCount > 0 ? AppColors.urgentRed : AppColors.highOrange,
          subtitle: boardOverdueCount > 0
              ? '$boardOverdueCount board past due'
              : 'No overdue blockers',
          subtitleColor:
              boardOverdueCount > 0 ? AppColors.highOrange : AppColors.mutedSilver,
          onTap: () => state.setNavigationTab(AppNavigationTab.workingOn),
        ),
        MetricStatTile(
          title: 'Completed',
          value: '$completedCount',
          icon: Icons.check_circle_outline_rounded,
          accentColor: AppColors.featureColor,
          subtitle: lateDoneCount > 0
              ? '$lateDoneCount finished late'
              : '100% on time',
          subtitleColor:
              lateDoneCount > 0 ? AppColors.urgentRed : AppColors.featureColor,
          onTap: onCompletedTap,
        ),
      ],
    );
  }
}
