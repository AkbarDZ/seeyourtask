import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientRequestSubmitSheet extends StatefulWidget {
  const ClientRequestSubmitSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ClientRequestSubmitSheet(),
    );
  }

  @override
  State<ClientRequestSubmitSheet> createState() => _ClientRequestSubmitSheetState();
}

class _ClientRequestSubmitSheetState extends State<ClientRequestSubmitSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  ClientRequestType _type = ClientRequestType.featureRequest;
  TaskPriority _priority = TaskPriority.medium;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      AppToast.warning(context, 'Please enter a request title.');
      return;
    }

    setState(() => _isSubmitting = true);
    final err = await context.read<AppStateProvider>().submitClientRequest(
          type: _type,
          priority: _priority,
          title: title,
          description: _descController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (err == null) {
      Navigator.of(context).pop();
      AppToast.success(context, 'Request sent to Project Owner & Co-Admins!');
    } else {
      AppToast.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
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
            const Text(
              'Submit Client Request',
              style: TextStyle(
                color: AppColors.offWhite,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Requests go directly to Project Owners and Co-Admins for approval.',
              style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<ClientRequestType>(
                    initialValue: _type,
                    dropdownColor: AppColors.darkTealSlate,
                    decoration: const InputDecoration(labelText: 'Request Category'),
                    items: ClientRequestType.values
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label, style: const TextStyle(fontSize: 12)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _type = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<TaskPriority>(
                    initialValue: _priority,
                    dropdownColor: AppColors.darkTealSlate,
                    decoration: const InputDecoration(labelText: 'Urgency'),
                    items: TaskPriority.values
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label, style: const TextStyle(fontSize: 12)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _priority = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Summary Title',
                hintText: 'e.g. Export weekly milestone summary',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 3,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Details / Business Context',
                hintText: 'Describe the change, issue, or question...',
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.deepMidnight,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 17),
              label: const Text(
                'Send to Project Admins',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricTeal,
                foregroundColor: AppColors.deepMidnight,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

