import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/buttons/app_primary_button.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class EditTaskSheet extends StatefulWidget {
  final TaskCardModel task;

  const EditTaskSheet({
    super.key,
    required this.task,
  });

  static Future<void> show(BuildContext context, TaskCardModel task) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => EditTaskSheet(task: task),
    );
  }

  @override
  State<EditTaskSheet> createState() => _EditTaskSheetState();
}

class _EditTaskSheetState extends State<EditTaskSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _pointsController;
  late IssueType _selectedType;
  late TaskPriority _selectedPriority;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _pointsController = TextEditingController(
      text: widget.task.storyPoints?.toString() ?? '',
    );
    _selectedType = widget.task.issueType;
    _selectedPriority = widget.task.priority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      AppToast.warning(context, 'Task title cannot be empty.');
      return;
    }

    final ptsRaw = _pointsController.text.trim();
    final pts = ptsRaw.isEmpty ? null : int.tryParse(ptsRaw);

    setState(() => _isSaving = true);
    final err = await context.read<AppStateProvider>().updateTaskDetails(
          cardId: widget.task.id,
          title: title,
          description: _descController.text.trim(),
          issueType: _selectedType,
          priority: _selectedPriority,
          storyPoints: pts,
        );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err == null) {
      Navigator.of(context).pop();
    } else {
      AppToast.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                'Edit Issue / Task',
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
                decoration: const InputDecoration(labelText: 'Task Title'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                decoration: const InputDecoration(labelText: 'Description'),
              ),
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
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedType = v);
                      },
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
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedPriority = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pointsController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Story Points (Optional)',
                  hintText: 'e.g. 3',
                ),
              ),
              const SizedBox(height: 18),
              AppPrimaryButton(
                label: _isSaving ? 'Saving...' : 'Save Changes',
                icon: Icons.check_rounded,
                height: 44,
                onPressed: _isSaving ? () {} : _handleSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

