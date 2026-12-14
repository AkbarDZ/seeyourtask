import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  final bool showIcon;

  const PriorityBadge({
    super.key,
    required this.priority,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    IconData iconData;

    switch (priority) {
      case TaskPriority.urgent:
        badgeColor = AppColors.urgentRed;
        iconData = Icons.keyboard_double_arrow_up_rounded;
        break;
      case TaskPriority.high:
        badgeColor = AppColors.highOrange;
        iconData = Icons.keyboard_arrow_up_rounded;
        break;
      case TaskPriority.medium:
        badgeColor = AppColors.softAqua;
        iconData = Icons.drag_handle_rounded;
        break;
      case TaskPriority.low:
        badgeColor = AppColors.lowSilver;
        iconData = Icons.keyboard_arrow_down_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(35),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: badgeColor.withAlpha(90),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              iconData,
              size: 13,
              color: badgeColor,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            priority.label,
            style: TextStyle(
              color: badgeColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
