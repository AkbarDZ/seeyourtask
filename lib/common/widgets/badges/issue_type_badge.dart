import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class IssueTypeBadge extends StatelessWidget {
  final IssueType issueType;

  const IssueTypeBadge({
    super.key,
    required this.issueType,
  });

  @override
  Widget build(BuildContext context) {
    Color typeColor;
    IconData typeIcon;

    switch (issueType) {
      case IssueType.bug:
        typeColor = AppColors.bugColor;
        typeIcon = Icons.bug_report_rounded;
        break;
      case IssueType.story:
        typeColor = AppColors.featureColor;
        typeIcon = Icons.bookmark_rounded;
        break;
      case IssueType.epic:
        typeColor = AppColors.epicColor;
        typeIcon = Icons.flash_on_rounded;
        break;
      case IssueType.task:
        typeColor = AppColors.electricTeal;
        typeIcon = Icons.check_circle_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: typeColor.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: typeColor.withAlpha(80),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            typeIcon,
            size: 12,
            color: typeColor,
          ),
          const SizedBox(width: 4),
          Text(
            issueType.label,
            style: TextStyle(
              color: typeColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
