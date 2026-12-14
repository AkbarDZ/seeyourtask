import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientRequestDecisionResult {
  final String adminResponse;
  final bool createTask;
  final List<String> assignedHandlerIds;
  final List<String> assignedHandlerNames;
  final String? targetListId;
  final DateTime? dueDate;

  const ClientRequestDecisionResult({
    required this.adminResponse,
    required this.createTask,
    this.assignedHandlerIds = const [],
    this.assignedHandlerNames = const [],
    this.targetListId,
    this.dueDate,
  });
}

class ClientRequestApproveDialog extends StatefulWidget {
  final ClientRequestModel request;
  final ClientRequestStatus targetStatus;
  final List<BoardMemberModel> members;
  final List<BoardListModel> lists;

  const ClientRequestApproveDialog({
    super.key,
    required this.request,
    required this.targetStatus,
    required this.members,
    required this.lists,
  });

  static Future<ClientRequestDecisionResult?> show(
    BuildContext context, {
    required ClientRequestModel request,
    required ClientRequestStatus targetStatus,
    required List<BoardMemberModel> members,
    required List<BoardListModel> lists,
  }) {
    return showDialog<ClientRequestDecisionResult>(
      context: context,
      builder: (_) => ClientRequestApproveDialog(
        request: request,
        targetStatus: targetStatus,
        members: members,
        lists: lists,
      ),
    );
  }

  @override
  State<ClientRequestApproveDialog> createState() =>
      _ClientRequestApproveDialogState();
}

class _ClientRequestApproveDialogState
    extends State<ClientRequestApproveDialog> {
  final TextEditingController _noteController = TextEditingController();
  late bool _createTask;
  late String? _selectedListId;
  DateTime? _dueDate;
  final Set<String> _selectedHandlerIds = {};

  @override
  void initState() {
    super.initState();
    _createTask = widget.targetStatus == ClientRequestStatus.approved;
    final nonDone = widget.lists.where((l) => !l.isDoneStage).toList();
    _selectedListId = nonDone.isNotEmpty
        ? nonDone.first.id
        : (widget.lists.isNotEmpty ? widget.lists.first.id : null);
    _dueDate = DateTime.now().add(const Duration(days: 3));
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<BoardMemberModel> get _eligibleAssignees => widget.members
      .where(
        (m) =>
            m.role != BoardMemberRole.client &&
            m.role != BoardMemberRole.viewer,
      )
      .toList();

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 3)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(useMaterial3: true).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.electricTeal,
              onPrimary: AppColors.deepMidnight,
              surface: AppColors.darkTealSlate,
              onSurface: AppColors.offWhite,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isApprove = widget.targetStatus == ClientRequestStatus.approved;
    final assignees = _eligibleAssignees;

    return AlertDialog(
      backgroundColor: AppColors.darkTealSlate,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        isApprove ? 'Approve Client Request?' : 'Decline Client Request?',
        style: TextStyle(
          color: isApprove ? AppColors.electricTeal : AppColors.urgentRed,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.request.title,
                style: const TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                maxLines: 2,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 12.5),
                decoration: const InputDecoration(
                  labelText: 'Response Note to Client (Optional)',
                  hintText: 'Add milestone timeline or reason...',
                ),
              ),
              if (isApprove) ...[
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: _createTask,
                  onChanged: (v) => setState(() => _createTask = v ?? true),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.electricTeal,
                  checkColor: AppColors.deepMidnight,
                  title: const Text(
                    'Add as a flagged task on the board',
                    style: TextStyle(color: AppColors.offWhite, fontSize: 12.5),
                  ),
                ),
                if (_createTask) ...[
                  if (widget.lists.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedListId,
                      dropdownColor: AppColors.deepMidnight,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 12.5,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Target Stage',
                        isDense: true,
                      ),
                      items: widget.lists
                          .map(
                            (l) => DropdownMenuItem(
                              value: l.id,
                              child: Text(l.title),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _selectedListId = val),
                    ),
                  ],
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _pickDueDate,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepMidnight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: AppColors.softAqua,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _dueDate != null
                                ? 'Due: ${DateFormat('MMM d, yyyy').format(_dueDate!)}'
                                : 'Set due date',
                            style: const TextStyle(
                              color: AppColors.offWhite,
                              fontSize: 12.5,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: AppColors.mutedSilver,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Assign Handlers (Handled By)',
                    style: TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (assignees.isEmpty)
                    const Text(
                      'No eligible team members to assign yet.',
                      style: TextStyle(
                        color: AppColors.mutedSilver,
                        fontSize: 11.5,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: assignees.map((member) {
                        final selected =
                            _selectedHandlerIds.contains(member.userId);
                        return FilterChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: UserAvatar(
                            displayName: member.displayName,
                            avatarUrl: member.avatarUrl,
                            radius: 10,
                          ),
                          label: Text(
                            member.displayName,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.electricTeal
                                  : AppColors.offWhite,
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          backgroundColor: AppColors.deepMidnight,
                          selectedColor: AppColors.electricTeal.withAlpha(35),
                          side: BorderSide(
                            color: selected
                                ? AppColors.electricTeal
                                : AppColors.cardBorder,
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                _selectedHandlerIds.add(member.userId);
                              } else {
                                _selectedHandlerIds.remove(member.userId);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.mutedSilver),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final selectedMembers = assignees
                .where((m) => _selectedHandlerIds.contains(m.userId))
                .toList();
            Navigator.of(context).pop(
              ClientRequestDecisionResult(
                adminResponse: _noteController.text.trim(),
                createTask: _createTask,
                assignedHandlerIds:
                    selectedMembers.map((m) => m.userId).toList(),
                assignedHandlerNames:
                    selectedMembers.map((m) => m.displayName).toList(),
                targetListId: _selectedListId,
                dueDate: _dueDate,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isApprove ? AppColors.electricTeal : AppColors.urgentRed,
            foregroundColor:
                isApprove ? AppColors.deepMidnight : AppColors.offWhite,
          ),
          child: Text(
            isApprove ? 'Approve' : 'Decline',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
