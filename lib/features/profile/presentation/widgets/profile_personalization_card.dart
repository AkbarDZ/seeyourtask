import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ProfilePersonalizationCard extends StatefulWidget {
  final UserProfile user;

  const ProfilePersonalizationCard({
    super.key,
    required this.user,
  });

  @override
  State<ProfilePersonalizationCard> createState() =>
      _ProfilePersonalizationCardState();
}

class _ProfilePersonalizationCardState
    extends State<ProfilePersonalizationCard> {
  static const List<String> _rolePresets = [
    'Software Engineer',
    'Fullstack Lead',
    'Mobile Developer',
    'UI/UX Designer',
    'QA Engineer',
    'Project Manager',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _bioController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.displayName);
    _roleController = TextEditingController(text: widget.user.roleTitle);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void didUpdateWidget(covariant ProfilePersonalizationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id) {
      _nameController.text = widget.user.displayName;
      _roleController.text = widget.user.roleTitle;
      _bioController.text = widget.user.bio;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final err = await context.read<AppStateProvider>().updateUserProfile(
          displayName: _nameController.text,
          roleTitle: _roleController.text,
          bio: _bioController.text,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.success(context, 'Profile preferences saved!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 17, color: AppColors.softAqua),
              SizedBox(width: 8),
              Text(
                'Personalize Profile',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13.5),
            decoration: const InputDecoration(
              labelText: 'Display Name',
              prefixIcon: Icon(Icons.badge_outlined, size: 18, color: AppColors.softAqua),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _roleController,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13.5),
            decoration: const InputDecoration(
              labelText: 'Specialty / Role Title',
              prefixIcon: Icon(Icons.work_outline_rounded, size: 18, color: AppColors.softAqua),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _rolePresets.map((preset) {
              return ActionChip(
                label: Text(
                  preset,
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                ),
                backgroundColor: AppColors.deepMidnight,
                side: const BorderSide(color: AppColors.cardBorder),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _roleController.text = preset),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bioController,
            maxLines: 3,
            maxLength: 160,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Short Bio / Status (Optional)',
              hintText: 'What are you focusing on this sprint?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveProfile,
            icon: _isSaving
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepMidnight,
                    ),
                  )
                : const Icon(Icons.save_rounded, size: 17),
            label: Text(
              _isSaving ? 'Saving...' : 'Save Changes',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricTeal,
              foregroundColor: AppColors.deepMidnight,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
