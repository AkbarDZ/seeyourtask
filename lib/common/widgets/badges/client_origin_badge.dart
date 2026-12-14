import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

/// Compact amber badge highlighting tasks created from an approved Client Request.
class ClientOriginBadge extends StatelessWidget {
  final bool compact;
  final String? requesterName;

  const ClientOriginBadge({
    super.key,
    this.compact = true,
    this.requesterName,
  });

  @override
  Widget build(BuildContext context) {
    final cleanRequester = requesterName?.trim();
    final label = compact || cleanRequester == null || cleanRequester.isEmpty
        ? 'Client Request'
        : 'Client: $cleanRequester';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2.5 : 3.5,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningYellow.withAlpha(28),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.warningYellow.withAlpha(155)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.campaign_rounded,
            size: compact ? 11 : 12.5,
            color: AppColors.warningYellow,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.warningYellow,
                fontSize: compact ? 9.5 : 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prominent banner displayed inside Task Details for client-originated tasks.
class ClientOriginBanner extends StatelessWidget {
  final String? requesterName;

  const ClientOriginBanner({
    super.key,
    this.requesterName,
  });

  @override
  Widget build(BuildContext context) {
    final cleanName = requesterName?.trim();
    final subtitle = cleanName != null && cleanName.isNotEmpty
        ? 'Submitted via Client / Watcher Portal by $cleanName and approved by Admin.'
        : 'Converted from an approved Client / Watcher Portal request.';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.warningYellow.withAlpha(22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warningYellow.withAlpha(140)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.campaign_rounded,
              color: AppColors.warningYellow,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Client Request Origin',
                  style: TextStyle(
                    color: AppColors.warningYellow,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
