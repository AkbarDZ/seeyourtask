import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/auth/presentation/auth_screen.dart';
import 'package:seeyourtask/features/client_portal/presentation/client_portal_shell_screen.dart';
import 'package:seeyourtask/features/collaboration/presentation/client_requests_screen.dart';
import 'package:seeyourtask/features/collaboration/presentation/collab_screen.dart';
import 'package:seeyourtask/features/collaboration/presentation/widgets/collab_join_sheet.dart';
import 'package:seeyourtask/features/home/presentation/home_dashboard_screen.dart';
import 'package:seeyourtask/features/profile/presentation/profile_screen.dart';
import 'package:seeyourtask/features/projects/presentation/project_list_screen.dart';
import 'package:seeyourtask/features/projects/presentation/widgets/project_settings/project_settings_sheet.dart';
import 'package:seeyourtask/features/settings/presentation/settings_screen.dart';
import 'package:seeyourtask/features/working_on/presentation/working_on_screen.dart';
import 'widgets/app_sidebar_drawer.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();

    if (state.isClientPortalMode) {
      return const ClientPortalShellScreen();
    }

    if (!state.isAuthenticated) {
      return const AuthScreen();
    }

    Widget content;
    String title;

    switch (state.currentTab) {
      case AppNavigationTab.home:
        content = const HomeDashboardScreen();
        title = 'SeeYourTask';
        break;
      case AppNavigationTab.projects:
        content = const ProjectListScreen();
        title = 'Projects';
        break;
      case AppNavigationTab.workingOn:
        content = const WorkingOnScreen();
        title = state.activeBoard != null
            ? '${state.activeBoard!.name} (${state.activeBoard!.key})'
            : 'Working On';
        break;
      case AppNavigationTab.collab:
        content = const CollabScreen();
        title = 'Collaboration Hub';
        break;
      case AppNavigationTab.clientRequests:
        content = const ClientRequestsScreen();
        title = 'Client Requests';
        break;
      case AppNavigationTab.profile:
        content = const ProfileScreen();
        title = 'Developer Profile';
        break;
      case AppNavigationTab.settings:
        content = const SettingsScreen();
        title = 'Settings';
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.deepMidnight,
      drawer: const AppSidebarDrawer(),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.logoNoTextTransparent,
              height: 22,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        leading: Builder(
          builder: (scaffoldContext) {
            return IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppColors.offWhite),
              onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
            );
          },
        ),
        actions: [
          if (state.currentTab == AppNavigationTab.workingOn && state.activeBoard != null) ...[
            IconButton(
              icon: const Icon(Icons.sync_rounded, color: AppColors.mutedSilver, size: 20),
              tooltip: 'Sync Board',
              onPressed: () => state.refreshActiveBoard(),
            ),
            if (state.isBoardOwner(state.activeBoard!))
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppColors.softAqua, size: 20),
                tooltip: 'Project Settings',
                onPressed: () => ProjectSettingsSheet.show(context, state.activeBoard!),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                backgroundColor: AppColors.darkTealSlate,
                side: const BorderSide(color: AppColors.electricTeal, width: 0.8),
                label: Text(
                  state.activeBoard!.key,
                  style: const TextStyle(
                    color: AppColors.electricTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                onPressed: () => state.setNavigationTab(AppNavigationTab.projects),
              ),
            ),
          ],
          if (state.currentTab == AppNavigationTab.collab) ...[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                backgroundColor: AppColors.darkTealSlate,
                side: const BorderSide(color: AppColors.softAqua, width: 0.8),
                avatar: const Icon(Icons.vpn_key_rounded, size: 14, color: AppColors.softAqua),
                label: const Text(
                  'Join Project',
                  style: TextStyle(
                    color: AppColors.softAqua,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                onPressed: () => CollabJoinSheet.show(context),
              ),
            ),
          ],
        ],
      ),
      body: SafeArea(child: content),
    );
  }
}
