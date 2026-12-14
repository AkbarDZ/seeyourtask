import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'widgets/client_code_entry_sheet.dart';
import 'widgets/client_overview_tab.dart';
import 'widgets/client_requests_tab.dart';
import 'widgets/client_team_tab.dart';

class ClientPortalShellScreen extends StatefulWidget {
  const ClientPortalShellScreen({super.key});

  @override
  State<ClientPortalShellScreen> createState() => _ClientPortalShellScreenState();
}

class _ClientPortalShellScreenState extends State<ClientPortalShellScreen> {
  int _tabIndex = 0;

  Future<void> _handleRefresh(AppStateProvider state) async {
    final err = await state.refreshClientPortal();
    if (err != null && mounted) {
      AppToast.error(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final snapshot = state.clientSnapshot;

    if (snapshot == null) {
      return const Scaffold(
        backgroundColor: AppColors.deepMidnight,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.electricTeal),
        ),
      );
    }

    final pendingReqCount = snapshot.requests
        .where((r) => r.status == ClientRequestStatus.pending)
        .length;

    return Scaffold(
      backgroundColor: AppColors.deepMidnight,
      appBar: AppBar(
        backgroundColor: AppColors.darkTealSlate,
        elevation: 0,
        title: Row(
          children: [
            Image.asset(AppAssets.logoNoTextTransparent, height: 22),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => ClientCodeEntrySheet.show(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      snapshot.board.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${snapshot.board.key} • Client Watcher (${snapshot.clientName})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.softAqua, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch or Add Project Code',
            icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.softAqua, size: 22),
            onPressed: () => ClientCodeEntrySheet.show(context),
          ),
          IconButton(
            tooltip: 'Sync Project',
            icon: const Icon(Icons.sync_rounded, color: AppColors.mutedSilver, size: 20),
            onPressed: () => _handleRefresh(state),
          ),
          TextButton.icon(
            onPressed: () => state.exitClientPortalToLogin(),
            icon: const Icon(Icons.login_rounded, size: 16, color: AppColors.electricTeal),
            label: const Text(
              'Team Login',
              style: TextStyle(
                color: AppColors.electricTeal,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _tabIndex,
          children: [
            ClientOverviewTab(
              snapshot: snapshot,
              onRefresh: () => _handleRefresh(state),
            ),
            ClientTeamTab(
              snapshot: snapshot,
              onRefresh: () => _handleRefresh(state),
            ),
            ClientRequestsTab(
              snapshot: snapshot,
              onRefresh: () => _handleRefresh(state),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        backgroundColor: AppColors.darkTealSlate,
        indicatorColor: AppColors.electricTeal.withAlpha(35),
        onDestinationSelected: (idx) {
          setState(() => _tabIndex = idx);
          state.refreshClientPortal();
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined, color: AppColors.mutedSilver),
            selectedIcon: Icon(Icons.analytics_rounded, color: AppColors.electricTeal),
            label: 'Tasks & Progress',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_2_outlined, color: AppColors.mutedSilver),
            selectedIcon: Icon(Icons.groups_2_rounded, color: AppColors.electricTeal),
            label: 'Team & Impact',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingReqCount > 0,
              label: Text('$pendingReqCount'),
              child: const Icon(Icons.mark_chat_unread_outlined,
                  color: AppColors.mutedSilver),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingReqCount > 0,
              label: Text('$pendingReqCount'),
              child:
                  const Icon(Icons.mark_chat_unread_rounded, color: AppColors.electricTeal),
            ),
            label: 'Requests',
          ),
        ],
      ),
    );
  }
}

