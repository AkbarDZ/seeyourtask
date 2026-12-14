import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';

class PendingJoinRequestsBanner extends StatelessWidget {
  const PendingJoinRequestsBanner({super.key});

  void _showRolePicker(BuildContext context, BoardJoinRequestModel request, AppStateProvider state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.darkTealSlate,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Approve ${request.userDisplayName}?',
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Select role to grant in this project workspace.',
              style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ListTile(
              tileColor: AppColors.deepMidnight,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.code_rounded, color: AppColors.softAqua),
              title: const Text('Member (Handled By)', style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Standard developer assignee permissions', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
              onTap: () {
                Navigator.of(ctx).pop();
                state.approveJoinRequest(request.id, BoardMemberRole.developer);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              tileColor: AppColors.deepMidnight,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.visibility_rounded, color: AppColors.featureColor),
              title: const Text('Watcher / Client (Watched By)', style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Read-only observer permissions', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
              onTap: () {
                Navigator.of(ctx).pop();
                state.approveJoinRequest(request.id, BoardMemberRole.client);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              tileColor: AppColors.deepMidnight,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.bug_report_rounded, color: AppColors.epicColor),
              title: const Text('Reporter (Spotted By)', style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Can file issues and requirements', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
              onTap: () {
                Navigator.of(ctx).pop();
                state.approveJoinRequest(request.id, BoardMemberRole.reporter);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              tileColor: AppColors.deepMidnight,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.electricTeal),
              title: const Text('Co-Admin (Squad Lead)', style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Full project administrative permissions', style: TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
              onTap: () {
                Navigator.of(ctx).pop();
                state.approveJoinRequest(request.id, BoardMemberRole.lead);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final requests = state.pendingJoinRequests;
    if (requests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.highOrange.withAlpha(150)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.highOrange, size: 18),
              const SizedBox(width: 8),
              Text(
                'PENDING JOIN APPROVALS (${requests.length})',
                style: const TextStyle(
                  color: AppColors.highOrange,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => state.refreshData(),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.refresh_rounded, color: AppColors.mutedSilver, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Security Gate: Users below entered your project code and await manual confirmation.',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
          ),
          const SizedBox(height: 10),
          ...requests.map(
            (req) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.highOrange.withAlpha(40),
                    child: Text(
                      req.userDisplayName.isNotEmpty ? req.userDisplayName[0].toUpperCase() : '?',
                      style: const TextStyle(color: AppColors.highOrange, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.userDisplayName,
                          style: const TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        if (req.boardName.isNotEmpty)
                          Text(
                            'Requesting to join "${req.boardName}"',
                            style: const TextStyle(color: AppColors.softAqua, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        if (req.userEmail.isNotEmpty)
                          Text(req.userEmail, style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => state.rejectJoinRequest(req.id),
                    icon: const Icon(Icons.close_rounded, color: AppColors.urgentRed, size: 18),
                    tooltip: 'Decline',
                  ),
                  ElevatedButton(
                    onPressed: () => _showRolePicker(context, req, state),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricTeal,
                      foregroundColor: AppColors.deepMidnight,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Approve', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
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
