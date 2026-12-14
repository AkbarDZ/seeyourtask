import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'project_settings_members_tab.dart';
import 'project_settings_rules_tab.dart';
import 'project_settings_info_tab.dart';

class ProjectSettingsSheet extends StatefulWidget {
  final BoardModel board;

  const ProjectSettingsSheet({
    super.key,
    required this.board,
  });

  static Future<void> show(BuildContext context, BoardModel board) async {
    final state = context.read<AppStateProvider>();
    if (!state.isBoardOwner(board)) {
      AppToast.error(context, 'Only the Project Owner can access project settings.');
      return;
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectSettingsSheet(board: board),
    );
  }

  @override
  State<ProjectSettingsSheet> createState() => _ProjectSettingsSheetState();
}

class _ProjectSettingsSheetState extends State<ProjectSettingsSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppStateProvider>();
      state.loadBoardMembersFor(widget.board.id);
      state.refreshBoardById(widget.board.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final liveBoard = state.getBoardById(widget.board.id) ?? widget.board;
    final screenHeight = MediaQuery.of(context).size.height;

    return DefaultTabController(
      length: 3,
      child: Container(
        height: screenHeight * 0.85,
        decoration: const BoxDecoration(
          color: AppColors.darkTealSlate,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.electricTeal,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      liveBoard.key,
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
                      '${liveBoard.name} Settings',
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.mutedSilver),
                  ),
                ],
              ),
            ),
            const TabBar(
              indicatorColor: AppColors.electricTeal,
              indicatorWeight: 3,
              labelColor: AppColors.electricTeal,
              unselectedLabelColor: AppColors.mutedSilver,
              labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              tabs: [
                Tab(
                  icon: Icon(Icons.people_outline_rounded, size: 18),
                  text: 'Roles & Team',
                ),
                Tab(
                  icon: Icon(Icons.gavel_rounded, size: 18),
                  text: 'Rules',
                ),
                Tab(
                  icon: Icon(Icons.info_outline_rounded, size: 18),
                  text: 'Info & Code',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ProjectSettingsMembersTab(board: liveBoard),
                  ProjectSettingsRulesTab(board: liveBoard),
                  ProjectSettingsInfoTab(board: liveBoard),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
