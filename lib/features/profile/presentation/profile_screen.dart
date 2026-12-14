import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'widgets/profile_avatar_header.dart';
import 'widgets/profile_personalization_card.dart';
import 'widgets/profile_security_card.dart';
import 'widgets/profile_workload_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final user = state.user;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        ProfileAvatarHeader(user: user),
        const SizedBox(height: 18),
        ProfilePersonalizationCard(user: user),
        const SizedBox(height: 14),
        ProfileWorkloadCard(state: state),
        const SizedBox(height: 14),
        ProfileSecurityCard(
          email: user.email,
          isDemoMode: state.isDemoMode,
        ),
        const SizedBox(height: 28),
        Center(
          child: Image.asset(
            AppAssets.logoTransparent,
            height: 32,
            fit: BoxFit.contain,
            opacity: const AlwaysStoppedAnimation(0.35),
          ),
        ),
      ],
    );
  }
}
