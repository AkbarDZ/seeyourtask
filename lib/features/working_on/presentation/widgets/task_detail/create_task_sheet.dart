import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_date_picker_util.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/buttons/app_primary_button.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'task_collaborator_picker_dialog.dart';

class CreateTaskSheet extends StatefulWidget {
  final List<BoardListModel> lists;
  final Function({
    required String title,
    required String description,
    required IssueType issueType,
    required TaskPriority priority,
    required String listId,
    int? storyPoints,
    DateTime? startDate,
    DateTime? dueDate,
    List<String>? handledBy,
    List<String>? handledByNames,
    String? spottedBy,
    String? spottedByName,
  }) onSubmit;

  const CreateTaskSheet({
    super.key,
    required this.lists,
    required this.onSubmit,
  });

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  IssueType _selectedType = IssueType.task;
  TaskPriority _selectedPriority = TaskPriority.medium;
  late String _selectedListId;
  DateTime _startDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));
  List<BoardMemberModel> _handledMembers = [];
  BoardMemberModel? _spottedMember;

  @override
  void initState() {
    super.initState();
    _selectedListId = widget.lists.isNotEmpty ? widget.lists.first.id : '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final picked = await AppDatePickerUtil.pickDateRange(
      context,
      initialRange: DateTimeRange(start: _startDate, end: _dueDate),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _dueDate = picked.end;
      });
    }
  }

  Future<void> _pickHandledBy() async {
    final state = context.read<AppStateProvider>();
    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Handled By (Assignees)',
      members: state.boardMembers,
      initialSelectedIds: _handledMembers.map((m) => m.userId).toList(),
      isSingleSelect: false,
    );
    if (chosen != null) {
      setState(() => _handledMembers = chosen);
    }
  }

  Future<void> _pickSpottedBy() async {
    final state = context.read<AppStateProvider>();
    final chosen = await TaskCollaboratorPickerDialog.show(
      context,
      title: 'Spotted By (Reporter - Optional)',
      subtitle: 'Leave unassigned if no reporter applies.',
      members: state.boardMembers,
      initialSelectedIds: _spottedMember != null ? [_spottedMember!.userId] : const [],
      isSingleSelect: true,
      allowClear: true,
    );
    if (chosen != null) {
      setState(() => _spottedMember = chosen.isEmpty ? null : chosen.first);
    }
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      AppToast.warning(context, 'Please enter a task title.');
      return;
    }

    final user = context.read<AppStateProvider>().user;
    final handledIds = _handledMembers.isNotEmpty
        ? _handledMembers.map((m) => m.userId).toList()
        : [user.id];
    final handledNames = _handledMembers.isNotEmpty
        ? _handledMembers.map((m) => m.displayName).toList()
        : [user.displayName];

    widget.onSubmit(
      title: title,
      description: _descController.text.trim(),
      issueType: _selectedType,
      priority: _selectedPriority,
      listId: _selectedListId,
      storyPoints: 3,
      startDate: _startDate,
      dueDate: _dueDate,
      handledBy: handledIds,
      handledByNames: handledNames,
      spottedBy: _spottedMember?.userId,
      spottedByName: _spottedMember?.displayName,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final isAdmin = state.canAssignTaskReporter;
    final days = _dueDate.difference(_startDate).inDays + 1;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.darkTealSlate,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create New Issue / Task',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _titleController,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'e.g. Implement Supabase Auth',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 2,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Acceptance criteria or details...',
                ),
              ),
              const SizedBox(height: 12),
              _PickerFieldTile(
                icon: Icons.calendar_month_rounded,
                iconColor: AppColors.electricTeal,
                label: 'Schedule (Start → Deadline)',
                value:
                    '${_startDate.day}/${_startDate.month} → ${_dueDate.day}/${_dueDate.month}/${_dueDate.year} ($days days)',
                trailingIcon: Icons.edit_calendar_rounded,
                onTap: _pickDates,
              ),
              const SizedBox(height: 10),
              _PickerFieldTile(
                icon: Icons.handyman_outlined,
                iconColor: AppColors.softAqua,
                label: 'Handled By (Assignees)',
                value: _handledMembers.isNotEmpty
                    ? _handledMembers.map((m) => m.displayName).join(', ')
                    : 'Assigned to you (tap to add teammates)',
                trailingIcon: Icons.person_add_alt_1_rounded,
                onTap: _pickHandledBy,
              ),
              if (isAdmin) ...[
                const SizedBox(height: 10),
                _PickerFieldTile(
                  icon: Icons.visibility_outlined,
                  iconColor: AppColors.softAqua,
                  label: 'Spotted By (Reporter - Optional)',
                  value: _spottedMember?.displayName ?? 'Unassigned (manual only)',
                  trailingIcon: Icons.edit_outlined,
                  onTap: _pickSpottedBy,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<IssueType>(
                      initialValue: _selectedType,
                      dropdownColor: AppColors.darkTealSlate,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: IssueType.values
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.label, style: const TextStyle(fontSize: 12)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      initialValue: _selectedPriority,
                      dropdownColor: AppColors.darkTealSlate,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: TaskPriority.values
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.label, style: const TextStyle(fontSize: 12)),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPriority = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedListId,
                dropdownColor: AppColors.darkTealSlate,
                decoration: const InputDecoration(labelText: 'Workflow Stage'),
                items: widget.lists
                    .map((l) => DropdownMenuItem(
                          value: l.id,
                          child: Text(l.title, style: const TextStyle(fontSize: 12)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedListId = v!),
              ),
              const SizedBox(height: 18),
              AppPrimaryButton(
                label: 'Create Task',
                icon: Icons.add,
                onPressed: _handleSave,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerFieldTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _PickerFieldTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.trailingIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.deepMidnight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(trailingIcon, size: 16, color: AppColors.softAqua),
          ],
        ),
      ),
    );
  }
}
