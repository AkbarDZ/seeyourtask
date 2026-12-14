import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/task_detail_sheet.dart';
import 'widgets/home_metrics_grid.dart';
import 'widgets/home_notifications_sheet.dart';
import 'widgets/home_task_tile.dart';
import 'widgets/home_welcome_header.dart';
import 'widgets/sprint_health_card.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _selectedFilter = 0; // 0: Active, 1: Past Due, 2: Completed

  List<TaskCardModel> _sortByUrgency(List<TaskCardModel> items, AppStateProvider state) {
    final copy = List<TaskCardModel>.from(items);
    copy.sort((a, b) {
      final aDone = state.isDoneList(a.listId);
      final bDone = state.isDoneList(b.listId);
      final aAlert = a.isOverdue(isDone: aDone) || a.isFinishedLate(isDone: aDone);
      final bAlert = b.isOverdue(isDone: bDone) || b.isFinishedLate(isDone: bDone);
      if (aAlert != bAlert) return aAlert ? -1 : 1;
      final aDue = a.dueDate;
      final bDue = b.dueDate;
      if (aDue != null && bDue != null) return aDue.compareTo(bDue);
      if (aDue != null) return -1;
      if (bDue != null) return 1;
      return 0;
    });
    return copy;
  }

  void _openTaskDetail(BuildContext context, TaskCardModel task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TaskDetailSheet(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activeTasks = _sortByUrgency(state.myAssignedTasks, state);
    final overdueTasks = _sortByUrgency(state.myOverdueTasks, state);
    final completedTasks = _sortByUrgency(state.myCompletedTasks, state);

    final displayedTasks = _selectedFilter == 1
        ? overdueTasks
        : (_selectedFilter == 2 ? completedTasks : activeTasks);

    final notificationCount = state.allPendingClientRequests.length +
        state.pendingJoinRequests.length +
        state.myOutgoingJoinRequests.length +
        state.incomingInvitations.length;

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: () => state.refreshData(),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          HomeWelcomeHeader(
            user: state.user,
            activeBoard: state.activeBoard,
            roleLabel: state.currentUserRole?.label,
            notificationCount: notificationCount,
            onNotificationsTap: () => HomeNotificationsSheet.show(context),
            onProjectBadgeTap: () => state.setNavigationTab(AppNavigationTab.projects),
          ),
          const SizedBox(height: 14),
          HomeMetricsGrid(
            state: state,
            onMyOverdueTap: () {
              setState(() => _selectedFilter = overdueTasks.isNotEmpty ? 1 : 0);
            },
            onCompletedTap: () => setState(() => _selectedFilter = 2),
          ),
          const SizedBox(height: 14),
          SprintHealthCard(
            activeBoard: state.activeBoard,
            overdueCount: state.boardOverdueCount,
            completedLateCount: state.boardCompletedLateCount,
            onOpenWorkspace: () => state.setNavigationTab(AppNavigationTab.workingOn),
          ),
          const SizedBox(height: 18),
          _HomeTaskFilterBar(
            selectedIndex: _selectedFilter,
            activeCount: activeTasks.length,
            overdueCount: overdueTasks.length,
            completedCount: completedTasks.length,
            onChanged: (idx) => setState(() => _selectedFilter = idx),
          ),
          const SizedBox(height: 12),
          if (displayedTasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.darkTealSlate,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Center(
                child: Text(
                  _selectedFilter == 1
                      ? 'Great job! No overdue tasks assigned to you.'
                      : (_selectedFilter == 2
                          ? 'No completed tasks assigned to you yet.'
                          : 'No pending tasks assigned to you.'),
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12.5),
                ),
              ),
            )
          else
            ...displayedTasks.take(8).map(
                  (task) => HomeTaskTile(
                    key: ValueKey(task.id),
                    task: task,
                    onTap: () => _openTaskDetail(context, task),
                  ),
                ),
        ],
      ),
    );
  }
}

class _HomeTaskFilterBar extends StatelessWidget {
  final int selectedIndex;
  final int activeCount;
  final int overdueCount;
  final int completedCount;
  final ValueChanged<int> onChanged;

  const _HomeTaskFilterBar({
    required this.selectedIndex,
    required this.activeCount,
    required this.overdueCount,
    required this.completedCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      ('Active ($activeCount)', AppColors.electricTeal),
      ('Past Due ($overdueCount)', AppColors.urgentRed),
      ('Completed ($completedCount)', AppColors.featureColor),
    ];

    return Row(
      children: List.generate(tabs.length, (i) {
        final isSelected = selectedIndex == i;
        final color = tabs[i].$2;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < tabs.length - 1 ? 8 : 0),
            child: InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withAlpha(30) : AppColors.darkTealSlate,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? color : AppColors.cardBorder,
                  ),
                ),
                child: Center(
                  child: Text(
                    tabs[i].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? color : AppColors.mutedSilver,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
