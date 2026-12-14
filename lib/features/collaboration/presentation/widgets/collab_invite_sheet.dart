import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_share_util.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class CollabInviteSheet extends StatefulWidget {
  final BoardModel board;

  const CollabInviteSheet({
    super.key,
    required this.board,
  });

  static Future<void> show(BuildContext context, BoardModel board) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CollabInviteSheet(board: board),
    );
  }

  @override
  State<CollabInviteSheet> createState() => _CollabInviteSheetState();
}

class _CollabInviteSheetState extends State<CollabInviteSheet> {
  bool _isRegenerating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppStateProvider>().refreshBoardById(widget.board.id);
      }
    });
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    AppToast.success(context, 'Invite code "$code" copied to clipboard!');
  }

  Future<void> _regenerateCode(AppStateProvider state, String boardId) async {
    setState(() => _isRegenerating = true);
    final newCode = await state.regenerateBoardInviteCode(boardId);
    setState(() => _isRegenerating = false);

    if (!mounted) return;
    if (newCode != null) {
      AppToast.success(context, 'Fresh one-time code "$newCode" generated!');
    } else {
      AppToast.error(context, 'Failed to regenerate invite code.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final activeBoard = state.getBoardById(widget.board.id) ?? widget.board;
    final currentCode = activeBoard.inviteCode;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  activeBoard.key,
                  style: const TextStyle(
                    color: AppColors.deepMidnight,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Invite to ${activeBoard.name}',
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Share this single-use code with your collaborator. It grants instant join access pending your approval.',
            style: TextStyle(
              color: AppColors.mutedSilver,
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.electricTeal.withAlpha(90)),
            ),
            child: Row(
              children: [
                const Icon(Icons.vpn_key_rounded, color: AppColors.softAqua, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DIRECT JOIN CODE (SINGLE-USE)',
                        style: TextStyle(
                          color: AppColors.mutedSilver,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        currentCode,
                        style: const TextStyle(
                          color: AppColors.electricTeal,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded, color: AppColors.softAqua, size: 20),
                  tooltip: 'Copy Code',
                  onPressed: () => _copyCode(currentCode),
                ),
                IconButton(
                  icon: const Icon(Icons.share_rounded, color: AppColors.electricTeal, size: 20),
                  tooltip: 'Share Code',
                  onPressed: () => AppShareUtil.shareProjectInvite(
                    context: context,
                    projectName: activeBoard.name,
                    inviteCode: currentCode,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _copyCode(currentCode),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy Code'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricTeal,
                    foregroundColor: AppColors.deepMidnight,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => AppShareUtil.shareProjectInvite(
                    context: context,
                    projectName: activeBoard.name,
                    inviteCode: currentCode,
                  ),
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Share Code'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.softAqua,
                    side: const BorderSide(color: AppColors.softAqua),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
          if (state.isBoardAdmin(activeBoard)) ...[
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: _isRegenerating ? null : () => _regenerateCode(state, activeBoard.id),
                icon: _isRegenerating
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.softAqua),
                      )
                    : const Icon(Icons.refresh_rounded, size: 16, color: AppColors.softAqua),
                label: const Text(
                  'Generate Fresh Code Now',
                  style: TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight.withAlpha(120),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.cardBorder.withAlpha(60)),
            ),
            child: const Row(
              children: [
                Icon(Icons.security_rounded, size: 14, color: AppColors.mutedSilver),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Security note: This code automatically invalidates and regenerates once submitted by a joining collaborator.',
                    style: TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
