import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/avatars/user_avatar.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'avatar_crop_dialog.dart';

class ProfileAvatarHeader extends StatefulWidget {
  final UserProfile user;

  const ProfileAvatarHeader({
    super.key,
    required this.user,
  });

  @override
  State<ProfileAvatarHeader> createState() => _ProfileAvatarHeaderState();
}

class _ProfileAvatarHeaderState extends State<ProfileAvatarHeader> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickAndCrop(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;

      final rawBytes = await picked.readAsBytes();
      if (!mounted) return;

      final cropped = await AvatarCropDialog.show(context, imageBytes: rawBytes);
      if (cropped == null || !mounted) return;

      setState(() => _isUploading = true);
      final err = await context.read<AppStateProvider>().uploadUserAvatar(cropped);
      if (!mounted) return;
      setState(() => _isUploading = false);

      if (err != null) {
        AppToast.error(context, err);
      } else {
        AppToast.success(context, 'Profile picture updated!');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      AppToast.error(context, 'Unable to read the selected image.');
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _isUploading = true);
    final err = await context.read<AppStateProvider>().removeUserAvatar();
    if (!mounted) return;
    setState(() => _isUploading = false);

    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.info(context, 'Profile picture removed.');
    }
  }

  void _showPhotoOptions() {
    final hasPhoto =
        widget.user.avatarUrl != null && widget.user.avatarUrl!.trim().isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkTealSlate,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Update Profile Photo',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'You can crop your photo into a circle (max 1 MB).',
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.softAqua),
                title: const Text('Choose from Gallery',
                    style: TextStyle(color: AppColors.offWhite, fontSize: 14)),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickAndCrop(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined, color: AppColors.electricTeal),
                title: const Text('Take a Photo',
                    style: TextStyle(color: AppColors.offWhite, fontSize: 14)),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _pickAndCrop(ImageSource.camera);
                },
              ),
              if (hasPhoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, color: AppColors.urgentRed),
                  title: const Text('Remove Current Photo',
                      style: TextStyle(color: AppColors.urgentRed, fontSize: 14)),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _removePhoto();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _isUploading ? null : _showPhotoOptions,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                UserAvatar(
                  displayName: user.displayName,
                  avatarUrl: user.avatarUrl,
                  radius: 44,
                  backgroundColor: AppColors.darkTealSlate,
                  borderColor: AppColors.electricTeal,
                  borderWidth: 2,
                ),
                if (_isUploading)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.deepMidnight.withAlpha(180),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.electricTeal,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.electricTeal,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.deepMidnight, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 15,
                      color: AppColors.deepMidnight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.displayName,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
            decoration: BoxDecoration(
              color: AppColors.darkTealSlate,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.electricTeal.withAlpha(110)),
            ),
            child: Text(
              user.roleTitle,
              style: const TextStyle(
                color: AppColors.softAqua,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (user.bio.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                user.bio,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
