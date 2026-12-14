import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'sidebar_profile_header.dart';
import 'active_project_indicator.dart';
import 'sidebar_nav_tile.dart';

class AppSidebarDrawer extends StatelessWidget {
  const AppSidebarDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();

    return Drawer(
      backgroundColor: AppColors.deepMidnight,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SidebarProfileHeader(user: state.user),
            const SizedBox(height: 8),
            ActiveProjectIndicator(
              activeBoard: state.activeBoard,
              onTap: () {
                state.setNavigationTab(AppNavigationTab.workingOn);
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: AppColors.mutedSilver.withAlpha(150),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            SidebarNavTile(
              icon: Icons.dashboard_outlined,
              title: 'Home',
              isSelected: state.currentTab == AppNavigationTab.home,
              onTap: () {
                state.setNavigationTab(AppNavigationTab.home);
                Navigator.of(context).pop();
              },
            ),
            SidebarNavTile(
              icon: Icons.folder_copy_outlined,
              title: 'Projects',
              isSelected: state.currentTab == AppNavigationTab.projects,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.darkTealSlate,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  '${state.boards.length}',
                  style: const TextStyle(
                    color: AppColors.softAqua,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              onTap: () {
                state.setNavigationTab(AppNavigationTab.projects);
                Navigator.of(context).pop();
              },
            ),
            SidebarNavTile(
              icon: Icons.bolt_rounded,
              title: 'Working On',
              isSelected: state.currentTab == AppNavigationTab.workingOn,
              onTap: () {
                state.setNavigationTab(AppNavigationTab.workingOn);
                Navigator.of(context).pop();
              },
            ),
            SidebarNavTile(
              icon: Icons.people_alt_outlined,
              title: 'Collab',
              isSelected: state.currentTab == AppNavigationTab.collab,
              trailing: state.pendingJoinRequests.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.highOrange.withAlpha(40),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.highOrange),
                      ),
                      child: Text(
                        '${state.pendingJoinRequests.length} PENDING',
                        style: const TextStyle(
                          color: AppColors.highOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.darkTealSlate,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Text(
                        '${state.boardMembers.length}',
                        style: const TextStyle(
                          color: AppColors.electricTeal,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              onTap: () {
                state.setNavigationTab(AppNavigationTab.collab);
                Navigator.of(context).pop();
              },
            ),
            SidebarNavTile(
              icon: Icons.rate_review_outlined,
              title: 'Client Requests',
              isSelected: state.currentTab == AppNavigationTab.clientRequests,
              trailing: state.isCurrentUserAdmin && state.pendingClientRequestsCount > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warningYellow.withAlpha(38),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.warningYellow),
                      ),
                      child: Text(
                        '${state.pendingClientRequestsCount}',
                        style: const TextStyle(
                          color: AppColors.warningYellow,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : (state.activeBoard != null && !state.isCurrentUserAdmin
                      ? const Icon(Icons.lock_outline_rounded,
                          size: 15, color: AppColors.mutedSilver)
                      : null),
              onTap: () {
                state.setNavigationTab(AppNavigationTab.clientRequests);
                Navigator.of(context).pop();
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(color: AppColors.cardBorder),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                'PREFERENCES',
                style: TextStyle(
                  color: AppColors.mutedSilver.withAlpha(150),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            SidebarNavTile(
              icon: Icons.person_outline_rounded,
              title: 'Profile',
              isSelected: state.currentTab == AppNavigationTab.profile,
              onTap: () {
                state.setNavigationTab(AppNavigationTab.profile);
                Navigator.of(context).pop();
              },
            ),
            SidebarNavTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              isSelected: state.currentTab == AppNavigationTab.settings,
              onTap: () {
                state.setNavigationTab(AppNavigationTab.settings);
                Navigator.of(context).pop();
              },
            ),
            const Spacer(),
            const Divider(color: AppColors.cardBorder),
            SidebarNavTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              iconColor: AppColors.urgentRed,
              isSelected: false,
              onTap: () {
                Navigator.of(context).pop();
                context.read<AppStateProvider>().signOut();
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
