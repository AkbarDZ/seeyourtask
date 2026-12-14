import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/common/widgets/buttons/app_primary_button.dart';

class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key});

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _nameController = TextEditingController();
  final _keyController = TextEditingController();
  final _descController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _keyController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final key = _keyController.text.trim();
    if (name.isEmpty || key.isEmpty) return;

    context.read<AppStateProvider>().createNewBoard(
          name: name,
          key: key,
          description: _descController.text.trim(),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.darkTealSlate,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create New Project',
              style: TextStyle(
                color: AppColors.offWhite,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Project Name',
                hintText: 'e.g. Mobile Final Project',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyController,
              maxLength: 5,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Key Prefix',
                hintText: 'e.g. SYT',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 2,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Short workspace summary',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.mutedSilver),
                  ),
                ),
                const SizedBox(width: 8),
                AppPrimaryButton(
                  label: 'Create',
                  height: 38,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
