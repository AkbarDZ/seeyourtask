import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'client_overview_header_card.dart';
import 'client_task_card.dart';
import 'client_task_detail_sheet.dart';

class ClientOverviewTab extends StatefulWidget {
  final ClientPortalSnapshot snapshot;
  final Future<void> Function() onRefresh;

  const ClientOverviewTab({
    super.key,
    required this.snapshot,
    required this.onRefresh,
  });

  @override
  State<ClientOverviewTab> createState() => _ClientOverviewTabState();
}

class _ClientOverviewTabState extends State<ClientOverviewTab> {
  int _filter = 0; // 0: All, 1: Active, 2: Past Due, 3: Done
  bool _boardMode = false;
  String _search = '';

  List<TaskCardModel> _filteredCards() {
    return widget.snapshot.cards.where((c) {
      if (_search.isNotEmpty &&
          !c.title.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      final isDone = widget.snapshot.isDoneList(c.listId);
      switch (_filter) {
        case 1:
          return !isDone;
        case 2:
          return c.isOverdue(isDone: isDone) || c.isFinishedLate(isDone: isDone);
        case 3:
          return isDone;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final overdueCount = snapshot.cards
        .where((c) => c.isOverdue(isDone: snapshot.isDoneList(c.listId)))
        .length;
    final lateDoneCount = snapshot.cards
        .where((c) => c.isFinishedLate(isDone: snapshot.isDoneList(c.listId)))
        .length;
    final cards = _filteredCards();

    return RefreshIndicator(
      color: AppColors.electricTeal,
      backgroundColor: AppColors.darkTealSlate,
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ClientOverviewHeaderCard(
            snapshot: snapshot,
            overdueCount: overdueCount,
            finishedLateCount: lateDoneCount,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v.trim()),
                  style: const TextStyle(color: AppColors.offWhite, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search deliverables...',
                    hintStyle: const TextStyle(color: AppColors.mutedSilver),
                    prefixIcon: const Icon(Icons.search, size: 17, color: AppColors.mutedSilver),
                    filled: true,
                    fillColor: AppColors.darkTealSlate,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, icon: Icon(Icons.view_agenda_outlined, size: 16)),
                  ButtonSegment(value: true, icon: Icon(Icons.view_kanban_outlined, size: 16)),
                ],
                selected: {_boardMode},
                onSelectionChanged: (s) => setState(() => _boardMode = s.first),
                showSelectedIcon: false,
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.electricTeal.withAlpha(35)
                        : AppColors.darkTealSlate,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.electricTeal
                        : AppColors.mutedSilver,
                  ),
                ),
              ),
            ],
          ),
          if (!_boardMode) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in const [
                    (0, 'All'),
                    (1, 'In Progress'),
                    (2, 'Past Due / Late'),
                    (3, 'Completed'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.$2),
                        selected: _filter == entry.$1,
                        onSelected: (_) => setState(() => _filter = entry.$1),
                        backgroundColor: AppColors.darkTealSlate,
                        selectedColor: AppColors.electricTeal.withAlpha(35),
                        side: BorderSide(
                          color: _filter == entry.$1
                              ? AppColors.electricTeal
                              : AppColors.cardBorder,
                        ),
                        labelStyle: TextStyle(
                          color: _filter == entry.$1
                              ? AppColors.electricTeal
                              : AppColors.mutedSilver,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (cards.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                alignment: Alignment.center,
                child: const Text(
                  'No deliverables match your filter.',
                  style: TextStyle(color: AppColors.mutedSilver, fontSize: 13),
                ),
              )
            else
              ...cards.map(
                (card) => ClientTaskCard(
                  card: card,
                  stageTitle: snapshot.stageTitle(card.listId),
                  isDone: snapshot.isDoneList(card.listId),
                  onTap: () => ClientTaskDetailSheet.show(
                    context,
                    task: card,
                    snapshot: snapshot,
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 430,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.lists.length,
                itemBuilder: (context, idx) {
                  final list = snapshot.lists[idx];
                  final stageCards = cards.where((c) => c.listId == list.id).toList();
                  final isDone = snapshot.isDoneList(list.id);
                  return Container(
                    width: 268,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: AppColors.darkTealSlate,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  list.title,
                                  style: TextStyle(
                                    color: isDone
                                        ? AppColors.featureColor
                                        : AppColors.offWhite,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              Text(
                                '${stageCards.length}',
                                style: const TextStyle(
                                  color: AppColors.softAqua,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(color: AppColors.cardBorder, height: 1),
                        Expanded(
                          child: stageCards.isEmpty
                              ? const Center(
                                  child: Text(
                                    'No items',
                                    style: TextStyle(
                                        color: AppColors.mutedSilver, fontSize: 12),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(8),
                                  itemCount: stageCards.length,
                                  itemBuilder: (context, cIdx) {
                                    final c = stageCards[cIdx];
                                    return ClientTaskCard(
                                      card: c,
                                      stageTitle: list.title,
                                      isDone: isDone,
                                      onTap: () => ClientTaskDetailSheet.show(
                                        context,
                                        task: c,
                                        snapshot: snapshot,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
