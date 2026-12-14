import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_join_sheet.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/incoming_invitations_banner.dart';
import 'widgets/project_card_item.dart';
import 'widgets/create_project_dialog.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final filteredBoards = state.boards.where((b) {
      if (_query.isEmpty) return true;
      return b.name.toLowerCase().contains(_query.toLowerCase()) ||
          b.key.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: () => state.refreshData(),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          const IncomingInvitationsBanner(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Projects Directory',
                    style: TextStyle(
                      color: AppColors.offWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Select a workspace or join an existing board',
                    style: TextStyle(
                      color: AppColors.mutedSilver,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => CollabJoinSheet.show(context),
                  tooltip: 'Join with Code',
                  icon: const Icon(
                    Icons.vpn_key_rounded,
                    color: AppColors.softAqua,
                    size: 22,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const CreateProjectDialog(),
                    );
                  },
                  tooltip: 'Create Project',
                  icon: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.electricTeal,
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _query = val.trim()),
          style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search projects by name or key...',
            hintStyle: const TextStyle(color: AppColors.mutedSilver),
            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.mutedSilver),
            filled: true,
            fillColor: AppColors.darkTealSlate,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.electricTeal),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
        const SizedBox(height: 16),
        if (filteredBoards.isEmpty) ...[
          if (_query.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.darkTealSlate,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Center(
                child: Text(
                  'No projects found matching "$_query"',
                  style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                ),
              ),
            )
          else
            _NoProjectsEmptyCard(
              onCreateTap: () {
                showDialog(
                  context: context,
                  builder: (context) => const CreateProjectDialog(),
                );
              },
              onJoinTap: () => CollabJoinSheet.show(context),
            ),
        ] else
          ...filteredBoards.map(
            (board) => ProjectCardItem(
              key: ValueKey(board.id),
              board: board,
              isActive: state.activeBoard?.id == board.id,
              onWorkOnThis: () {
                state.setActiveBoard(board);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoProjectsEmptyCard extends StatelessWidget {
  final VoidCallback onCreateTap;
  final VoidCallback onJoinTap;

  const _NoProjectsEmptyCard({
    required this.onCreateTap,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.darkTealSlate,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.deepMidnight,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.electricTeal.withAlpha(80)),
            ),
            child: const Icon(
              Icons.rocket_launch_rounded,
              color: AppColors.softAqua,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ready to collaborate?',
            style: TextStyle(
              color: AppColors.offWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'You have not joined or created any projects yet. Create a new board or enter an invite code to join your team.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onJoinTap,
                  icon: const Icon(Icons.vpn_key_rounded, size: 16),
                  label: const Text('Join Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepMidnight,
                    foregroundColor: AppColors.softAqua,
                    side: const BorderSide(color: AppColors.softAqua),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCreateTap,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Board', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricTeal,
                    foregroundColor: AppColors.deepMidnight,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
