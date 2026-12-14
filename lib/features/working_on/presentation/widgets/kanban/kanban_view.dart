import 'package:flutter/material.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'kanban_column.dart';

class KanbanView extends StatelessWidget {
  final AppStateProvider state;
  final ValueChanged<TaskCardModel> onTaskTap;
  final ValueChanged<String> onAddTaskInList;

  const KanbanView({
    super.key,
    required this.state,
    required this.onTaskTap,
    required this.onAddTaskInList,
  });

  @override
  Widget build(BuildContext context) {
    if (state.lists.isEmpty) {
      return const Center(
        child: Text(
          'No workflow columns available.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: state.lists.length,
      itemBuilder: (context, index) {
        final list = state.lists[index];
        final tasksInList = state.cards.where((c) => c.listId == list.id).toList();

        final isFirst = index == 0;
        final isLast = index == state.lists.length - 1;

        return KanbanColumn(
          list: list,
          tasks: tasksInList,
          isFirstList: isFirst,
          isLastList: isLast,
          canCreateTask: state.canCreateTask,
          onTaskTap: onTaskTap,
          onAdvanceTask: (task) async {
            final err = await state.advanceCardToNextList(task.id);
            if (err != null && context.mounted) {
              AppToast.error(context, err);
            }
          },
          onRegressTask: (task) async {
            final err = await state.regressCardToPreviousList(task.id);
            if (err != null && context.mounted) {
              AppToast.error(context, err);
            }
          },
          onDropTask: (task, targetListId) async {
            final err = await state.moveCardToList(task.id, targetListId);
            if (err != null && context.mounted) {
              AppToast.error(context, err);
            }
          },
          canMoveTask: (task) => state.canMoveTask(task),
          needsReviewerWarning: (task) => state.taskNeedsReviewerWarning(task),
          onAddTask: () => onAddTaskInList(list.id),
        );
      },
    );
  }
}
