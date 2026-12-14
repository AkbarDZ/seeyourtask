import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'kanban_task_card.dart';

class KanbanColumn extends StatelessWidget {
  final BoardListModel list;
  final List<TaskCardModel> tasks;
  final bool isFirstList;
  final bool isLastList;
  final bool canCreateTask;
  final ValueChanged<TaskCardModel> onTaskTap;
  final ValueChanged<TaskCardModel>? onAdvanceTask;
  final ValueChanged<TaskCardModel>? onRegressTask;
  final void Function(TaskCardModel task, String targetListId) onDropTask;
  final bool Function(TaskCardModel task) canMoveTask;
  final bool Function(TaskCardModel task) needsReviewerWarning;
  final VoidCallback onAddTask;

  const KanbanColumn({
    super.key,
    required this.list,
    required this.tasks,
    required this.isFirstList,
    required this.isLastList,
    required this.canCreateTask,
    required this.onTaskTap,
    this.onAdvanceTask,
    this.onRegressTask,
    required this.onDropTask,
    required this.canMoveTask,
    required this.needsReviewerWarning,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<TaskCardModel>(
      onWillAcceptWithDetails: (details) => details.data.listId != list.id,
      onAcceptWithDetails: (details) => onDropTask(details.data, list.id),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 280,
          margin: const EdgeInsets.only(right: 14),
          decoration: BoxDecoration(
            color: isHovering ? AppColors.darkTealSlate.withAlpha(240) : AppColors.darkTealSlate,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHovering ? AppColors.electricTeal : AppColors.cardBorder,
              width: isHovering ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        list.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.deepMidnight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Text(
                        '${tasks.length}',
                        style: const TextStyle(
                          color: AppColors.softAqua,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 1),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          isHovering ? 'Drop here to move' : 'No issues in ${list.title}',
                          style: TextStyle(
                            color: isHovering ? AppColors.electricTeal : AppColors.mutedSilver,
                            fontSize: 12,
                            fontWeight: isHovering ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          final canMove = canMoveTask(task);
                          final isDone = list.isDoneStage ||
                              list.title.trim().toLowerCase() == 'done';
                          final showReviewWarning = needsReviewerWarning(task);

                          return LongPressDraggable<TaskCardModel>(
                            data: task,
                            delay: const Duration(milliseconds: 200),
                            hapticFeedbackOnStart: true,
                            maxSimultaneousDrags: canMove ? 1 : 0,
                            feedback: Material(
                              color: Colors.transparent,
                              elevation: 8,
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 260,
                                child: Opacity(
                                  opacity: 0.9,
                                  child: KanbanTaskCard(
                                    task: task,
                                    onTap: () {},
                                    canMove: false,
                                    isDone: isDone,
                                    needsReviewerWarning: showReviewWarning,
                                  ),
                                ),
                              ),
                            ),
                            childWhenDragging: Container(
                              height: 80,
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: AppColors.deepMidnight.withAlpha(80),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.electricTeal.withAlpha(90),
                                  width: 1.5,
                                ),
                              ),
                              child: const Center(
                                child: Icon(Icons.swap_vert_rounded, color: AppColors.softAqua, size: 20),
                              ),
                            ),
                            child: KanbanTaskCard(
                              task: task,
                              onTap: () => onTaskTap(task),
                              onAdvance: (canMove && !isLastList && onAdvanceTask != null)
                                  ? () => onAdvanceTask!(task)
                                  : null,
                              onRegress: (canMove && !isFirstList && onRegressTask != null)
                                  ? () => onRegressTask!(task)
                                  : null,
                              canMove: canMove,
                              isDone: isDone,
                              needsReviewerWarning: showReviewWarning,
                            ),
                          );
                        },
                      ),
              ),
              if (canCreateTask)
                InkWell(
                  onTap: onAddTask,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.cardBorder)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 16, color: AppColors.softAqua),
                        SizedBox(width: 6),
                        Text(
                          'Add Issue',
                          style: TextStyle(
                            color: AppColors.softAqua,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
