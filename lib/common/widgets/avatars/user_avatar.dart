import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

/// Displays a circular user avatar photo with clean fallback to monogram initials.
class UserAvatar extends StatelessWidget {
  final String displayName;
  final String? avatarUrl;
  final double radius;
  final Color accentColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    required this.displayName,
    this.avatarUrl,
    this.radius = 20,
    this.accentColor = AppColors.electricTeal,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 0,
  });

  String get _initial {
    final trimmed = displayName.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final cleanUrl = avatarUrl?.trim();
    final hasImage = cleanUrl != null && cleanUrl.isNotEmpty;

    final fallback = Center(
      child: Text(
        _initial,
        style: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.bold,
          fontSize: (radius * 0.72).clamp(11.0, 30.0),
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? AppColors.deepMidnight,
        border: borderWidth > 0 && borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      child: ClipOval(
        child: hasImage
            ? Image.network(
                cleanUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return fallback;
                },
              )
            : fallback,
      ),
    );
  }
}
