
class TimelineCalendarMath {
  static const double dayWidth = 40.0;
  static const double leftColumnWidth = 145.0;
  static const double rowHeight = 52.0;

  final DateTime baseDate;
  final int totalDays;

  TimelineCalendarMath({
    required this.baseDate,
    this.totalDays = 60,
  });

  factory TimelineCalendarMath.fromTasks(List<DateTime> dates) {
    final now = DateTime.now();
    DateTime earliest = now.subtract(const Duration(days: 7));
    DateTime latest = now.add(const Duration(days: 28));

    for (final d in dates) {
      if (d.isBefore(earliest)) earliest = d.subtract(const Duration(days: 3));
      if (d.isAfter(latest)) latest = d.add(const Duration(days: 7));
    }

    final startNormalized = DateTime(earliest.year, earliest.month, earliest.day);
    final days = latest.difference(startNormalized).inDays + 10;

    return TimelineCalendarMath(
      baseDate: startNormalized,
      totalDays: days.clamp(40, 120),
    );
  }

  double get totalTimelineWidth => totalDays * dayWidth;

  double get todayOffset {
    final now = DateTime.now();
    final todayNormalized = DateTime(now.year, now.month, now.day);
    final diff = todayNormalized.difference(baseDate).inDays;
    return (diff * dayWidth).clamp(0.0, totalTimelineWidth);
  }

  double getOffsetForDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final days = normalized.difference(baseDate).inDays;
    return days * dayWidth;
  }

  double getWidthForRange(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final days = (e.difference(s).inDays + 1).clamp(1, totalDays);
    return days * dayWidth;
  }

  DateTime dateAtIndex(int index) {
    return baseDate.add(Duration(days: index));
  }
}
