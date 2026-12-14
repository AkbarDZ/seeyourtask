import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/projects/presentation/widgets/project_settings/role_selector_sheet.dart';

class ProjectJoinRequestsSheet extends StatelessWidget {
  final BoardModel board;

  const ProjectJoinRequestsSheet({
    super.key,
    required this.board,
  });

  static Future<void> show(BuildContext context, BoardModel board) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectJoinRequestsSheet(board: board),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(board.id) ?? board;
    final requests = state.pendingJoinRequests
        .where((r) => r.boardId == liveBoard.id)
        .toList();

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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(30),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  liveBoard.key,
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Incoming Join Requests (${requests.length})',
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      liveBoard.name,
                      style: const TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: AppColors.mutedSilver, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (requests.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              child: const Column(
                children: [
                  Icon(Icons.mark_email_read_outlined, size: 36, color: AppColors.softAqua),
                  SizedBox(height: 12),
                  Text(
                    'No pending applicants',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'All invite requests for this project have been reviewed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: requests.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final req = requests[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.highOrange.withAlpha(40),
                              child: Text(
                                req.userDisplayName.isNotEmpty
                                    ? req.userDisplayName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: AppColors.highOrange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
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
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (req.userEmail.isNotEmpty)
                                    Text(
                                      req.userEmail,
                                      style: const TextStyle(
                                        color: AppColors.mutedSilver,
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () async {
                                final err = await state.rejectJoinRequest(req.id);
                                if (!context.mounted) return;
                                if (err == null) {
                                  AppToast.info(
                                    context,
                                    'Declined request from ${req.userDisplayName}.',
                                  );
                                } else {
                                  AppToast.error(context, err);
                                }
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.urgentRed,
                                size: 18,
                              ),
                              tooltip: 'Decline',
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final err = await state.approveJoinRequest(
                                    req.id,
                                    BoardMemberRole.client,
                                  );
                                  if (!context.mounted) return;
                                  if (err == null) {
                                    AppToast.success(
                                      context,
                                      'Approved ${req.userDisplayName} as Watcher.',
                                    );
                                  } else {
                                    AppToast.error(context, err);
                                  }
                                },
                                icon: const Icon(Icons.visibility_outlined, size: 14),
                                label: const Text('Approve (Watcher)'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.electricTeal,
                                  foregroundColor: AppColors.deepMidnight,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => RoleSelectorSheet.show(
                                context: context,
                                heading: 'Approve & Appoint Role for ${req.userDisplayName}',
                                subheading: 'Select permission role in "${liveBoard.name}":',
                                selectedRole: BoardMemberRole.client,
                                onSelectRole: (role) async {
                                  final err = await state.approveJoinRequest(req.id, role);
                                  if (!context.mounted) return;
                                  if (err == null) {
                                    AppToast.success(
                                      context,
                                      'Approved ${req.userDisplayName} as ${role.label}.',
                                    );
                                  } else {
                                    AppToast.error(context, err);
                                  }
                                },
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.softAqua,
                                side: const BorderSide(color: AppColors.cardBorder),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Change Role...'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
