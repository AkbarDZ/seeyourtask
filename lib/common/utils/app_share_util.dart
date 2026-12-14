import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';

class AppShareUtil {
  const AppShareUtil._();

  static const _channel = MethodChannel('com.seeyourtask/share');

  /// Shares a project invite code or message using Android's native share sheet.
  /// Falls back smoothly to clipboard copy with user feedback.
  static Future<void> shareProjectInvite({
    required BuildContext context,
    required String projectName,
    required String inviteCode,
  }) async {
    final message = '🚀 Join my project "$projectName" on SeeYourTask!\n'
        'Direct Invite Code: $inviteCode\n'
        'Open SeeYourTask and enter this code in Collab → Join Code to collaborate.';

    // Always copy to clipboard for convenience
    await Clipboard.setData(ClipboardData(text: message));

    try {
      final success = await _channel.invokeMethod<bool>('shareText', {
        'text': message,
        'title': 'Share Project Invitation',
      });

      if (success != true && context.mounted) {
        _showCopiedSnackbar(context, inviteCode);
      }
    } catch (_) {
      if (context.mounted) {
        _showCopiedSnackbar(context, inviteCode);
      }
    }
  }

  static void _showCopiedSnackbar(BuildContext context, String code) {
    AppToast.success(context, 'Project Code "$code" copied! Share it on WhatsApp, Telegram, or Discord.');
  }
}
