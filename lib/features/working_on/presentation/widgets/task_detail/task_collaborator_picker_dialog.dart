import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';

class TaskCollaboratorPickerDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? emptyMessage;
  final List<BoardMemberModel> members;
  final List<String> initialSelectedIds;
  final bool isSingleSelect;
  final bool allowClear;

  const TaskCollaboratorPickerDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.emptyMessage,
    required this.members,
    required this.initialSelectedIds,
    this.isSingleSelect = false,
    this.allowClear = false,
  });

  static Future<List<BoardMemberModel>?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? emptyMessage,
    required List<BoardMemberModel> members,
    required List<String> initialSelectedIds,
    bool isSingleSelect = false,
    bool allowClear = false,
  }) {
    return showDialog<List<BoardMemberModel>>(
      context: context,
      builder: (context) => TaskCollaboratorPickerDialog(
        title: title,
        subtitle: subtitle,
        emptyMessage: emptyMessage,
        members: members,
        initialSelectedIds: initialSelectedIds,
        isSingleSelect: isSingleSelect,
        allowClear: allowClear,
      ),
    );
  }

  @override
  State<TaskCollaboratorPickerDialog> createState() => _TaskCollaboratorPickerDialogState();
}

class _TaskCollaboratorPickerDialogState extends State<TaskCollaboratorPickerDialog> {
  late final Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set.from(widget.initialSelectedIds);
  }

  void _toggle(String userId) {
    setState(() {
      if (widget.isSingleSelect) {
        if (_selectedIds.contains(userId) && widget.allowClear) {
          _selectedIds.clear();
        } else {
          _selectedIds
            ..clear()
            ..add(userId);
        }
      } else {
        if (_selectedIds.contains(userId)) {
          _selectedIds.remove(userId);
        } else {
          _selectedIds.add(userId);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.darkTealSlate,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 11.5,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: widget.members.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  widget.emptyMessage ?? 'No eligible members found in this project.',
                  style: const TextStyle(
                    color: AppColors.mutedSilver,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: widget.members.length,
                itemBuilder: (context, index) {
                  final member = widget.members[index];
                  final isSelected = _selectedIds.contains(member.userId);

                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.deepMidnight,
                      child: Text(
                        member.displayName.isNotEmpty
                            ? member.displayName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.electricTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      member.displayName,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      member.role.label,
                      style: const TextStyle(
                        color: AppColors.mutedSilver,
                        fontSize: 11,
                      ),
                    ),
                    trailing: Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: isSelected ? AppColors.electricTeal : AppColors.cardBorder,
                      size: 20,
                    ),
                    onTap: () => _toggle(member.userId),
                  );
                },
              ),
      ),
      actions: [
        if (widget.allowClear && _selectedIds.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.of(context).pop(<BoardMemberModel>[]),
            child: const Text(
              'Clear / Unassign',
              style: TextStyle(color: AppColors.urgentRed, fontWeight: FontWeight.w600),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppColors.mutedSilver)),
        ),
        ElevatedButton(
          onPressed: () {
            final chosen =
                widget.members.where((m) => _selectedIds.contains(m.userId)).toList();
            Navigator.of(context).pop(chosen);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricTeal,
            foregroundColor: AppColors.deepMidnight,
          ),
          child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
