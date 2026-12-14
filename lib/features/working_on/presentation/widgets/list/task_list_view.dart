import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/common/widgets/badges/client_origin_badge.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/common/widgets/badges/issue_type_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_deadline_badge.dart';
import 'package:seeyourtask/common/widgets/badges/task_handlers_badge.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/code_review_warning_banner.dart';
import 'package:seeyourtask/features/working_on/presentation/widgets/task_detail/task_locked_banner.dart';

class TaskListView extends StatefulWidget {
  final AppStateProvider state;
  final ValueChanged<TaskCardModel> onTaskTap;

  const TaskListView({
    super.key,
    required this.state,
    required this.onTaskTap,
  });

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  String _filterQuery = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.state.cards.where((c) {
      if (_filterQuery.isEmpty) return true;
      return c.title.toLowerCase().contains(_filterQuery.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (val) => setState(() => _filterQuery = val.trim()),
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Filter issues in active board...',
              hintStyle: const TextStyle(color: AppColors.mutedSilver),
              prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.mutedSilver),
              filled: true,
              fillColor: AppColors.darkTealSlate,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final task = filtered[index];
              final list = widget.state.lists.firstWhere(
                (l) => l.id == task.listId,
                orElse: () => const BoardListModel(
                  id: '',
                  boardId: '',
                  title: 'Stage',
                  position: 0,
                ),
              );

              return _TaskListItemTile(
                task: task,
                stageTitle: list.title,
                isDone: widget.state.isDoneList(task.listId),
                needsReviewerWarning: widget.state.taskNeedsReviewerWarning(task),
                onTap: () => widget.onTaskTap(task),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TaskListItemTile extends StatelessWidget {
  final TaskCardModel task;
  final String stageTitle;
  final bool isDone;
  final bool needsReviewerWarning;
  final VoidCallback onTap;

  const _TaskListItemTile({
    required this.task,
    required this.stageTitle,
    this.isDone = false,
    this.needsReviewerWarning = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasRedAlert =
        task.isOverdue(isDone: isDone) || task.isFinishedLate(isDone: isDone);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hasRedAlert
              ? AppColors.urgentRed.withAlpha(200)
              : (needsReviewerWarning
                  ? AppColors.highOrange.withAlpha(190)
                  : AppColors.cardBorder),
          width: (hasRedAlert || needsReviewerWarning) ? 1.3 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IssueTypeBadge(issueType: task.issueType),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            stageTitle,
                            style: const TextStyle(
                              color: AppColors.softAqua,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TaskDeadlineBadge(
                            task: task,
                            isDone: isDone,
                            compact: true,
                          ),
                          if (task.isClientRequest)
                            const ClientOriginBadge(compact: true),
                          if (task.isLocked)
                            const TaskLockedChip(compact: true)
                          else if (needsReviewerWarning)
                            const CodeReviewFlagChip(compact: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PriorityBadge(priority: task.priority, showIcon: false),
                const SizedBox(width: 8),
                TaskHandlersBadge(
                  names: task.effectiveHandledByNames,
                  radius: 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
