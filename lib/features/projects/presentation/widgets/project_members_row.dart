import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

class ProjectMembersRow extends StatelessWidget {
  final List<String> members;

  const ProjectMembersRow({
    super.key,
    required this.members,
  });

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) return const SizedBox.shrink();

    final visibleCount = members.take(3).length;
    final stackWidth = visibleCount > 0 ? ((visibleCount - 1) * 16.0) + 24.0 : 0.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: stackWidth,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: List.generate(
              visibleCount,
              (index) {
                final member = members[index];
                return Positioned(
                  left: index * 16.0,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.darkTealSlate,
                        width: 1.5,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: AppColors.deepMidnight,
                      child: Text(
                        member.isNotEmpty ? member[0] : '?',
                        style: const TextStyle(
                          color: AppColors.softAqua,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (members.length > 3) ...[
          const SizedBox(width: 8),
          Text(
            '+${members.length - 3} more',
            style: const TextStyle(
              color: AppColors.mutedSilver,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}
