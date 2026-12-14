import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/feedback/app_overlay_toast_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class AppToast {
  const AppToast._();

  static OverlayEntry? _activeEntry;
  static String? _lastMessage;
  static DateTime? _lastShownAt;

  static void _removeActiveEntry() {
    try {
      _activeEntry?.remove();
    } catch (_) {}
    _activeEntry = null;
  }

  static void success(BuildContext context, String message, {Duration? duration}) {
    show(
      context,
      message: message,
      icon: Icons.check_circle_rounded,
      accentColor: AppColors.electricTeal,
      duration: duration ?? const Duration(milliseconds: 1800),
    );
  }

  static void error(BuildContext context, String message, {Duration? duration}) {
    show(
      context,
      message: message,
      icon: Icons.error_outline_rounded,
      accentColor: AppColors.urgentRed,
      duration: duration ?? const Duration(seconds: 4),
    );
  }

  static void warning(BuildContext context, String message, {Duration? duration}) {
    show(
      context,
      message: message,
      icon: Icons.warning_amber_rounded,
      accentColor: AppColors.highOrange,
      duration: duration ?? const Duration(seconds: 4),
    );
  }

  static void info(BuildContext context, String message, {Duration? duration}) {
    show(
      context,
      message: message,
      icon: Icons.info_outline_rounded,
      accentColor: AppColors.softAqua,
      duration: duration ?? const Duration(milliseconds: 1800),
    );
  }

  static void show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color accentColor,
    Duration duration = const Duration(milliseconds: 1800),
  }) {
    if (!context.mounted) return;

    final now = DateTime.now();
    if (_lastMessage == message &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < const Duration(milliseconds: 2500)) {
      return;
    }

    final isPriority =
        accentColor == AppColors.urgentRed || accentColor == AppColors.highOrange;
    if (!isPriority &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < const Duration(milliseconds: 1200)) {
      return;
    }

    final overlay = Overlay.maybeOf(context, rootOverlay: true) ??
        Overlay.maybeOf(context);
    if (overlay == null) return;

    _lastMessage = message;
    _lastShownAt = now;
    _removeActiveEntry();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => AppOverlayToastCard(
        key: UniqueKey(),
        message: message,
        icon: icon,
        accentColor: accentColor,
        duration: duration,
        onDismissed: () {
          if (_activeEntry == entry) {
            _removeActiveEntry();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }
}
