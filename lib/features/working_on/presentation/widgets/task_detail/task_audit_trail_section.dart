import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/task_activity_model.dart';

class TaskAuditTrailSection extends StatefulWidget {
  final String cardId;

  const TaskAuditTrailSection({
    super.key,
    required this.cardId,
  });

  @override
  State<TaskAuditTrailSection> createState() => _TaskAuditTrailSectionState();
}

class _TaskAuditTrailSectionState extends State<TaskAuditTrailSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppStateProvider>().loadTaskActivities(widget.cardId);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TaskAuditTrailSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardId != widget.cardId) {
      context.read<AppStateProvider>().loadTaskActivities(widget.cardId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activities = state.getTaskActivities(widget.cardId);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.history_toggle_off_rounded,
                size: 15,
                color: AppColors.softAqua,
              ),
              const SizedBox(width: 6),
              const Text(
                'AUDIT TRAIL & HISTORY',
                style: TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.darkTealSlate,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${activities.length} events',
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: Text(
                  'No activity recorded yet.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length > 5 ? 5 : activities.length,
              separatorBuilder: (_, index) => const Divider(
                color: AppColors.cardBorder,
                height: 12,
                thickness: 0.5,
              ),
              itemBuilder: (context, index) {
                return _AuditActivityItem(activity: activities[index]);
              },
            ),
        ],
      ),
    );
  }
}

class _AuditActivityItem extends StatelessWidget {
  final TaskActivityModel activity;

  const _AuditActivityItem({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: AppColors.darkTealSlate,
          child: Text(
            activity.actorName.isNotEmpty ? activity.actorName[0].toUpperCase() : '?',
            style: const TextStyle(
              color: AppColors.electricTeal,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      activity.actorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    activity.relativeTime,
                    style: const TextStyle(
                      color: AppColors.mutedSilver,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                activity.description,
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
