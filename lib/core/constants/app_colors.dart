import 'package:flutter/material.dart';

/// App color tokens adhering strictly to the SeeYourTask brand palette.
class AppColors {
  const AppColors._();

  // Core Brand Colors
  static const Color deepMidnight = Color(0xFF0F172A); // Canvas Background
  static const Color darkTealSlate = Color(0xFF1E293B); // Card Background
  static const Color cardBorder = Color(0xFF334155); // Subtle Border
  static const Color cardBorderLight = Color(0xFF475569);
  static const Color electricTeal = Color(0xFF0EA5E9); // Primary Accent
  static const Color softAqua = Color(0xFF38BDF8); // Secondary Accent
  static const Color offWhite = Color(0xFFF8FAFC); // Primary Text
  static const Color mutedSilver = Color(0xFF94A3B8); // Secondary Text

  // Functional Badge & Alert Colors
  static const Color urgentRed = Color(0xFFEF4444);
  static const Color highOrange = Color(0xFFF97316);
  static const Color warningYellow = Color(0xFFFACC15);
  static const Color mediumAqua = Color(0xFF38BDF8);
  static const Color lowSilver = Color(0xFF94A3B8);

  // Issue Type Colors
  static const Color bugColor = Color(0xFFF43F5E);
  static const Color featureColor = Color(0xFF10B981);
  static const Color taskColor = Color(0xFF0EA5E9);
  static const Color epicColor = Color(0xFFA855F7);
}
