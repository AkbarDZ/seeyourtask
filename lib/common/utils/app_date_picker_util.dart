import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class AppDatePickerUtil {
  const AppDatePickerUtil._();

  /// Opens a customized date range picker matching the SeeYourTask dark theme.
  static Future<DateTimeRange?> pickDateRange(
    BuildContext context, {
    DateTimeRange? initialRange,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final now = DateTime.now();
    final effectiveFirst = firstDate ?? DateTime(now.year - 1, 1, 1);
    final effectiveLast = lastDate ?? DateTime(now.year + 2, 12, 31);

    return showDateRangePicker(
      context: context,
      firstDate: effectiveFirst,
      lastDate: effectiveLast,
      initialDateRange: initialRange ??
          DateTimeRange(
            start: now,
            end: now.add(const Duration(days: 5)),
          ),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: AppColors.deepMidnight,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.electricTeal,
              onPrimary: AppColors.deepMidnight,
              surface: AppColors.darkTealSlate,
              onSurface: AppColors.offWhite,
              secondary: AppColors.softAqua,
              outline: AppColors.cardBorder,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: AppColors.darkTealSlate,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: AppColors.darkTealSlate,
              headerBackgroundColor: AppColors.deepMidnight,
              headerForegroundColor: AppColors.offWhite,
              surfaceTintColor: Colors.transparent,
              rangeSelectionBackgroundColor:
                  AppColors.electricTeal.withAlpha(50),
              rangePickerBackgroundColor: AppColors.darkTealSlate,
              rangePickerHeaderBackgroundColor: AppColors.deepMidnight,
              rangePickerHeaderForegroundColor: AppColors.offWhite,
              rangePickerSurfaceTintColor: Colors.transparent,
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.deepMidnight;
                }
                return AppColors.offWhite;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.electricTeal;
                }
                return null;
              }),
              todayForegroundColor:
                  const WidgetStatePropertyAll(AppColors.softAqua),
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
