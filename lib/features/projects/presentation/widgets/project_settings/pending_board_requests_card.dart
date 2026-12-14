import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';

class PendingBoardRequestsCard extends StatelessWidget {
  final List<BoardJoinRequestModel> requests;
  final ValueChanged<BoardJoinRequestModel> onApproveTap;
  final ValueChanged<BoardJoinRequestModel> onDeclineTap;

  const PendingBoardRequestsCard({
    super.key,
    required this.requests,
    required this.onApproveTap,
    required this.onDeclineTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.highOrange.withAlpha(150)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.security_rounded, color: AppColors.highOrange, size: 18),
              const SizedBox(width: 8),
              Text(
                'PENDING JOIN REQUESTS (${requests.length})',
                style: const TextStyle(
                  color: AppColors.highOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Applicants below entered your project code and await manual approval.',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
          ),
          const SizedBox(height: 12),
          ...requests.map(
            (req) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.darkTealSlate,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.highOrange.withAlpha(40),
                    child: Text(
                      req.userDisplayName.isNotEmpty
                          ? req.userDisplayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: AppColors.highOrange,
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
                          req.userDisplayName,
                          style: const TextStyle(
                            color: AppColors.offWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        if (req.userEmail.isNotEmpty)
                          Text(
                            req.userEmail,
                            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onDeclineTap(req),
                    icon: const Icon(Icons.close_rounded, color: AppColors.urgentRed, size: 18),
                    tooltip: 'Decline',
                  ),
                  ElevatedButton(
                    onPressed: () => onApproveTap(req),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricTeal,
                      foregroundColor: AppColors.deepMidnight,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Approve',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

