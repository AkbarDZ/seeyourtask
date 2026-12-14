import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:seeyourtask/features/client_portal/data/client_portal_parser.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/task_activity_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/incoming_invitation_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';
import 'package:seeyourtask/features/working_on/domain/models/task_artifact_model.dart';
import 'supabase_service.dart';

class JoinCodeResult {
  final bool success;
  final bool isPendingApproval;
  final bool isAlreadyMember;
  final String? message;
  final BoardModel? board;

  const JoinCodeResult({
    required this.success,
    this.isPendingApproval = false,
    this.isAlreadyMember = false,
    this.message,
    this.board,
  });
}

class SupabaseRepository {
  SupabaseClient? get _client => SupabaseService.client;

  bool get isConnected => _client != null;
  User? get currentUser => _client?.auth.currentUser;

  Future<UserProfile?> fetchCurrentProfile() async {
    final user = currentUser;
    if (user == null || _client == null) return null;

    try {
      final data = await _client!
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        return UserProfile(
          id: user.id,
          displayName: user.email?.split('@').first ?? 'Developer',
          email: user.email ?? '',
          roleTitle: 'Software Engineer',
        );
      }

      return UserProfile(
        id: data['id'] as String,
        displayName: data['display_name'] as String? ?? 'Developer',
        email: data['email'] as String? ?? user.email ?? '',
        avatarUrl: data['avatar_url'] as String?,
        roleTitle: data['role_title'] as String? ?? 'Software Engineer',
        bio: data['bio'] as String? ?? '',
      );
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchCurrentProfile error: $e');
      return null;
    }
  }

  Future<String?> updateUserProfile({
    required String displayName,
    required String roleTitle,
    required String bio,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return 'Not signed in.';

    final cleanName = displayName.trim();
    final cleanRole = roleTitle.trim();
    final cleanBio = bio.trim();

    try {
      await client.from('profiles').update({
        'display_name': cleanName,
        'role_title': cleanRole,
        'bio': cleanBio,
      }).eq('id', user.id);
      return null;
    } catch (e) {
      try {
        await client.from('profiles').update({
          'display_name': cleanName,
          'role_title': cleanRole,
        }).eq('id', user.id);
        return null;
      } catch (fallbackErr) {
        debugPrint('[SupabaseRepository] updateUserProfile error: $fallbackErr');
        return 'Failed to update profile details.';
      }
    }
  }

  Future<({String? url, String? error})> uploadUserAvatar(Uint8List bytes) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) {
      return (url: null, error: 'Supabase connection unavailable.');
    }
    if (bytes.lengthInBytes > 1048576) {
      return (url: null, error: 'Avatar image exceeds the 1 MB limit.');
    }

    final storagePath = '${user.id}/avatar.png';
    try {
      await client.storage.from('avatars').uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              upsert: true,
            ),
          );
      final baseUrl = client.storage.from('avatars').getPublicUrl(storagePath);
      final cacheBustedUrl = '$baseUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await client
          .from('profiles')
          .update({'avatar_url': cacheBustedUrl}).eq('id', user.id);

      return (url: cacheBustedUrl, error: null);
    } catch (e) {
      debugPrint('[SupabaseRepository] uploadUserAvatar error: $e');
      return (
        url: null,
        error: 'Failed to upload profile photo. Verify Section 16 SQL storage setup.',
      );
    }
  }

  Future<bool> removeUserAvatar() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    try {
      try {
        await client.storage.from('avatars').remove([
          '${user.id}/avatar.png',
          '${user.id}/avatar.jpg',
        ]);
      } catch (_) {}

      await client
          .from('profiles')
          .update({'avatar_url': null}).eq('id', user.id);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] removeUserAvatar error: $e');
      return false;
    }
  }

  Future<String?> updatePassword(String newPassword) async {
    final client = _client;
    if (client == null || currentUser == null) {
      return 'Not signed in.';
    }
    try {
      await client.auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } catch (e) {
      debugPrint('[SupabaseRepository] updatePassword error: $e');
      return 'Could not update password. Please ensure it is at least 6 characters.';
    }
  }

  BoardModel _parseBoardItem(Map<String, dynamic> item, User user) {
    final rawLists = (item['lists'] as List<dynamic>?) ?? [];
    final doneListIds = <String>{};
    for (final l in rawLists) {
      if (l['is_done_stage'] == true && l['id'] != null) {
        doneListIds.add(l['id'].toString());
      }
    }

    final cardList = (item['cards'] as List<dynamic>?) ?? [];
    final totalTasks = cardList.length;
    final completedTasks = cardList
        .where((c) => c['list_id'] != null && doneListIds.contains(c['list_id'].toString()))
        .length;

    final createdBy = item['created_by'] as String;
    final creatorProfile = item['profiles'] as Map<String, dynamic>?;
    final rawOwnerName = (creatorProfile?['display_name'] as String?)?.trim();
    final ownerName = (rawOwnerName != null && rawOwnerName.isNotEmpty)
        ? rawOwnerName
        : (createdBy == user.id ? (user.email?.split('@').first ?? 'You') : 'Project Owner');

    final rawMembers = (item['board_members'] as List<dynamic>?) ?? [];
    final List<String> memberNames = [ownerName];
    String? myRole = createdBy == user.id ? 'owner' : null;

    for (final m in rawMembers) {
      final mUserId = m['user_id']?.toString();
      if (myRole == null && mUserId == user.id) {
        myRole = m['role']?.toString();
      }
      final p = m['profiles'] as Map<String, dynamic>?;
      final dName = (p?['display_name'] as String?)?.trim();
      if (dName != null && dName.isNotEmpty && !memberNames.contains(dName)) {
        memberNames.add(dName);
      }
    }

    return BoardModel(
      id: item['id'] as String,
      name: item['name'] as String,
      description: item['description'] as String? ?? '',
      key: item['project_key'] as String? ?? 'PRJ',
      createdBy: createdBy,
      ownerName: ownerName,
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      memberNames: memberNames,
      inviteCode: item['invite_code'] as String? ?? 'SYT-8X9P',
      createdAt: DateTime.tryParse(item['created_at'] as String? ?? '') ?? DateTime.now(),
      rules: ProjectRulesModel.fromJson(item['rules'] as Map<String, dynamic>?),
      currentUserRoleName: myRole,
    );
  }

  Future<List<BoardModel>> fetchBoards() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return [];

    try {
      final res = await client
          .from('boards')
          .select('*, profiles:created_by(display_name), lists(id, is_done_stage), cards(id, list_id), board_members(user_id, role, profiles:user_id(display_name))')
          .order('created_at', ascending: false);

      return (res as List<dynamic>)
          .map((item) => _parseBoardItem(item as Map<String, dynamic>, user))
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchBoards error: $e');
      return [];
    }
  }

  Future<BoardModel?> fetchBoard(String boardId) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;

    try {
      final item = await client
          .from('boards')
          .select('*, profiles:created_by(display_name), lists(id, is_done_stage), cards(id, list_id), board_members(user_id, role, profiles:user_id(display_name))')
          .eq('id', boardId)
          .maybeSingle();

      if (item == null) return null;
      return _parseBoardItem(item, user);
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchBoard error: $e');
      return null;
    }
  }

  Future<BoardModel?> createBoard({
    required String name,
    required String key,
    required String description,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;

    try {
      final genInviteCode = 'SYT-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';

      // 1. Insert Board
      final boardRes = await client.from('boards').insert({
        'name': name,
        'project_key': key.toUpperCase(),
        'description': description,
        'created_by': user.id,
        'invite_code': genInviteCode,
        'rules': const ProjectRulesModel().toJson(),
      }).select().single();

      final boardId = boardRes['id'] as String;

      // 2. Add creator as owner in board_members
      await client.from('board_members').insert({
        'board_id': boardId,
        'user_id': user.id,
        'role': 'owner',
      });

      // 3. Create default workflow stages (lists)
      await client.from('lists').insert([
        {'board_id': boardId, 'title': 'To Do', 'position': 0, 'is_done_stage': false},
        {'board_id': boardId, 'title': 'In Progress', 'position': 1, 'is_done_stage': false},
        {'board_id': boardId, 'title': 'Code Review', 'position': 2, 'is_done_stage': false},
        {'board_id': boardId, 'title': 'Done', 'position': 3, 'is_done_stage': true},
      ]);

      return BoardModel(
        id: boardId,
        name: name,
        description: description,
        key: key.toUpperCase(),
        createdBy: user.id,
        ownerName: user.email?.split('@').first ?? 'You',
        memberNames: [user.email?.split('@').first ?? 'You'],
        inviteCode: boardRes['invite_code'] as String? ?? genInviteCode,
        createdAt: DateTime.now(),
        rules: const ProjectRulesModel(),
      );
    } catch (e) {
      debugPrint('[SupabaseRepository] createBoard error: $e');
      return null;
    }
  }

  Future<List<BoardListModel>> fetchLists(String boardId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('lists')
          .select()
          .eq('board_id', boardId)
          .order('position', ascending: true);

      return (res as List<dynamic>).map((item) {
        return BoardListModel(
          id: item['id'] as String,
          boardId: item['board_id'] as String,
          title: item['title'] as String,
          position: item['position'] as int? ?? 0,
          isDoneStage: item['is_done_stage'] as bool? ?? false,
        );
      }).toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchLists error: $e');
      return [];
    }
  }

  Future<List<TaskCardModel>> fetchCards(String boardId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('cards')
          .select('*')
          .eq('board_id', boardId)
          .order('position', ascending: true);

      final rawItems = (res as List<dynamic>).cast<Map<String, dynamic>>();
      final allUserIds = <String>{};

      for (final item in rawItems) {
        final assigned = item['assigned_to'] as String?;
        if (assigned != null && assigned.isNotEmpty) allUserIds.add(assigned);

        final spotted = (item['spotted_by'] ?? item['reporter_id']) as String?;
        if (spotted != null && spotted.isNotEmpty) allUserIds.add(spotted);

        for (final key in const ['handled_by', 'verified_by', 'watched_by']) {
          final arr = item[key] as List<dynamic>?;
          if (arr != null) {
            for (final uid in arr) {
              final s = uid?.toString() ?? '';
              if (s.isNotEmpty) allUserIds.add(s);
            }
          }
        }
      }

      final profileMap = <String, Map<String, dynamic>>{};
      if (allUserIds.isNotEmpty) {
        final profilesRes = await client
            .from('profiles')
            .select('id, display_name, avatar_url')
            .inFilter('id', allUserIds.toList());
        for (final p in (profilesRes as List<dynamic>)) {
          final map = p as Map<String, dynamic>;
          final id = map['id']?.toString();
          if (id != null) profileMap[id] = map;
        }
      }

      String resolveName(String uid, String fallback) {
        final raw = (profileMap[uid]?['display_name'] as String?)?.trim();
        return (raw != null && raw.isNotEmpty) ? raw : fallback;
      }

      return rawItems.map((item) {
        final handledRaw = item['handled_by'] as List<dynamic>?;
        final verifiedRaw = item['verified_by'] as List<dynamic>?;
        final watchedRaw = item['watched_by'] as List<dynamic>?;

        var handled = handledRaw?.map((e) => e.toString()).where((s) => s.isNotEmpty).toList() ?? [];
        final verified = verifiedRaw?.map((e) => e.toString()).where((s) => s.isNotEmpty).toList() ?? [];
        final watched = watchedRaw?.map((e) => e.toString()).where((s) => s.isNotEmpty).toList() ?? [];

        final assignedToRaw = item['assigned_to'] as String?;
        if (handled.isEmpty && assignedToRaw != null && assignedToRaw.isNotEmpty) {
          handled = [assignedToRaw];
        }

        final primaryAssigneeId = handled.isNotEmpty ? handled.first : null;
        final primaryAssigneeName = primaryAssigneeId != null
            ? resolveName(primaryAssigneeId, 'Assignee')
            : null;
        final primaryAvatar = primaryAssigneeId != null
            ? (profileMap[primaryAssigneeId]?['avatar_url'] as String?)
            : null;

        final spottedId = (item['spotted_by'] ?? item['reporter_id']) as String?;
        final spottedName = spottedId != null ? resolveName(spottedId, 'Reporter') : null;

        return TaskCardModel(
          id: item['id'] as String,
          boardId: item['board_id'] as String,
          listId: item['list_id'] as String,
          title: item['title'] as String,
          description: item['description'] as String? ?? '',
          issueType: IssueType.fromString(item['issue_type'] as String? ?? 'task'),
          priority: TaskPriority.fromString(item['priority'] as String? ?? 'medium'),
          createdBy: item['created_by'] as String?,
          assignedTo: primaryAssigneeId,
          assigneeName: primaryAssigneeName,
          assigneeAvatar: primaryAvatar,
          handledBy: handled,
          handledByNames: handled.map((uid) => resolveName(uid, 'Member')).toList(),
          spottedBy: spottedId,
          spottedByName: spottedName,
          verifiedBy: verified,
          verifiedByNames: verified.map((uid) => resolveName(uid, 'Reviewer')).toList(),
          watchedBy: watched,
          watchedByNames: watched.map((uid) => resolveName(uid, 'Watcher')).toList(),
          position: item['position'] as int? ?? 0,
          storyPoints: item['story_points'] as int?,
          startDate: DateTime.tryParse(item['start_date'] as String? ?? ''),
          dueDate: DateTime.tryParse(item['due_date'] as String? ?? ''),
          isLocked: item['is_locked'] as bool? ?? false,
          completedLate: item['completed_late'] as bool? ?? false,
          completedAt: DateTime.tryParse(item['completed_at'] as String? ?? ''),
          isClientRequest: item['is_client_request'] as bool? ?? false,
          clientRequesterName: item['client_requester_name'] as String?,
        );
      }).toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchCards error: $e');
      return [];
    }
  }

  Future<TaskCardModel?> createCard(TaskCardModel card) async {
    final client = _client;
    final user = currentUser;
    if (client == null) return null;

    final basePayload = <String, dynamic>{
      'board_id': card.boardId,
      'list_id': card.listId,
      'title': card.title,
      'description': card.description,
      'issue_type': card.issueType.name,
      'priority': card.priority.name,
      'assigned_to': card.handledBy.isNotEmpty ? card.handledBy.first : card.assignedTo,
      'reporter_id': card.spottedBy,
      'handled_by': card.handledBy,
      'spotted_by': card.spottedBy,
      'verified_by': card.verifiedBy,
      'watched_by': card.watchedBy,
      'position': card.position,
      'story_points': card.storyPoints,
      'start_date': card.startDate?.toIso8601String(),
      'due_date': card.dueDate?.toIso8601String(),
    };

    try {
      final payloadWithCreator = <String, dynamic>{
        ...basePayload,
        'created_by': card.createdBy ?? user?.id,
        'is_locked': card.isLocked,
        'is_client_request': card.isClientRequest,
        'client_requester_name': card.clientRequesterName,
      };
      final res = await client.from('cards').insert(payloadWithCreator).select().single();
      return card.copyWith(
        id: res['id'] as String?,
        listId: res['list_id'] as String?,
        createdBy: (res['created_by'] as String?) ?? card.createdBy ?? user?.id,
        isLocked: res['is_locked'] as bool? ?? card.isLocked,
        isClientRequest: res['is_client_request'] as bool? ?? card.isClientRequest,
        clientRequesterName:
            (res['client_requester_name'] as String?) ?? card.clientRequesterName,
      );
    } catch (_) {
      // Graceful fallback if Section 11/12 SQL migration has not been run yet
      try {
        final res = await client.from('cards').insert(basePayload).select().single();
        return card.copyWith(
          id: res['id'] as String?,
          listId: res['list_id'] as String?,
          createdBy: card.createdBy ?? user?.id,
        );
      } catch (e) {
        debugPrint('[SupabaseRepository] createCard error: $e');
        return null;
      }
    }
  }

  Future<bool> updateCardLock(String cardId, bool isLocked) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('cards').update({'is_locked': isLocked}).eq('id', cardId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] updateCardLock error: $e');
      return false;
    }
  }

  Future<bool> moveCard(
    String cardId,
    String targetListId, {
    List<String>? updatedHandledBy,
    bool? completedLate,
    DateTime? completedAt,
  }) async {
    final client = _client;
    if (client == null) return false;

    final baseUpdates = <String, dynamic>{'list_id': targetListId};
    if (updatedHandledBy != null) {
      baseUpdates['handled_by'] = updatedHandledBy;
      baseUpdates['assigned_to'] =
          updatedHandledBy.isNotEmpty ? updatedHandledBy.first : null;
    }

    final slaUpdates = <String, dynamic>{...baseUpdates};
    if (completedLate != null) slaUpdates['completed_late'] = completedLate;
    if (completedAt != null) slaUpdates['completed_at'] = completedAt.toIso8601String();

    try {
      await client.from('cards').update(slaUpdates).eq('id', cardId);
      return true;
    } catch (e) {
      if (slaUpdates.length > baseUpdates.length) {
        try {
          await client.from('cards').update(baseUpdates).eq('id', cardId);
          return true;
        } catch (fallbackErr) {
          debugPrint('[SupabaseRepository] moveCard fallback error: $fallbackErr');
          return false;
        }
      }
      debugPrint('[SupabaseRepository] moveCard error: $e');
      return false;
    }
  }

  Future<bool> updateCardDetails({
    required String cardId,
    required String title,
    required String description,
    required IssueType issueType,
    required TaskPriority priority,
    int? storyPoints,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('cards').update({
        'title': title,
        'description': description,
        'issue_type': issueType.name,
        'priority': priority.name,
        'story_points': storyPoints,
      }).eq('id', cardId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] updateCardDetails error: $e');
      return false;
    }
  }

  Future<bool> updateCardDates(
    String cardId,
    DateTime startDate,
    DateTime dueDate, {
    bool? completedLate,
  }) async {
    final client = _client;
    if (client == null) return false;

    final baseUpdates = <String, dynamic>{
      'start_date': startDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
    };
    final fullUpdates = Map<String, dynamic>.from(baseUpdates);
    if (completedLate != null) {
      fullUpdates['completed_late'] = completedLate;
    }

    try {
      await client.from('cards').update(fullUpdates).eq('id', cardId);
      return true;
    } catch (e) {
      if (completedLate != null) {
        try {
          await client.from('cards').update(baseUpdates).eq('id', cardId);
          return true;
        } catch (fallbackErr) {
          debugPrint('[SupabaseRepository] updateCardDates fallback error: $fallbackErr');
          return false;
        }
      }
      debugPrint('[SupabaseRepository] updateCardDates error: $e');
      return false;
    }
  }

  Future<bool> deleteCard(String cardId) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('cards').delete().eq('id', cardId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] deleteCard error: $e');
      return false;
    }
  }

  Future<List<BoardMemberModel>> fetchBoardMembers(
    String boardId, {
    String? ownerUserId,
  }) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('board_members')
          .select('*, profiles:user_id(display_name, email, avatar_url, role_title)')
          .eq('board_id', boardId);

      final members = (res as List<dynamic>)
          .map((item) => BoardMemberModel.fromJson(item as Map<String, dynamic>))
          .toList();

      if (ownerUserId != null &&
          ownerUserId.isNotEmpty &&
          !members.any((m) => m.userId == ownerUserId)) {
        final ownerProfile = await client
            .from('profiles')
            .select('id, display_name, email, avatar_url, role_title')
            .eq('id', ownerUserId)
            .maybeSingle();

        members.insert(
          0,
          BoardMemberModel(
            id: 'owner-$ownerUserId',
            boardId: boardId,
            userId: ownerUserId,
            displayName: ownerProfile?['display_name'] as String? ?? 'Project Owner',
            email: ownerProfile?['email'] as String? ?? '',
            avatarUrl: ownerProfile?['avatar_url'] as String?,
            roleTitle: ownerProfile?['role_title'] as String? ?? 'Project Lead',
            role: BoardMemberRole.owner,
            joinedAt: DateTime.now(),
          ),
        );
      } else if (ownerUserId != null) {
        final idx = members.indexWhere((m) => m.userId == ownerUserId);
        if (idx != -1 && members[idx].role != BoardMemberRole.owner) {
          members[idx] = members[idx].copyWith(role: BoardMemberRole.owner);
        }
      }

      members.sort((a, b) => a.role.index.compareTo(b.role.index));
      return members;
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchBoardMembers error: $e');
      return [];
    }
  }

  Future<List<TaskActivityModel>> fetchTaskActivities(String cardId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('task_activities')
          .select('*, profiles:actor_id(display_name, avatar_url)')
          .eq('card_id', cardId)
          .order('created_at', ascending: false);

      return (res as List<dynamic>).map((item) => TaskActivityModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchTaskActivities error: $e');
      return [];
    }
  }

  Future<List<TaskActivityModel>> fetchBoardActivities(String boardId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('task_activities')
          .select('*, profiles:actor_id(display_name, avatar_url)')
          .eq('board_id', boardId)
          .order('created_at', ascending: false);

      return (res as List<dynamic>).map((item) => TaskActivityModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchBoardActivities error: $e');
      return [];
    }
  }

  Future<bool> logTaskActivity({
    required String cardId,
    required String boardId,
    required String actionType,
    required String description,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    try {
      await client.from('task_activities').insert({
        'card_id': cardId,
        'board_id': boardId,
        'actor_id': user.id,
        'action_type': actionType,
        'description': description,
      });
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] logTaskActivity error: $e');
      return false;
    }
  }

  Future<bool> inviteMemberByEmail({
    required String boardId,
    required String email,
    required String role,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    try {
      final inviteCode = 'INV-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';
      await client.from('board_invitations').insert({
        'board_id': boardId,
        'inviter_id': user.id,
        'invitee_email': email,
        'invite_code': inviteCode,
        'role': role,
        'status': 'pending',
      });
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] inviteMemberByEmail error: $e');
      return false;
    }
  }

  Future<JoinCodeResult> joinBoardByCode(String inviteCode) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) {
      return const JoinCodeResult(success: false, message: 'Supabase client is not connected.');
    }

    final codeClean = inviteCode.trim().toUpperCase();
    if (codeClean.isEmpty) {
      return const JoinCodeResult(success: false, message: 'Please enter a valid invite code.');
    }

    // 1. First attempt: Call atomic SECURITY DEFINER RPC function (handles manual approval & safe access)
    try {
      final rpcRes = await client.rpc('join_board_by_invite_code', params: {
        'code_input': codeClean,
      });

      if (rpcRes != null) {
        if (rpcRes['success'] == false || rpcRes['success'] == 'false') {
          return JoinCodeResult(
            success: false,
            message: rpcRes['message'] as String? ?? 'Invalid or expired invite code.',
          );
        }

        final status = rpcRes['status'] as String? ?? 'pending_approval';
        final message = rpcRes['message'] as String? ?? 'Join request submitted for project owner approval.';
        final targetBoardId = rpcRes['board_id'] as String?;

        if (status == 'pending_approval') {
          return JoinCodeResult(
            success: true,
            isPendingApproval: true,
            message: message,
          );
        }

        if (targetBoardId != null) {
          final joinedBoard = await client.from('boards').select().eq('id', targetBoardId).single();
          final boardModel = BoardModel(
            id: joinedBoard['id'] as String,
            name: joinedBoard['name'] as String,
            description: joinedBoard['description'] as String? ?? '',
            key: joinedBoard['project_key'] as String? ?? 'PRJ',
            createdBy: joinedBoard['created_by'] as String,
            inviteCode: joinedBoard['invite_code'] as String? ?? codeClean,
            createdAt: DateTime.tryParse(joinedBoard['created_at'] as String? ?? '') ?? DateTime.now(),
            rules: ProjectRulesModel.fromJson(joinedBoard['rules'] as Map<String, dynamic>?),
          );

          return JoinCodeResult(
            success: true,
            isAlreadyMember: status == 'already_member',
            message: message,
            board: boardModel,
          );
        }
      }
    } catch (e) {
      debugPrint('[SupabaseRepository] join_board_by_invite_code RPC error/fallback: $e');
    }

    // 2. Second attempt: Direct query fallback
    try {
      final boardRes = await client
          .from('boards')
          .select()
          .eq('invite_code', codeClean)
          .maybeSingle();

      String? targetBoardId;

      if (boardRes != null) {
        final rulesMap = boardRes['rules'] as Map<String, dynamic>?;
        if (rulesMap?['is_locked'] == true) {
          return const JoinCodeResult(success: false, message: 'This project is at full capacity and closed to new members.');
        }
        targetBoardId = boardRes['id'] as String;
        // Invalidate one-time code immediately by rotating to a new randomized code
        final newCode = 'SYT-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';
        await client.from('boards').update({'invite_code': newCode}).eq('id', targetBoardId);
      } else {
        final invRes = await client
            .from('board_invitations')
            .select('*, boards(rules)')
            .eq('invite_code', codeClean)
            .eq('status', 'pending')
            .maybeSingle();
        if (invRes != null) {
          final parentBoard = invRes['boards'] as Map<String, dynamic>?;
          final rulesMap = parentBoard?['rules'] as Map<String, dynamic>?;
          if (rulesMap?['is_locked'] == true) {
            return const JoinCodeResult(success: false, message: 'This project is at full capacity and closed to new members.');
          }
          targetBoardId = invRes['board_id'] as String;
          await client.from('board_invitations').update({'status': 'used'}).eq('id', invRes['id']);
        }
      }

      if (targetBoardId == null) {
        return const JoinCodeResult(success: false, message: 'Invalid or expired invite code.');
      }

      // Submit join request to board_join_requests for owner confirmation
      await client.from('board_join_requests').upsert({
        'board_id': targetBoardId,
        'user_id': user.id,
        'status': 'pending',
      });

      return const JoinCodeResult(
        success: true,
        isPendingApproval: true,
        message: 'Join request sent to project owner for approval.',
      );
    } catch (e) {
      debugPrint('[SupabaseRepository] joinBoardByCode error: $e');
      return JoinCodeResult(success: false, message: 'Error joining workspace: $e');
    }
  }

  Future<List<BoardJoinRequestModel>> fetchPendingJoinRequests(String boardId) async {
    final client = _client;
    if (client == null) return [];

    try {
      final res = await client
          .from('board_join_requests')
          .select('*, profiles:user_id(display_name, email, avatar_url), boards:board_id(name, project_key)')
          .eq('board_id', boardId)
          .eq('status', 'pending')
          .order('requested_at', ascending: false);

      return (res as List<dynamic>)
          .map((item) => BoardJoinRequestModel.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchPendingJoinRequests error: $e');
      return [];
    }
  }

  Future<List<BoardJoinRequestModel>> fetchAllPendingJoinRequestsForOwner() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return [];

    try {
      final res = await client
          .from('board_join_requests')
          .select('*, profiles:user_id(display_name, email, avatar_url), boards:board_id(name, project_key)')
          .eq('status', 'pending')
          .order('requested_at', ascending: false);

      return (res as List<dynamic>)
          .map((item) => BoardJoinRequestModel.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchAllPendingJoinRequestsForOwner error: $e');
      return [];
    }
  }

  Future<bool> approveJoinRequest({
    required String requestId,
    required BoardMemberRole role,
  }) async {
    final client = _client;
    if (client == null) return false;

    // 1. Try RPC
    try {
      final rpcRes = await client.rpc('approve_board_join_request', params: {
        'request_id_input': requestId,
        'assigned_role_input': role.name,
      });
      if (rpcRes != null && (rpcRes['success'] == true || rpcRes['success'] == 'true')) {
        return true;
      }
    } catch (e) {
      debugPrint('[SupabaseRepository] approve_board_join_request RPC error: $e');
    }

    // 2. Direct fallback
    try {
      final req = await client.from('board_join_requests').select().eq('id', requestId).single();
      final boardId = req['board_id'] as String;
      final userId = req['user_id'] as String;

      await client.from('board_members').upsert({
        'board_id': boardId,
        'user_id': userId,
        'role': role.name,
      });

      await client.from('board_join_requests').update({
        'status': 'approved',
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);

      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] approveJoinRequest fallback error: $e');
      return false;
    }
  }

  Future<bool> rejectJoinRequest(String requestId) async {
    final client = _client;
    if (client == null) return false;

    // 1. Try RPC
    try {
      final rpcRes = await client.rpc('reject_board_join_request', params: {
        'request_id_input': requestId,
      });
      if (rpcRes != null && (rpcRes['success'] == true || rpcRes['success'] == 'true')) {
        return true;
      }
    } catch (e) {
      debugPrint('[SupabaseRepository] reject_board_join_request RPC error: $e');
    }

    // 2. Direct fallback
    try {
      await client.from('board_join_requests').update({
        'status': 'rejected',
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] rejectJoinRequest fallback error: $e');
      return false;
    }
  }

  Future<bool> updateBoardRules({
    required String boardId,
    required ProjectRulesModel rules,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('boards').update({
        'rules': rules.toJson(),
      }).eq('id', boardId);

      if (rules.isLocked) {
        // Automatically reject all pending join requests when project is closed/locked
        await client.from('board_join_requests').update({
          'status': 'rejected',
          'reviewed_at': DateTime.now().toIso8601String(),
        }).eq('board_id', boardId).eq('status', 'pending');
      }

      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] updateBoardRules error: $e');
      return false;
    }
  }

  Future<bool> updateBoardMemberRole({
    required String boardId,
    required String userId,
    required BoardMemberRole role,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('board_members').update({
        'role': role.name,
      }).eq('board_id', boardId).eq('user_id', userId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] updateBoardMemberRole error: $e');
      return false;
    }
  }

  Future<bool> removeBoardMember({
    required String boardId,
    required String userId,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client
          .from('board_members')
          .delete()
          .eq('board_id', boardId)
          .eq('user_id', userId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] removeBoardMember error: $e');
      return false;
    }
  }

  Future<String?> regenerateBoardInviteCode(String boardId) async {
    final client = _client;
    if (client == null) return null;

    try {
      final newCode = 'SYT-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';
      await client.from('boards').update({
        'invite_code': newCode,
      }).eq('id', boardId);
      return newCode;
    } catch (e) {
      debugPrint('[SupabaseRepository] regenerateBoardInviteCode error: $e');
      return null;
    }
  }

  Future<bool> deleteBoard(String boardId) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('boards').delete().eq('id', boardId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] deleteBoard error: $e');
      return false;
    }
  }

  Future<bool> updateCardCollaborators({
    required String cardId,
    List<String>? handledBy,
    String? spottedBy,
    bool clearSpottedBy = false,
    List<String>? verifiedBy,
    List<String>? watchedBy,
  }) async {
    final client = _client;
    if (client == null) return false;

    try {
      final updates = <String, dynamic>{};
      if (handledBy != null) {
        updates['handled_by'] = handledBy;
        updates['assigned_to'] = handledBy.isNotEmpty ? handledBy.first : null;
      }
      if (clearSpottedBy) {
        updates['spotted_by'] = null;
        updates['reporter_id'] = null;
      } else if (spottedBy != null) {
        updates['spotted_by'] = spottedBy;
        updates['reporter_id'] = spottedBy;
      }
      if (verifiedBy != null) updates['verified_by'] = verifiedBy;
      if (watchedBy != null) updates['watched_by'] = watchedBy;

      await client.from('cards').update(updates).eq('id', cardId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] updateCardCollaborators error: $e');
      return false;
    }
  }

  Future<List<IncomingInvitationModel>> fetchIncomingInvitations() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null || user.email == null) return [];

    try {
      final res = await client
          .from('board_invitations')
          .select('*, boards:board_id(name, project_key), profiles:inviter_id(display_name)')
          .eq('invitee_email', user.email!)
          .eq('status', 'pending');

      return (res as List<dynamic>)
          .map((item) => IncomingInvitationModel.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchIncomingInvitations error: $e');
      return [];
    }
  }

  Future<bool> acceptInvitation(IncomingInvitationModel invite) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    try {
      await client.from('board_members').upsert({
        'board_id': invite.boardId,
        'user_id': user.id,
        'role': invite.role.name,
      });

      await client.from('board_invitations').update({
        'status': 'accepted',
      }).eq('id', invite.id);

      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] acceptInvitation error: $e');
      return false;
    }
  }

  Future<bool> declineInvitation(String invitationId) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('board_invitations').update({
        'status': 'revoked',
      }).eq('id', invitationId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] declineInvitation error: $e');
      return false;
    }
  }

  Future<({ClientSessionRecord? session, ClientPortalSnapshot? snapshot, String? error})>
      redeemClientPortalCode({
    required String code,
    required String clientName,
  }) async {
    final client = _client;
    if (client == null) {
      return (
        session: null,
        snapshot: null,
        error: 'Supabase connection unavailable.',
      );
    }

    try {
      final res = await client.rpc('redeem_client_portal_code', params: {
        'code_input': code.trim().toUpperCase(),
        'client_name_input': clientName.trim(),
      });
      if (res is! Map<String, dynamic>) {
        return (
          session: null,
          snapshot: null,
          error: 'Unexpected response from server.',
        );
      }

      final success = res['success'] == true || res['success'] == 'true';
      if (!success) {
        return (
          session: null,
          snapshot: null,
          error: res['message'] as String? ?? 'Invalid or expired project code.',
        );
      }

      final token = res['session_token'] as String? ?? '';
      if (token.isEmpty) {
        return (
          session: null,
          snapshot: null,
          error: 'Server did not return a client session token.',
        );
      }

      ClientPortalSnapshot? snapshot;
      String? snapshotErr;
      final inlineSnap = res['snapshot'];
      if (inlineSnap is Map && (inlineSnap['success'] == true || inlineSnap['success'] == 'true')) {
        snapshot = ClientPortalParser.parseSnapshot(Map<String, dynamic>.from(inlineSnap));
      } else {
        final snapshotRes = await fetchClientPortalSnapshot(token);
        snapshot = snapshotRes.snapshot;
        snapshotErr = snapshotRes.error;
      }

      final record = ClientSessionRecord(
        sessionToken: token,
        boardId: res['board_id'] as String? ?? (snapshot?.board.id ?? ''),
        boardName:
            res['board_name'] as String? ?? (snapshot?.board.name ?? 'Project'),
        boardKey:
            res['board_key'] as String? ?? (snapshot?.board.key ?? 'PRJ'),
        ownerName: res['owner_name'] as String? ??
            (snapshot?.board.ownerName ?? 'Project Owner'),
        clientName: res['client_name'] as String? ?? clientName.trim(),
        lastAccessedAt: DateTime.now(),
      );

      return (
        session: record,
        snapshot: snapshot,
        error: snapshotErr,
      );
    } catch (e) {
      debugPrint('[SupabaseRepository] redeemClientPortalCode error: $e');
      return (
        session: null,
        snapshot: null,
        error: 'Unable to redeem project code. Ensure Section 14 & 15 SQL are installed.',
      );
    }
  }

  Future<({ClientPortalSnapshot? snapshot, bool isRevoked, String? error})>
      fetchClientPortalSnapshot(String sessionToken) async {
    final client = _client;
    if (client == null) {
      return (
        snapshot: null,
        isRevoked: false,
        error: 'Supabase connection unavailable.',
      );
    }

    try {
      final res = await client.rpc('fetch_client_portal_snapshot', params: {
        'token_input': sessionToken,
      });
      if (res is! Map) {
        return (
          snapshot: null,
          isRevoked: false,
          error: 'Unexpected response while loading project.',
        );
      }

      final map = Map<String, dynamic>.from(res);
      final success = map['success'] == true || map['success'] == 'true';
      if (!success) {
        return (
          snapshot: null,
          isRevoked: map['revoked'] == true,
          error: map['message'] as String? ?? 'Client session expired or revoked.',
        );
      }

      final parsed = ClientPortalParser.parseSnapshot(map);
      return (snapshot: parsed, isRevoked: false, error: null);
    } on PostgrestException catch (e) {
      debugPrint('[SupabaseRepository] fetchClientPortalSnapshot Postgrest error: ${e.message}');
      return (
        snapshot: null,
        isRevoked: false,
        error: 'Database query failed. Run Section 15 SQL in SUPABASE_SETUP.md.',
      );
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchClientPortalSnapshot error: $e');
      return (
        snapshot: null,
        isRevoked: false,
        error: 'Failed to load client portal data.',
      );
    }
  }

  Future<String?> submitClientPortalRequest({
    required String sessionToken,
    required ClientRequestType requestType,
    required TaskPriority priority,
    required String title,
    required String description,
  }) async {
    final client = _client;
    if (client == null) return 'Supabase connection unavailable.';

    try {
      final res = await client.rpc('submit_client_portal_request', params: {
        'token_input': sessionToken,
        'request_type_input': requestType.dbValue,
        'priority_input': priority.name,
        'title_input': title.trim(),
        'description_input': description.trim(),
      });
      if (res is Map<String, dynamic>) {
        final ok = res['success'] == true || res['success'] == 'true';
        if (!ok) {
          return res['message'] as String? ?? 'Could not submit request.';
        }
      }
      return null;
    } catch (e) {
      debugPrint('[SupabaseRepository] submitClientPortalRequest error: $e');
      return 'Failed to submit client request.';
    }
  }

  Future<List<ClientRequestModel>> fetchClientRequestsForBoard(String boardId) async {
    final client = _client;
    if (client == null || currentUser == null) return [];

    try {
      final res = await client
          .from('client_requests')
          .select('*, profiles:reviewed_by(display_name)')
          .eq('board_id', boardId)
          .order('created_at', ascending: false);

      return (res as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ClientRequestModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchClientRequestsForBoard error: $e');
      return [];
    }
  }

  Future<bool> reviewClientRequest({
    required String requestId,
    required ClientRequestStatus status,
    String? adminResponse,
    String? convertedCardId,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return false;

    try {
      final updates = <String, dynamic>{
        'status': status.name,
        'reviewed_by': user.id,
        'reviewed_at': DateTime.now().toUtc().toIso8601String(),
      };
      if (adminResponse != null && adminResponse.trim().isNotEmpty) {
        updates['admin_response'] = adminResponse.trim();
      }
      if (convertedCardId != null) {
        updates['converted_card_id'] = convertedCardId;
      }
      await client.from('client_requests').update(updates).eq('id', requestId);
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] reviewClientRequest error: $e');
      return false;
    }
  }

  Future<List<ClientRequestModel>> fetchPendingClientRequestsForBoards(
    List<String> boardIds,
  ) async {
    final client = _client;
    if (client == null || currentUser == null || boardIds.isEmpty) return [];

    try {
      final res = await client
          .from('client_requests')
          .select('*, profiles:reviewed_by(display_name)')
          .inFilter('board_id', boardIds)
          .eq('status', 'pending')
          .order('created_at', ascending: false);

      return (res as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ClientRequestModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchPendingClientRequestsForBoards error: $e');
      return [];
    }
  }

  Future<List<TaskArtifactModel>> fetchCardArtifacts(String cardId) async {
    final client = _client;
    if (client == null || currentUser == null) return [];

    try {
      final res = await client
          .from('card_artifacts')
          .select('*, profiles:uploaded_by(display_name)')
          .eq('card_id', cardId)
          .order('created_at', ascending: false);

      return (res as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(TaskArtifactModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[SupabaseRepository] fetchCardArtifacts error: $e');
      return [];
    }
  }

  Future<({TaskArtifactModel? artifact, String? error})> uploadCardArtifact({
    required String boardId,
    required String cardId,
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required String fileType,
    required String extension,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) {
      return (artifact: null, error: 'Supabase connection unavailable.');
    }
    if (bytes.lengthInBytes > 3145728) {
      return (artifact: null, error: 'File exceeds the 3 MB free-tier limit.');
    }

    final randomSuffix = Random().nextInt(999999).toString().padLeft(6, '0');
    final storagePath =
        '$boardId/$cardId/${DateTime.now().microsecondsSinceEpoch}_$randomSuffix.$extension';

    try {
      await client.storage.from('task-artifacts').uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: false),
          );
    } catch (e) {
      debugPrint('[SupabaseRepository] uploadCardArtifact storage error: $e');
      return (
        artifact: null,
        error: 'Storage upload failed. Please ensure Section 16 SQL has been run.',
      );
    }

    try {
      final res = await client
          .from('card_artifacts')
          .insert({
            'card_id': cardId,
            'board_id': boardId,
            'uploaded_by': user.id,
            'file_name': fileName,
            'file_path': storagePath,
            'file_type': fileType,
            'mime_type': mimeType,
            'file_size_bytes': bytes.lengthInBytes,
          })
          .select('*, profiles:uploaded_by(display_name)')
          .single();

      return (artifact: TaskArtifactModel.fromJson(res), error: null);
    } catch (e) {
      debugPrint('[SupabaseRepository] uploadCardArtifact db error: $e');
      try {
        await client.storage.from('task-artifacts').remove([storagePath]);
      } catch (_) {}
      final msg = e.toString().toLowerCase();
      if (msg.contains('maximum') || msg.contains('5')) {
        return (
          artifact: null,
          error: 'Task already reached the maximum of 5 artifacts.',
        );
      }
      return (artifact: null, error: 'Failed to save artifact record.');
    }
  }

  Future<String?> getArtifactSignedUrl(String filePath) async {
    final client = _client;
    if (client == null || filePath.isEmpty) return null;

    try {
      return await client.storage
          .from('task-artifacts')
          .createSignedUrl(filePath, 600);
    } catch (e) {
      debugPrint('[SupabaseRepository] getArtifactSignedUrl error: $e');
      return null;
    }
  }

  Future<bool> deleteCardArtifact(TaskArtifactModel artifact) async {
    final client = _client;
    if (client == null) return false;

    try {
      await client.from('card_artifacts').delete().eq('id', artifact.id);
      if (artifact.filePath.isNotEmpty) {
        try {
          await client.storage
              .from('task-artifacts')
              .remove([artifact.filePath]);
        } catch (storageErr) {
          debugPrint('[SupabaseRepository] remove artifact storage warning: $storageErr');
        }
      }
      return true;
    } catch (e) {
      debugPrint('[SupabaseRepository] deleteCardArtifact error: $e');
      return false;
    }
  }

  Future<void> deleteAllStorageArtifactsForCard(String cardId) async {
    final client = _client;
    if (client == null) return;

    try {
      final rows = await client
          .from('card_artifacts')
          .select('file_path')
          .eq('card_id', cardId);
      final paths = (rows as List<dynamic>)
          .map((r) => (r as Map<String, dynamic>)['file_path']?.toString() ?? '')
          .where((p) => p.isNotEmpty)
          .toList();
      if (paths.isNotEmpty) {
        await client.storage.from('task-artifacts').remove(paths);
      }
    } catch (e) {
      debugPrint('[SupabaseRepository] deleteAllStorageArtifactsForCard warning: $e');
    }
  }
}
