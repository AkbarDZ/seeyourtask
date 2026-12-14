import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'client_request_approve_dialog.dart';

class ClientRequestReviewCard extends StatelessWidget {
  final ClientRequestModel request;
  final List<BoardMemberModel> members;
  final List<BoardListModel> lists;
  final Future<void> Function(
    ClientRequestStatus status,
    ClientRequestDecisionResult decision,
  ) onReview;

  const ClientRequestReviewCard({
    super.key,
    required this.request,
    required this.members,
    required this.lists,
    required this.onReview,
  });

  Color get _statusColor {
    switch (request.status) {
      case ClientRequestStatus.approved:
        return AppColors.featureColor;
      case ClientRequestStatus.rejected:
        return AppColors.urgentRed;
      case ClientRequestStatus.pending:
        return AppColors.warningYellow;
    }
  }

  Future<void> _openDecisionDialog(
    BuildContext context,
    ClientRequestStatus targetStatus,
  ) async {
    final decision = await ClientRequestApproveDialog.show(
      context,
      request: request,
      targetStatus: targetStatus,
      members: members,
      lists: lists,
    );
    if (decision != null) {
      await onReview(targetStatus, decision);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('MMM d • HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _statusColor.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.deepMidnight,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  request.requestType.label,
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              PriorityBadge(priority: request.priority, showIcon: false),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _statusColor.withAlpha(160)),
                ),
                child: Text(
                  request.status.label,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            request.title,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (request.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              request.description,
              style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12.5, height: 1.35),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Requested by ${request.requesterName} • ${dateFmt.format(request.createdAt.toLocal())}',
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
          ),
          if (request.adminResponse != null && request.adminResponse!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                'Response: ${request.adminResponse!}',
                style: const TextStyle(color: AppColors.offWhite, fontSize: 12),
              ),
            ),
          ],
          if (request.status == ClientRequestStatus.pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _openDecisionDialog(context, ClientRequestStatus.rejected),
                    icon: const Icon(Icons.close_rounded, size: 15),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.urgentRed,
                      side: BorderSide(color: AppColors.urgentRed.withAlpha(150)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _openDecisionDialog(context, ClientRequestStatus.approved),
                    icon: const Icon(Icons.check_rounded, size: 15),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricTeal,
                      foregroundColor: AppColors.deepMidnight,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

