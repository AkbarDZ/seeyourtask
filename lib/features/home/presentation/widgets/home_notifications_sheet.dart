import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/project_join_requests_sheet.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'notification_section_widgets.dart';

class HomeNotificationsSheet extends StatelessWidget {
  const HomeNotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const HomeNotificationsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final pendingClientReqs = state.allPendingClientRequests;
    final pendingRequests = state.pendingJoinRequests;
    final outgoingRequests = state.myOutgoingJoinRequests;
    final invitations = state.incomingInvitations;

    final Map<String, List<ClientRequestModel>> clientReqsByBoard = {};
    for (final req in pendingClientReqs) {
      clientReqsByBoard.putIfAbsent(req.boardId, () => []).add(req);
    }

    final Map<String, List<BoardJoinRequestModel>> requestsByBoard = {};
    for (final req in pendingRequests) {
      requestsByBoard.putIfAbsent(req.boardId, () => []).add(req);
    }

    final totalCount = pendingClientReqs.length +
        pendingRequests.length +
        outgoingRequests.length +
        invitations.length;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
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
          Row(
            children: [
              const Icon(Icons.notifications_rounded, color: AppColors.softAqua, size: 22),
              const SizedBox(width: 8),
              const Text(
                'Notifications',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 8),
              if (totalCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.electricTeal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$totalCount',
                    style: const TextStyle(
                      color: AppColors.deepMidnight,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: AppColors.mutedSilver, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (totalCount == 0)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: const Column(
                children: [
                  Icon(Icons.notifications_off_outlined, size: 36, color: AppColors.mutedSilver),
                  SizedBox(height: 12),
                  Text(
                    'All caught up!',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'No pending join requests or project invitations at this time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (clientReqsByBoard.isNotEmpty) ...[
                    NotificationSectionHeader(
                      title: 'PENDING CLIENT REQUESTS (${pendingClientReqs.length})',
                      icon: Icons.rate_review_outlined,
                      color: AppColors.warningYellow,
                    ),
                    const SizedBox(height: 8),
                    ...clientReqsByBoard.entries.map((entry) {
                      final board = state.getBoardById(entry.key);
                      final reqs = entry.value;
                      return PendingClientRequestGroupTile(
                        boardKey: board?.key ?? 'PRJ',
                        boardName: board?.name ?? 'Project Workspace',
                        count: reqs.length,
                        latestTitle: reqs.first.title,
                        onReview: () {
                          Navigator.of(context).pop();
                          if (board != null && state.activeBoard?.id != board.id) {
                            state.setActiveBoard(board, navigateToWorkspace: false);
                          }
                          state.setNavigationTab(AppNavigationTab.clientRequests);
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                  if (requestsByBoard.isNotEmpty) ...[
                    NotificationSectionHeader(
                      title: 'INCOMING JOIN APPROVALS (${pendingRequests.length})',
                      icon: Icons.shield_outlined,
                      color: AppColors.highOrange,
                    ),
                    const SizedBox(height: 8),
                    ...requestsByBoard.entries.map((entry) {
                      final boardId = entry.key;
                      final reqs = entry.value;
                      final boardName = reqs.first.boardName.isNotEmpty
                          ? reqs.first.boardName
                          : 'Project';
                      final boardKey = reqs.first.boardKey;
                      final matchingBoard = state.getBoardById(boardId) ??
                          BoardModel(
                            id: boardId,
                            name: boardName,
                            description: '',
                            key: boardKey,
                            createdBy: state.user.id,
                            createdAt: DateTime.now(),
                          );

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
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.electricTeal.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                boardKey,
                                style: const TextStyle(
                                  color: AppColors.electricTeal,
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
                                    '${reqs.length} applicant${reqs.length > 1 ? "s" : ""} waiting for approval',
                                    style: const TextStyle(
                                      color: AppColors.highOrange,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                ProjectJoinRequestsSheet.show(context, matchingBoard);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.electricTeal,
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
                    }),
                    const SizedBox(height: 16),
                  ],
                  if (outgoingRequests.isNotEmpty) ...[
                    NotificationSectionHeader(
                      title: 'MY SENT JOIN REQUESTS (${outgoingRequests.length})',
                      icon: Icons.schedule_send_rounded,
                      color: AppColors.softAqua,
                    ),
                    const SizedBox(height: 8),
                    ...outgoingRequests.map((req) => OutgoingJoinStatusTile(request: req)),
                    const SizedBox(height: 16),
                  ],
                  if (invitations.isNotEmpty) ...[
                    NotificationSectionHeader(
                      title: 'PROJECT INVITATIONS (${invitations.length})',
                      icon: Icons.mail_outline_rounded,
                      color: AppColors.softAqua,
                    ),
                    const SizedBox(height: 8),
                    ...invitations.map(
                      (inv) => IncomingInvitationTile(
                        invitation: inv,
                        onDecline: () => state.declineIncomingInvite(inv.id),
                        onAccept: () {
                          Navigator.of(context).pop();
                          state.acceptIncomingInvite(inv);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
