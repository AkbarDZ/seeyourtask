import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'client_request_card.dart';
import 'client_request_submit_sheet.dart';

class ClientRequestsTab extends StatefulWidget {
  final ClientPortalSnapshot snapshot;
  final Future<void> Function() onRefresh;

  const ClientRequestsTab({
    super.key,
    required this.snapshot,
    required this.onRefresh,
  });

  @override
  State<ClientRequestsTab> createState() => _ClientRequestsTabState();
}

class _ClientRequestsTabState extends State<ClientRequestsTab> {
  ClientRequestStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final allRequests = widget.snapshot.requests;
    final filtered = _filterStatus == null
        ? allRequests
        : allRequests.where((r) => r.status == _filterStatus).toList();
    final dateFmt = DateFormat('MMM d, HH:mm');

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkTealSlate,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Client Requests',
                        style: TextStyle(
                          color: AppColors.offWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Submit change requests or feedback to ${widget.snapshot.board.ownerName} & Co-Admins.',
                        style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () => ClientRequestSubmitSheet.show(context),
                  icon: const Icon(Icons.add_comment_rounded, size: 16),
                  label: const Text(
                    'New Request',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricTeal,
                    foregroundColor: AppColors.deepMidnight,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final item in [
                  (null, 'All (${allRequests.length})'),
                  (
                    ClientRequestStatus.pending,
                    'Pending (${allRequests.where((r) => r.status == ClientRequestStatus.pending).length})'
                  ),
                  (
                    ClientRequestStatus.approved,
                    'Approved (${allRequests.where((r) => r.status == ClientRequestStatus.approved).length})'
                  ),
                  (
                    ClientRequestStatus.rejected,
                    'Rejected (${allRequests.where((r) => r.status == ClientRequestStatus.rejected).length})'
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item.$2),
                      selected: _filterStatus == item.$1,
                      onSelected: (_) => setState(() => _filterStatus = item.$1),
                      backgroundColor: AppColors.darkTealSlate,
                      selectedColor: AppColors.electricTeal.withAlpha(35),
                      side: BorderSide(
                        color: _filterStatus == item.$1
                            ? AppColors.electricTeal
                            : AppColors.cardBorder,
                      ),
                      labelStyle: TextStyle(
                        color: _filterStatus == item.$1
                            ? AppColors.electricTeal
                            : AppColors.mutedSilver,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.darkTealSlate,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Column(
                children: [
                  Icon(Icons.mark_chat_read_outlined, size: 34, color: AppColors.softAqua),
                  SizedBox(height: 10),
                  Text(
                    'No client requests in this view',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tap "New Request" above to propose features, report bugs, or ask questions.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((req) => ClientRequestCard(req: req, dateFmt: dateFmt)),
        ],
      ),
    );
  }
}
