import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class TaskHandlersBadge extends StatelessWidget {
  final List<String> names;
  final double radius;

  const TaskHandlersBadge({
    super.key,
    required this.names,
    this.radius = 9,
  });

  @override
  Widget build(BuildContext context) {
    final cleanNames = names.map((n) => n.trim()).where((n) => n.isNotEmpty).toList();
    if (cleanNames.isEmpty) {
      return Tooltip(
        message: 'Unassigned',
        child: CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.darkTealSlate,
          child: Text(
            '?',
            style: TextStyle(
              color: AppColors.mutedSilver,
              fontSize: radius - 1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    final primary = cleanNames.first;
    final extraCount = cleanNames.length - 1;

    return Tooltip(
      message: cleanNames.join(', '),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.darkTealSlate,
            child: Text(
              primary[0].toUpperCase(),
              style: TextStyle(
                color: AppColors.electricTeal,
                fontSize: radius - 1,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (extraCount > 0) ...[
            const SizedBox(width: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.electricTeal.withAlpha(30),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.electricTeal.withAlpha(80), width: 0.6),
              ),
              child: Text(
                '+$extraCount',
                style: TextStyle(
                  color: AppColors.softAqua,
                  fontSize: (radius - 1).clamp(7, 10),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

