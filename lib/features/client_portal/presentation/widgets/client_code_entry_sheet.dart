import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_join_sheet.dart';

class ClientCodeEntrySheet extends StatefulWidget {
  const ClientCodeEntrySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ClientCodeEntrySheet(),
    );
  }

  @override
  State<ClientCodeEntrySheet> createState() => _ClientCodeEntrySheetState();
}

class _ClientCodeEntrySheetState extends State<ClientCodeEntrySheet> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submitCode() async {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();
    if (code.isEmpty) {
      AppToast.warning(context, 'Please enter a project invite code.');
      return;
    }

    setState(() => _isLoading = true);
    final err = await context.read<AppStateProvider>().enterClientPortalWithCode(
          code: code,
          clientName: name.isEmpty ? 'Client Watcher' : name,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (err == null) {
      Navigator.of(context).pop();
    } else {
      AppToast.error(context, err);
    }
  }

  Future<void> _resumeSession(String token) async {
    setState(() => _isLoading = true);
    final err = await context.read<AppStateProvider>().resumeClientSession(token);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (err == null) {
      Navigator.of(context).pop();
    } else {
      AppToast.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedSessions = context.watch<AppStateProvider>().savedClientSessions;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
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
            const Row(
              children: [
                Icon(Icons.visibility_rounded, color: AppColors.electricTeal, size: 22),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Client / Watcher Portal',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter a project code once to monitor progress, team impact, and submit requests — no account needed. Your access pass is saved automatically.',
              style: TextStyle(color: AppColors.mutedSilver, fontSize: 12.5, height: 1.35),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Your Name / Organization',
                hintText: 'e.g. Acme Client',
                prefixIcon: Icon(Icons.badge_outlined, color: AppColors.softAqua, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              inputFormatters: [ProjectCodeInputFormatter()],
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(
                color: AppColors.offWhite,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.4,
              ),
              decoration: const InputDecoration(
                labelText: 'Project Code',
                hintText: 'e.g. SYT-8X9P2A',
                prefixIcon: Icon(Icons.vpn_key_rounded, color: AppColors.electricTeal, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _submitCode,
              icon: _isLoading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.deepMidnight,
                      ),
                    )
                  : const Icon(Icons.login_rounded, size: 18),
              label: const Text(
                'Enter Client Monitoring Portal',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricTeal,
                foregroundColor: AppColors.deepMidnight,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            if (savedSessions.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'SAVED CLIENT WORKSPACES (NO CODE NEEDED)',
                style: TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              ...savedSessions.map(
                (s) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.deepMidnight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: ListTile(
                    dense: true,
                    onTap: _isLoading ? null : () => _resumeSession(s.sessionToken),
                    leading: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.electricTeal.withAlpha(28),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s.boardKey,
                        style: const TextStyle(
                          color: AppColors.electricTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      s.boardName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Watching as ${s.clientName}',
                      style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          size: 18, color: AppColors.mutedSilver),
                      onPressed: () => context
                          .read<AppStateProvider>()
                          .removeSavedClientSession(s.sessionToken),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

