import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/task_activity_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientPortalParser {
  const ClientPortalParser._();

  static ClientPortalSnapshot parseSnapshot(Map<String, dynamic> data) {
    final boardMap = data['board'] is Map
        ? Map<String, dynamic>.from(data['board'] as Map)
        : <String, dynamic>{};
    final rawLists = (data['lists'] as List<dynamic>?) ?? const [];
    final rawCards = (data['cards'] as List<dynamic>?) ?? const [];
    final rawMembers = (data['members'] as List<dynamic>?) ?? const [];
    final rawActivities = (data['activities'] as List<dynamic>?) ?? const [];
    final rawRequests = (data['requests'] as List<dynamic>?) ?? const [];
    final clientName = data['client_name']?.toString() ?? 'Client Watcher';

    final lists = rawLists.whereType<Map>().map((raw) {
      final item = Map<String, dynamic>.from(raw);
      return BoardListModel(
        id: item['id']?.toString() ?? '',
        boardId: item['board_id']?.toString() ?? (boardMap['id']?.toString() ?? ''),
        title: item['title']?.toString() ?? 'Stage',
        position: (item['position'] as num?)?.toInt() ?? 0,
        isDoneStage: item['is_done_stage'] == true,
      );
    }).toList();

    final members = rawMembers.whereType<Map>().map((raw) {
      final item = Map<String, dynamic>.from(raw);
      return BoardMemberModel(
        id: item['id']?.toString() ?? '',
        boardId: item['board_id']?.toString() ?? (boardMap['id']?.toString() ?? ''),
        userId: item['user_id']?.toString() ?? '',
        displayName: item['display_name']?.toString() ?? 'Team Member',
        email: '',
        avatarUrl: item['avatar_url']?.toString(),
        role: BoardMemberRole.fromString(item['role']?.toString()),
        roleTitle: item['role_title']?.toString() ?? 'Engineer',
        joinedAt:
            DateTime.tryParse(item['joined_at']?.toString() ?? '') ?? DateTime.now(),
      );
    }).toList();

    final nameByUid = <String, String>{};
    for (final m in members) {
      if (m.userId.isNotEmpty) {
        nameByUid[m.userId] = m.displayName;
      }
    }

    String resolveName(String uid, String fallback) => nameByUid[uid] ?? fallback;

    final cards = rawCards.whereType<Map>().map((raw) {
      final item = Map<String, dynamic>.from(raw);
      var handled = (item['handled_by'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((s) => s.isNotEmpty)
              .toList() ??
          [];
      final assignedToRaw = item['assigned_to']?.toString();
      if (handled.isEmpty && assignedToRaw != null && assignedToRaw.isNotEmpty) {
        handled = [assignedToRaw];
      }

      final verified = (item['verified_by'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((s) => s.isNotEmpty)
              .toList() ??
          [];
      final watched = (item['watched_by'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((s) => s.isNotEmpty)
              .toList() ??
          [];

      final primaryAssigneeId = handled.isNotEmpty ? handled.first : null;
      final spottedId = (item['spotted_by'] ?? item['reporter_id'])?.toString();

      return TaskCardModel(
        id: item['id']?.toString() ?? '',
        boardId: item['board_id']?.toString() ?? (boardMap['id']?.toString() ?? ''),
        listId: item['list_id']?.toString() ?? '',
        title: item['title']?.toString() ?? '',
        description: item['description']?.toString() ?? '',
        issueType: IssueType.fromString(item['issue_type']?.toString() ?? 'task'),
        priority: TaskPriority.fromString(item['priority']?.toString() ?? 'medium'),
        createdBy: item['created_by']?.toString(),
        assignedTo: primaryAssigneeId,
        assigneeName:
            primaryAssigneeId != null ? resolveName(primaryAssigneeId, 'Assignee') : null,
        handledBy: handled,
        handledByNames: handled.map((uid) => resolveName(uid, 'Member')).toList(),
        spottedBy: spottedId,
        spottedByName: spottedId != null ? resolveName(spottedId, 'Reporter') : null,
        verifiedBy: verified,
        verifiedByNames: verified.map((uid) => resolveName(uid, 'Reviewer')).toList(),
        watchedBy: watched,
        watchedByNames: watched.map((uid) => resolveName(uid, 'Watcher')).toList(),
        position: (item['position'] as num?)?.toInt() ?? 0,
        storyPoints: (item['story_points'] as num?)?.toInt(),
        startDate: DateTime.tryParse(item['start_date']?.toString() ?? ''),
        dueDate: DateTime.tryParse(item['due_date']?.toString() ?? ''),
        isLocked: item['is_locked'] == true,
        completedLate: item['completed_late'] == true,
        completedAt: DateTime.tryParse(item['completed_at']?.toString() ?? ''),
        isClientRequest: item['is_client_request'] == true,
        clientRequesterName: item['client_requester_name']?.toString(),
      );
    }).toList();

    final doneListIds = lists
        .where((l) => l.isDoneStage || l.title.trim().toLowerCase() == 'done')
        .map((l) => l.id)
        .toSet();
    final completedCount = cards.where((c) => doneListIds.contains(c.listId)).length;

    final board = BoardModel(
      id: boardMap['id']?.toString() ?? '',
      name: boardMap['name']?.toString() ?? 'Project',
      description: boardMap['description']?.toString() ?? '',
      key: boardMap['project_key']?.toString() ?? 'PRJ',
      createdBy: boardMap['created_by']?.toString() ?? '',
      ownerName: boardMap['owner_name']?.toString() ?? 'Project Owner',
      totalTasks: cards.length,
      completedTasks: completedCount,
      memberNames: members.map((m) => m.displayName).toList(),
      inviteCode: '',
      createdAt:
          DateTime.tryParse(boardMap['created_at']?.toString() ?? '') ?? DateTime.now(),
      currentUserRoleName: 'client',
    );

    final activities = rawActivities.whereType<Map>().map((raw) {
      final item = Map<String, dynamic>.from(raw);
      return TaskActivityModel(
        id: item['id']?.toString() ?? '',
        cardId: item['card_id']?.toString() ?? '',
        boardId: item['board_id']?.toString() ?? board.id,
        actorId: item['actor_id']?.toString() ?? '',
        actorName: item['actor_name']?.toString() ?? 'Team Member',
        actionType: item['action_type']?.toString() ?? 'updated',
        description: item['description']?.toString() ?? '',
        createdAt:
            DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
      );
    }).toList();

    final requests = rawRequests
        .whereType<Map>()
        .map((raw) => ClientRequestModel.fromJson(Map<String, dynamic>.from(raw)))
        .toList();

    return ClientPortalSnapshot(
      board: board,
      lists: lists,
      cards: cards,
      members: members,
      activities: activities,
      requests: requests,
      clientName: clientName,
    );
  }
}

