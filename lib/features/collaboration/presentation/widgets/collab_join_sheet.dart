import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';

class ProjectCodeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.toUpperCase();

    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Allow deleting past SYT- prefix cleanly
    if (oldValue.text == 'SYT-' && newValue.text.length < oldValue.text.length) {
      return const TextEditingValue(text: '');
    }

    // Keep only alphanumeric and hyphens
    text = text.replaceAll(RegExp(r'[^A-Z0-9-]'), '');

    if (!text.startsWith('SYT') && !text.startsWith('INV')) {
      if (!'SYT'.startsWith(text)) {
        text = 'SYT-$text';
      }
    } else if (text.startsWith('SYT') && !text.startsWith('SYT-')) {
      if (text.length >= 3) {
        text = 'SYT-${text.substring(3)}';
      }
    } else if (text.startsWith('INV') && !text.startsWith('INV-')) {
      if (text.length >= 3) {
        text = 'INV-${text.substring(3)}';
      }
    }

    if (text.length > 14) {
      text = text.substring(0, 14);
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class CollabJoinSheet extends StatefulWidget {
  const CollabJoinSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CollabJoinSheet(),
    );
  }

  @override
  State<CollabJoinSheet> createState() => _CollabJoinSheetState();
}

class _CollabJoinSheetState extends State<CollabJoinSheet> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitJoin() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() => _isLoading = true);
    final error = await context.read<AppStateProvider>().joinBoardWithCode(code);
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop();
      AppToast.success(context, 'Joined workspace successfully!');
    } else if (error.startsWith('PENDING_APPROVAL:')) {
      Navigator.of(context).pop();
      final msg = error.substring('PENDING_APPROVAL:'.length).trim();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.darkTealSlate,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.hourglass_top_rounded, color: AppColors.softAqua, size: 22),
              SizedBox(width: 8),
              Text('Approval Requested', style: TextStyle(color: AppColors.offWhite, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            msg,
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricTeal,
                foregroundColor: AppColors.deepMidnight,
              ),
              child: const Text('Understood', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      AppToast.error(context, error);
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
            'Join Project with Code',
            style: TextStyle(
              color: AppColors.offWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter the project invite code shared with you (e.g. SYT-8X9P2A).',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            inputFormatters: [ProjectCodeInputFormatter()],
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(
              color: AppColors.offWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
            decoration: InputDecoration(
              labelText: 'Project Invite Code',
              hintText: 'e.g. SYT-8X9P2A',
              labelStyle: const TextStyle(color: AppColors.mutedSilver),
              hintStyle: TextStyle(color: AppColors.mutedSilver.withAlpha(100)),
              filled: true,
              fillColor: AppColors.deepMidnight,
              prefixIcon: const Icon(Icons.vpn_key_rounded, color: AppColors.softAqua, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.electricTeal),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitJoin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricTeal,
              foregroundColor: AppColors.deepMidnight,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.deepMidnight),
                  )
                : const Text(
                    'Join Workspace',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
          ),
        ],
      ),
    );
  }
}
