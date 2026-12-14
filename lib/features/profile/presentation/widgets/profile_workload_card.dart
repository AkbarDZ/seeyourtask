import 'package:flutter/material.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';

class ProfileWorkloadCard extends StatelessWidget {
  final AppStateProvider state;

  const ProfileWorkloadCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics_outlined, size: 17, color: AppColors.softAqua),
              SizedBox(width: 8),
              Text(
                'Developer Workload',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatRow(label: 'Active Assigned Tasks', value: '${state.myAssignedTasks.length}'),
          const SizedBox(height: 8),
          _StatRow(
            label: 'Past Due Assigned',
            value: '${state.myOverdueTasks.length}',
            valueColor: state.myOverdueTasks.isNotEmpty
                ? AppColors.urgentRed
                : AppColors.featureColor,
          ),
          const SizedBox(height: 8),
          _StatRow(label: 'Completed Tasks', value: '${state.myCompletedTasks.length}'),
          const SizedBox(height: 8),
          _StatRow(
            label: 'Active Workspace',
            value: state.activeBoard?.name ?? 'None',
          ),
          const SizedBox(height: 8),
          _StatRow(
            label: 'Accessible Projects',
            value: '${state.boards.length}',
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
        ),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: valueColor ?? AppColors.offWhite,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
