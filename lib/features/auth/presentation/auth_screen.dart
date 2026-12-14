import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/common/widgets/buttons/app_primary_button.dart';
import 'package:seeyourtask/features/client_portal/presentation/widgets/client_code_entry_sheet.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (_isSignUp && name.isEmpty)) {
      setState(() => _errorMessage = 'Please complete all required fields.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final provider = context.read<AppStateProvider>();
    String? err;
    if (_isSignUp) {
      err = await provider.signUpWithSupabase(
        email: email,
        password: password,
        displayName: name,
      );
    } else {
      err = await provider.signInWithSupabase(
        email: email,
        password: password,
      );
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final savedSessions = context.watch<AppStateProvider>().savedClientSessions;

    return Scaffold(
      backgroundColor: AppColors.deepMidnight,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    AppAssets.logoTransparent,
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isSignUp ? 'Create your developer account' : 'Sign in to access your workspaces',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                ),
                const SizedBox(height: 28),
                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.urgentRed.withAlpha(35),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.urgentRed.withAlpha(90)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppColors.offWhite, fontSize: 12),
                    ),
                  ),
                if (_isSignUp) ...[
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                    decoration: const InputDecoration(labelText: 'Display Name', hintText: 'Alex Dev'),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                  decoration: const InputDecoration(labelText: 'Email Address', hintText: 'you@team.io'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                  decoration: const InputDecoration(labelText: 'Password', hintText: '••••••••'),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: _isLoading ? 'Connecting...' : (_isSignUp ? 'Create Account' : 'Sign In'),
                  onPressed: _isLoading ? null : _submit,
                  isFullWidth: true,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() {
                    _isSignUp = !_isSignUp;
                    _errorMessage = null;
                  }),
                  child: Text(
                    _isSignUp ? 'Already have an account? Sign In' : 'Need an account? Sign Up',
                    style: const TextStyle(color: AppColors.softAqua, fontSize: 13),
                  ),
                ),
                const Divider(color: AppColors.cardBorder, height: 32),
                OutlinedButton.icon(
                  onPressed: () => ClientCodeEntrySheet.show(context),
                  icon: const Icon(Icons.visibility_rounded, size: 18, color: AppColors.electricTeal),
                  label: const Text(
                    'Monitor Project as Client / Watcher',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.electricTeal,
                    side: const BorderSide(color: AppColors.electricTeal),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                if (savedSessions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: savedSessions.take(3).map((session) {
                      return ActionChip(
                        backgroundColor: AppColors.darkTealSlate,
                        side: const BorderSide(color: AppColors.softAqua, width: 0.8),
                        avatar: const Icon(Icons.history_rounded,
                            size: 14, color: AppColors.softAqua),
                        label: Text(
                          'Resume ${session.boardKey}',
                          style: const TextStyle(
                            color: AppColors.offWhite,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () async {
                          final err = await context
                              .read<AppStateProvider>()
                              .resumeClientSession(session.sessionToken);
                          if (err != null && context.mounted) {
                            AppToast.error(context, err);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => context.read<AppStateProvider>().continueInDemoMode(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mutedSilver,
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Continue in Demo Mode (Offline)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
