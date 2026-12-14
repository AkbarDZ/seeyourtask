import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';

class ClientOverviewHeaderCard extends StatelessWidget {
  final ClientPortalSnapshot snapshot;
  final int overdueCount;
  final int finishedLateCount;

  const ClientOverviewHeaderCard({
    super.key,
    required this.snapshot,
    required this.overdueCount,
    required this.finishedLateCount,
  });

  @override
  Widget build(BuildContext context) {
    final board = snapshot.board;
    final total = snapshot.cards.length;
    final completed = snapshot.cards.where((c) => snapshot.isDoneList(c.listId)).length;
    final progress = total > 0 ? (completed / total) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: overdueCount > 0
              ? AppColors.urgentRed.withAlpha(110)
              : AppColors.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.electricTeal.withAlpha(28),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  board.key,
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  board.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Lead: ${board.ownerName} • Read-Only Client View',
            style: const TextStyle(color: AppColors.mutedSilver, fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 58,
                height: 58,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.deepMidnight,
                      valueColor: const AlwaysStoppedAnimation(AppColors.electricTeal),
                      strokeWidth: 6,
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(
                          color: AppColors.offWhite,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$completed of $total Deliverables Done',
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (overdueCount == 0 && finishedLateCount == 0)
                          const _SlaBadge(
                            label: 'All On Track',
                            color: AppColors.featureColor,
                          ),
                        if (overdueCount > 0)
                          _SlaBadge(
                            label: '$overdueCount Past Due',
                            color: AppColors.urgentRed,
                          ),
                        if (finishedLateCount > 0)
                          _SlaBadge(
                            label: '$finishedLateCount Finished Late',
                            color: AppColors.highOrange,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (snapshot.lists.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: snapshot.lists.map((stage) {
                  final count = snapshot.cards.where((c) => c.listId == stage.id).length;
                  final isDone = snapshot.isDoneList(stage.id);
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.deepMidnight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDone
                            ? AppColors.featureColor.withAlpha(110)
                            : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      '${stage.title}: $count',
                      style: TextStyle(
                        color: isDone ? AppColors.featureColor : AppColors.softAqua,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SlaBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _SlaBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(140)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

