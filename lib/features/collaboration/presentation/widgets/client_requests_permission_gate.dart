import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientRequestsPermissionGate extends StatelessWidget {
  final BoardModel activeBoard;
  final List<BoardModel> adminBoards;
  final ValueChanged<BoardModel> onSwitchBoard;

  const ClientRequestsPermissionGate({
    super.key,
    required this.activeBoard,
    required this.adminBoards,
    required this.onSwitchBoard,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.darkTealSlate,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.urgentRed.withAlpha(110)),
          ),
          child: Column(
            children: [
              const Icon(Icons.lock_person_rounded, size: 40, color: AppColors.urgentRed),
              const SizedBox(height: 12),
              const Text(
                'Permission Restricted',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You don\'t have permission to view or approve Client Requests on "${activeBoard.name}". Only the Project Owner and Co-Admins can access this queue.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              if (adminBoards.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text(
                  'SWITCH TO A PROJECT YOU MANAGE:',
                  style: TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: adminBoards.map((board) {
                    return ActionChip(
                      backgroundColor: AppColors.deepMidnight,
                      side: const BorderSide(color: AppColors.electricTeal),
                      avatar: const Icon(
                        Icons.swap_horiz_rounded,
                        size: 15,
                        color: AppColors.electricTeal,
                      ),
                      label: Text(
                        '${board.key} • ${board.name}',
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => onSwitchBoard(board),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

