import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import '../timeline_calendar_math.dart';

class TimelineGridHeader extends StatelessWidget {
  final TimelineCalendarMath math;

  const TimelineGridHeader({
    super.key,
    required this.math,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SizedBox(
      height: 48,
      width: math.totalTimelineWidth,
      child: Row(
        children: List.generate(math.totalDays, (index) {
          final date = math.dateAtIndex(index);
          final isToday = date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
          final isWeekend = date.weekday == DateTime.saturday ||
              date.weekday == DateTime.sunday;
          final isFirstOfMonth = date.day == 1 || index == 0;

          return Container(
            width: TimelineCalendarMath.dayWidth,
            height: 48,
            decoration: BoxDecoration(
              color: isToday
                  ? AppColors.electricTeal.withAlpha(25)
                  : (isWeekend ? AppColors.deepMidnight : AppColors.darkTealSlate),
              border: Border(
                right: BorderSide(
                  color: AppColors.cardBorder.withAlpha(80),
                  width: 1,
                ),
                bottom: const BorderSide(
                  color: AppColors.cardBorder,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isFirstOfMonth)
                  Text(
                    DateFormat('MMM').format(date).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Text(
                    DateFormat('E').format(date)[0],
                    style: TextStyle(
                      color: isWeekend
                          ? AppColors.mutedSilver.withAlpha(120)
                          : AppColors.mutedSilver,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: isToday
                      ? BoxDecoration(
                          color: AppColors.electricTeal,
                          borderRadius: BorderRadius.circular(4),
                        )
                      : null,
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isToday ? AppColors.deepMidnight : AppColors.offWhite,
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
