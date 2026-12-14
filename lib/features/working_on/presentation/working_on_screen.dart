import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_invite_sheet.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/projects/presentation/widgets/project_settings/project_settings_sheet.dart';
import 'widgets/kanban/kanban_view.dart';
import 'widgets/list/task_list_view.dart';
import 'widgets/summary/summary_view.dart';
import 'widgets/task_detail/create_task_sheet.dart';
import 'widgets/task_detail/task_detail_sheet.dart';
import 'widgets/timeline/timeline_view.dart';
import 'widgets/view_selector_bar.dart';

class WorkingOnScreen extends StatelessWidget {
  const WorkingOnScreen({super.key});

  void _showTaskDetail(BuildContext context, TaskCardModel task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TaskDetailSheet(task: task),
    );
  }

  void _showCreateTask(BuildContext context, AppStateProvider state, [String? targetListId]) {
    if (!state.canCreateTask) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => CreateTaskSheet(
        lists: state.lists,
        onSubmit: ({
          required String title,
          required String description,
          required IssueType issueType,
          required TaskPriority priority,
          required String listId,
          int? storyPoints,
          DateTime? startDate,
          DateTime? dueDate,
          List<String>? handledBy,
          List<String>? handledByNames,
          String? spottedBy,
          String? spottedByName,
        }) async {
          final err = await state.addNewTask(
            title: title,
            description: description,
            issueType: issueType,
            priority: priority,
            listId: targetListId ?? listId,
            storyPoints: storyPoints,
            startDate: startDate,
            dueDate: dueDate,
            handledBy: handledBy,
            handledByNames: handledByNames,
            spottedBy: spottedBy,
            spottedByName: spottedByName,
          );
          if (!context.mounted) return;
          if (err == null) {
            AppToast.success(context, 'Task "$title" created!');
          } else {
            AppToast.error(context, err);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activeBoard = state.activeBoard;

    if (activeBoard == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppAssets.logoNoTextTransparent,
              height: 60,
              opacity: const AlwaysStoppedAnimation(0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No active project selected.',
              style: TextStyle(color: AppColors.offWhite, fontSize: 16),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => state.setNavigationTab(AppNavigationTab.projects),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricTeal),
              child: const Text(
                'Pick a Project',
                style: TextStyle(color: AppColors.deepMidnight),
              ),
            ),
          ],
        ),
      );
    }

    Widget activeViewWidget;
    switch (state.activeView) {
      case WorkingOnViewType.kanban:
        activeViewWidget = KanbanView(
          state: state,
          onTaskTap: (TaskCardModel t) => _showTaskDetail(context, t),
          onAddTaskInList: (String listId) => _showCreateTask(context, state, listId),
        );
        break;
      case WorkingOnViewType.list:
        activeViewWidget = TaskListView(
          state: state,
          onTaskTap: (TaskCardModel t) => _showTaskDetail(context, t),
        );
        break;
      case WorkingOnViewType.summary:
        activeViewWidget = SummaryView(state: state);
        break;
      case WorkingOnViewType.timeline:
        activeViewWidget = TimelineView(
          state: state,
          onTaskTap: (TaskCardModel t) => _showTaskDetail(context, t),
        );
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.deepMidnight,
      body: Column(
        children: [
          ViewSelectorBar(
            activeView: state.activeView,
            onViewChanged: (view) => state.setActiveView(view),
            onInviteTap: state.canInviteMembers
                ? () => CollabInviteSheet.show(context, activeBoard)
                : null,
            onSettingsTap: state.isBoardOwner(activeBoard)
                ? () => ProjectSettingsSheet.show(context, activeBoard)
                : null,
          ),
          Expanded(child: activeViewWidget),
        ],
      ),
      floatingActionButton: state.canCreateTask
          ? FloatingActionButton(
              onPressed: () => _showCreateTask(context, state),
              backgroundColor: AppColors.electricTeal,
              foregroundColor: AppColors.deepMidnight,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
