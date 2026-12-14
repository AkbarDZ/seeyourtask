import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/domain/models/incoming_invitation_model.dart';

class IncomingInvitationsBanner extends StatelessWidget {
  const IncomingInvitationsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final invites = state.incomingInvitations;

    if (invites.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.electricTeal.withAlpha(120), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.electricTeal.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_unread_rounded,
                  color: AppColors.electricTeal,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'INCOMING PROJECT INVITE (${invites.length})',
                style: const TextStyle(
                  color: AppColors.electricTeal,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...invites.map((invite) => _InviteItemTile(invite: invite)),
        ],
      ),
    );
  }
}

class _InviteItemTile extends StatelessWidget {
  final IncomingInvitationModel invite;

  const _InviteItemTile({required this.invite});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppStateProvider>();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepMidnight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  invite.boardKey,
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  invite.boardName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Invited by ${invite.inviterName} as ${invite.role.label}',
            style: const TextStyle(
              color: AppColors.mutedSilver,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => state.acceptIncomingInvite(invite),
                  icon: const Icon(Icons.check_rounded, size: 14),
                  label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricTeal,
                    foregroundColor: AppColors.deepMidnight,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => state.declineIncomingInvite(invite.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mutedSilver,
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Decline', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
