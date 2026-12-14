import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/common/widgets/badges/priority_badge.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';

class ClientRequestCard extends StatelessWidget {
  final ClientRequestModel req;
  final DateFormat dateFmt;

  const ClientRequestCard({
    super.key,
    required this.req,
    required this.dateFmt,
  });

  Color get _statusColor {
    switch (req.status) {
      case ClientRequestStatus.approved:
        return AppColors.featureColor;
      case ClientRequestStatus.rejected:
        return AppColors.urgentRed;
      case ClientRequestStatus.pending:
        return AppColors.highOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _statusColor.withAlpha(110)),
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
                  req.requestType.label,
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              PriorityBadge(priority: req.priority, showIcon: false),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _statusColor.withAlpha(160)),
                ),
                child: Text(
                  req.status.label,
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
            req.title,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (req.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              req.description,
              style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12, height: 1.35),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'By ${req.requesterName} • ${dateFmt.format(req.createdAt.toLocal())}',
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 10.5),
          ),
          if (req.adminResponse != null && req.adminResponse!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _statusColor.withAlpha(90)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Response${req.reviewerName != null ? " (${req.reviewerName})" : ""}:',
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    req.adminResponse!,
                    style: const TextStyle(color: AppColors.offWhite, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

