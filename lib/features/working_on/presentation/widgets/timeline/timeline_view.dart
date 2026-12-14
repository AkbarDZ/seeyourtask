import 'package:flutter/material.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'timeline_calendar_math.dart';
import 'widgets/timeline_grid_header.dart';
import 'widgets/timeline_task_left_tile.dart';
import 'widgets/gantt_bar_item.dart';

class TimelineView extends StatefulWidget {
  final AppStateProvider state;
  final ValueChanged<TaskCardModel> onTaskTap;

  const TimelineView({
    super.key,
    required this.state,
    required this.onTaskTap,
  });

  @override
  State<TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<TimelineView> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _leftVerticalController = ScrollController();
  final ScrollController _rightVerticalController = ScrollController();
  late TimelineCalendarMath _math;

  bool _isSyncingLeft = false;
  bool _isSyncingRight = false;

  @override
  void initState() {
    super.initState();
    _recalculateMath();
    _leftVerticalController.addListener(_syncLeftToRight);
    _rightVerticalController.addListener(_syncRightToLeft);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToToday(animate: false));
  }

  @override
  void didUpdateWidget(covariant TimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _recalculateMath();
  }

  @override
  void dispose() {
    _leftVerticalController.removeListener(_syncLeftToRight);
    _rightVerticalController.removeListener(_syncRightToLeft);
    _horizontalController.dispose();
    _leftVerticalController.dispose();
    _rightVerticalController.dispose();
    super.dispose();
  }

  void _syncLeftToRight() {
    if (_isSyncingLeft) return;
    _isSyncingRight = true;
    if (_rightVerticalController.hasClients &&
        _rightVerticalController.offset != _leftVerticalController.offset) {
      _rightVerticalController.jumpTo(_leftVerticalController.offset);
    }
    _isSyncingRight = false;
  }

  void _syncRightToLeft() {
    if (_isSyncingRight) return;
    _isSyncingLeft = true;
    if (_leftVerticalController.hasClients &&
        _leftVerticalController.offset != _rightVerticalController.offset) {
      _leftVerticalController.jumpTo(_rightVerticalController.offset);
    }
    _isSyncingLeft = false;
  }

  void _recalculateMath() {
    final allDates = widget.state.cards
        .expand((c) => [c.startDate, c.dueDate])
        .whereType<DateTime>()
        .toList();
    _math = TimelineCalendarMath.fromTasks(allDates);
  }

  void _jumpToToday({bool animate = true}) {
    if (!_horizontalController.hasClients) return;
    final target = (_math.todayOffset - 80).clamp(
      0.0,
      _horizontalController.position.maxScrollExtent,
    );

    if (animate) {
      _horizontalController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _horizontalController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.state.cards;

    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'No tasks available in this project yet.',
          style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
        ),
      );
    }

    final scheduledCount =
        tasks.where((t) => t.startDate != null && t.dueDate != null).length;

    return Stack(
      children: [
        Column(
          children: [
            // Top information & stats banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: AppColors.darkTealSlate,
              child: Row(
                children: [
                  const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.softAqua),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Tap any bar to adjust start & deadline period',
                      style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                    ),
                  ),
                  Text(
                    '$scheduledCount of ${tasks.length} scheduled',
                    style: const TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Main Split Gantt Table
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pinned Left Column (Work & Status)
                  SizedBox(
                    width: TimelineCalendarMath.leftColumnWidth,
                    child: Column(
                      children: [
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.centerLeft,
                          decoration: const BoxDecoration(
                            color: AppColors.darkTealSlate,
                            border: Border(
                              right: BorderSide(color: AppColors.cardBorder, width: 1.5),
                              bottom: BorderSide(color: AppColors.cardBorder, width: 1),
                            ),
                          ),
                          child: const Text(
                            'Work & Status',
                            style: TextStyle(
                              color: AppColors.mutedSilver,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: _leftVerticalController,
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              final stage = widget.state.lists.firstWhere(
                                (l) => l.id == task.listId,
                                orElse: () => const BoardListModel(
                                  id: '',
                                  boardId: '',
                                  title: 'Stage',
                                  position: 0,
                                ),
                              );
                              return TimelineTaskLeftTile(
                                task: task,
                                stageTitle: stage.title,
                                isDoneStage: stage.isDoneStage,
                                needsReviewerWarning:
                                    widget.state.taskNeedsReviewerWarning(task),
                                onTap: () => widget.onTaskTap(task),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Horizontally Scrollable Calendar Track
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _horizontalController,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: _math.totalTimelineWidth,
                        child: Column(
                          children: [
                            TimelineGridHeader(math: _math),
                            Expanded(
                              child: ListView.builder(
                                controller: _rightVerticalController,
                                itemCount: tasks.length,
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
                                  return GanttBarItem(
                                    task: task,
                                    math: _math,
                                    isDone: widget.state.isDoneList(task.listId),
                                    canReschedule: widget.state.canRescheduleTask(task),
                                    onReschedule: (start, due) async {
                                      final err = await widget.state.updateTaskDates(
                                        task.id,
                                        start,
                                        due,
                                      );
                                      if (err != null && context.mounted) {
                                        AppToast.error(context, err);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Jira-style "Today" Quick Jump Floating Button
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'timeline_today_btn',
            onPressed: () => _jumpToToday(animate: true),
            backgroundColor: AppColors.darkTealSlate,
            foregroundColor: AppColors.electricTeal,
            elevation: 4,
            icon: const Icon(Icons.today_rounded, size: 16),
            label: const Text(
              'Today',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
