import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'widgets/client_request_review_card.dart';
import 'widgets/client_requests_permission_gate.dart';

class ClientRequestsScreen extends StatefulWidget {
  const ClientRequestsScreen({super.key});

  @override
  State<ClientRequestsScreen> createState() => _ClientRequestsScreenState();
}

class _ClientRequestsScreenState extends State<ClientRequestsScreen> {
  ClientRequestStatus? _filterStatus = ClientRequestStatus.pending;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activeBoard = state.activeBoard;

    if (activeBoard == null) {
      return Center(
        child: ElevatedButton(
          onPressed: () => state.setNavigationTab(AppNavigationTab.projects),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricTeal),
          child: const Text(
            'Select a Project First',
            style: TextStyle(color: AppColors.deepMidnight, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    if (!state.isCurrentUserAdmin) {
      final adminBoards = state.boards.where(state.isBoardAdmin).toList();
      return ClientRequestsPermissionGate(
        activeBoard: activeBoard,
        adminBoards: adminBoards,
        onSwitchBoard: (board) =>
            state.setActiveBoard(board, navigateToWorkspace: false),
      );
    }

    final allRequests = state.activeBoardClientRequests;
    final filtered = _filterStatus == null
        ? allRequests
        : allRequests.where((r) => r.status == _filterStatus).toList();

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: () => state.refreshActiveBoard(),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${activeBoard.name} (${activeBoard.key})',
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Review incoming requests submitted by clients & watchers.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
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
                  (ClientRequestStatus.pending, 'Pending (${state.pendingClientRequestsCount})'),
                  (
                    ClientRequestStatus.approved,
                    'Approved (${allRequests.where((r) => r.status == ClientRequestStatus.approved).length})'
                  ),
                  (
                    ClientRequestStatus.rejected,
                    'Rejected (${allRequests.where((r) => r.status == ClientRequestStatus.rejected).length})'
                  ),
                  (null, 'All (${allRequests.length})'),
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
                  Icon(Icons.inbox_outlined, size: 34, color: AppColors.softAqua),
                  SizedBox(height: 10),
                  Text(
                    'No client requests in this queue',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filtered.map(
              (req) => ClientRequestReviewCard(
                request: req,
                members: state.boardMembers,
                lists: state.lists,
                onReview: (status, decision) async {
                  final err = await state.reviewClientRequest(
                    request: req,
                    newStatus: status,
                    adminResponse: decision.adminResponse,
                    createTaskOnApprove: decision.createTask,
                    assignedHandlerIds: decision.assignedHandlerIds,
                    assignedHandlerNames: decision.assignedHandlerNames,
                    targetListId: decision.targetListId,
                    dueDate: decision.dueDate,
                  );
                  if (!context.mounted) return;
                  if (err != null) {
                    AppToast.error(context, err);
                  } else {
                    AppToast.success(
                      context,
                      status == ClientRequestStatus.approved
                          ? 'Client request approved!'
                          : 'Client request declined.',
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
