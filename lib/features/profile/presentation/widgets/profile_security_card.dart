import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';

class ProfileSecurityCard extends StatelessWidget {
  final String email;
  final bool isDemoMode;

  const ProfileSecurityCard({
    super.key,
    required this.email,
    required this.isDemoMode,
  });

  Future<void> _openPasswordDialog(BuildContext context) async {
    final newPassword = await showDialog<String>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (newPassword == null || !context.mounted) return;
    final err = await context.read<AppStateProvider>().updateUserPassword(newPassword);
    if (!context.mounted) return;
    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.success(context, 'Password updated successfully.');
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
              Icon(Icons.security_rounded, size: 17, color: AppColors.softAqua),
              SizedBox(width: 8),
              Text(
                'Account & Security',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.email_outlined, size: 16, color: AppColors.mutedSilver),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.offWhite, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isDemoMode ? null : () => _openPasswordDialog(context),
                  icon: const Icon(Icons.lock_reset_rounded, size: 16),
                  label: const Text('Password', style: TextStyle(fontSize: 12.5)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.softAqua,
                    side: BorderSide(color: AppColors.softAqua.withAlpha(140)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.read<AppStateProvider>().signOut(),
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: const Text('Sign Out', style: TextStyle(fontSize: 12.5)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.urgentRed,
                    side: BorderSide(color: AppColors.urgentRed.withAlpha(150)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final p1 = _passCtrl.text;
    final p2 = _confirmCtrl.text;
    if (p1.length < 6) {
      AppToast.error(context, 'Password must be at least 6 characters.');
      return;
    }
    if (p1 != p2) {
      AppToast.error(context, 'Passwords do not match.');
      return;
    }
    Navigator.of(context).pop(p1);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.darkTealSlate,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Change Account Password',
        style: TextStyle(
          color: AppColors.offWhite,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _passCtrl,
            obscureText: true,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'New Password (min 6 chars)',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _confirmCtrl,
            obscureText: true,
            style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Confirm New Password',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppColors.mutedSilver)),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricTeal,
            foregroundColor: AppColors.deepMidnight,
          ),
          child: const Text('Update', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
