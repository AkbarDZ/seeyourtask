import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/incoming_invitation_model.dart';

class NotificationSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const NotificationSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class OutgoingJoinStatusTile extends StatelessWidget {
  final BoardJoinRequestModel request;

  const OutgoingJoinStatusTile({
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final title = request.boardName.isNotEmpty ? request.boardName : 'Project Workspace';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.softAqua.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.hourglass_top_rounded, color: AppColors.softAqua, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Awaiting confirmation by the project owner',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.highOrange.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'PENDING',
              style: TextStyle(
                color: AppColors.highOrange,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IncomingInvitationTile extends StatelessWidget {
  final IncomingInvitationModel invitation;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const IncomingInvitationTile({
    super.key,
    required this.invitation,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            invitation.boardName,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            '${invitation.inviterName} invited you as ${invitation.role.label}',
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: onDecline,
                child: const Text(
                  'Decline',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricTeal,
                  foregroundColor: AppColors.deepMidnight,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Accept'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PendingClientRequestGroupTile extends StatelessWidget {
  final String boardKey;
  final String boardName;
  final int count;
  final String latestTitle;
  final VoidCallback onReview;

  const PendingClientRequestGroupTile({
    super.key,
    required this.boardKey,
    required this.boardName,
    required this.count,
    required this.latestTitle,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warningYellow.withAlpha(135)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.warningYellow.withAlpha(28),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              boardKey,
              style: const TextStyle(
                color: AppColors.warningYellow,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  boardName,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$count pending request${count > 1 ? "s" : ""} • $latestTitle',
                  style: const TextStyle(
                    color: AppColors.warningYellow,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onReview,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warningYellow,
              foregroundColor: AppColors.deepMidnight,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Review'),
          ),
        ],
      ),
    );
  }
}

