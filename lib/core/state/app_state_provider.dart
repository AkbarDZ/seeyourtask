import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:seeyourtask/core/data/mock_data.dart';
import 'package:seeyourtask/core/services/realtime_sync_service.dart';
import 'package:seeyourtask/core/services/supabase_service.dart';
import 'package:seeyourtask/core/services/supabase_repository.dart';
import 'package:seeyourtask/features/client_portal/data/client_session_storage.dart';
import 'package:seeyourtask/features/client_portal/domain/models/client_portal_models.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/task_activity_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/incoming_invitation_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/board_join_request_model.dart';
import 'package:seeyourtask/features/working_on/domain/models/task_artifact_model.dart';

enum AppNavigationTab { home, projects, workingOn, collab, clientRequests, profile, settings }
enum WorkingOnViewType { kanban, list, summary, timeline }

class AppStateProvider extends ChangeNotifier {
  final SupabaseRepository _repo = SupabaseRepository();
  final RealtimeSyncService _realtime = RealtimeSyncService();
  final ClientSessionStorage _clientStorage = ClientSessionStorage();

  bool _isAuthenticated = false;
  bool _isDemoMode = false;
  bool _isClientPortalMode = false;
  AppNavigationTab _currentTab = AppNavigationTab.home;
  WorkingOnViewType _activeView = WorkingOnViewType.kanban;
  BoardModel? _activeBoard;

  List<BoardModel> _boards = [];
  List<BoardListModel> _lists = [];
  List<TaskCardModel> _cards = [];
  List<BoardMemberModel> _boardMembers = [];
  final Map<String, List<BoardMemberModel>> _membersByBoard = {};
  List<IncomingInvitationModel> _incomingInvitations = [];
  List<BoardJoinRequestModel> _pendingJoinRequests = [];
  List<BoardJoinRequestModel> _myOutgoingJoinRequests = [];
  final Map<String, List<TaskActivityModel>> _taskActivities = {};
  final Map<String, List<TaskArtifactModel>> _cardArtifacts = {};
  final Map<String, List<ClientRequestModel>> _clientRequestsByBoard = {};
  List<ClientRequestModel> _allPendingClientRequests = [];
  List<ClientSessionRecord> _savedClientSessions = [];
  String? _activeClientToken;
  ClientPortalSnapshot? _clientSnapshot;
  UserProfile _user = MockData.currentUser;

  AppStateProvider() {
    _initSession();
  }

  bool get isAuthenticated => _isAuthenticated;
  bool get isDemoMode => _isDemoMode;
  bool get isClientPortalMode => _isClientPortalMode;
  AppNavigationTab get currentTab => _currentTab;
  WorkingOnViewType get activeView => _activeView;
  BoardModel? get activeBoard => _activeBoard;
  List<BoardModel> get boards => List.unmodifiable(_boards);
  List<BoardListModel> get lists => List.unmodifiable(_lists);
  List<TaskCardModel> get cards => List.unmodifiable(_cards);
  List<BoardMemberModel> get boardMembers => _activeBoard != null
      ? List.unmodifiable(_membersByBoard[_activeBoard!.id] ?? _boardMembers)
      : List.unmodifiable(_boardMembers);
  List<IncomingInvitationModel> get incomingInvitations => List.unmodifiable(_incomingInvitations);
  List<BoardJoinRequestModel> get pendingJoinRequests => List.unmodifiable(_pendingJoinRequests);
  List<BoardJoinRequestModel> get myOutgoingJoinRequests => List.unmodifiable(_myOutgoingJoinRequests);
  List<ClientSessionRecord> get savedClientSessions => List.unmodifiable(_savedClientSessions);
  String? get activeClientToken => _activeClientToken;
  ClientPortalSnapshot? get clientSnapshot => _clientSnapshot;
  List<ClientRequestModel> get activeBoardClientRequests => _activeBoard != null && isCurrentUserAdmin
      ? List.unmodifiable(_clientRequestsByBoard[_activeBoard!.id] ?? const [])
      : const [];
  List<ClientRequestModel> get allPendingClientRequests =>
      List.unmodifiable(_allPendingClientRequests);
  int get pendingClientRequestsCount =>
      activeBoardClientRequests.where((r) => r.status == ClientRequestStatus.pending).length;
  UserProfile get user => _user;

  static const int maxArtifactsPerTask = 5;
  static const int maxArtifactSizeBytes = 3 * 1024 * 1024;
  static const int maxAvatarSizeBytes = 1024 * 1024;
  static const Set<String> allowedImageArtifactExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };
  static const Set<String> allowedDocumentArtifactExtensions = {
    'pdf',
    'txt',
    'md',
    'csv',
    'doc',
    'docx',
    'xls',
    'xlsx',
  };

  String get _effectiveUserId =>
      (!_isDemoMode ? SupabaseService.client?.auth.currentUser?.id : null) ?? _user.id;

  BoardModel? getBoardById(String boardId) =>
      _boards.where((b) => b.id == boardId).firstOrNull;

  TaskCardModel? getCardById(String cardId) =>
      _cards.where((c) => c.id == cardId).firstOrNull;

  List<BoardMemberModel> membersForBoard(String boardId) =>
      List.unmodifiable(_membersByBoard[boardId] ?? const []);

  List<TaskActivityModel> getTaskActivities(String cardId) =>
      List.unmodifiable(_taskActivities[cardId] ?? const []);

  List<TaskArtifactModel> getCardArtifacts(String cardId) =>
      List.unmodifiable(_cardArtifacts[cardId] ?? const []);

  bool isDoneList(String listId) {
    if (listId == 'list-done') return true;
    final match = _lists.where((l) => l.id == listId).firstOrNull;
    if (match == null) return false;
    return match.isDoneStage || match.title.trim().toLowerCase() == 'done';
  }

  bool isInProgressList(String listId) {
    if (isDoneList(listId)) return false;
    if (listId == 'list-in-progress' || listId == 'list-review') return true;
    final idx = _lists.indexWhere((l) => l.id == listId);
    if (idx == -1) return false;
    final lower = _lists[idx].title.trim().toLowerCase();
    if (lower.contains('progress') || lower.contains('review') || lower.contains('doing')) {
      return true;
    }
    return idx > 0 && !_lists[idx].isDoneStage;
  }

  bool isCodeReviewList(String listId) {
    if (isDoneList(listId)) return false;
    if (listId == 'list-review') return true;
    final match = _lists.where((l) => l.id == listId).firstOrNull;
    if (match == null) return false;
    final lower = match.title.trim().toLowerCase();
    return lower.contains('review') || lower.contains('qa') || lower.contains('verify');
  }

  bool taskNeedsReviewerWarning(TaskCardModel task) {
    if (_activeBoard == null) return false;
    final rules = _activeBoard!.rules;
    // Respect peer verification requirement; never flag tasks already Done or locked.
    if (!rules.requireVerificationToComplete) return false;
    if (isDoneList(task.listId) || task.isLocked) return false;
    return isCodeReviewList(task.listId) && task.verifiedBy.isEmpty;
  }

  List<BoardMemberModel> getEligibleReviewersForTask(TaskCardModel task) {
    final handlerIds = task.effectiveHandledBy.toSet();
    return boardMembers.where((m) {
      if (handlerIds.contains(m.userId)) return false;
      return m.role == BoardMemberRole.reporter || m.role == BoardMemberRole.client;
    }).toList();
  }

  List<TaskCardModel> get myAssignedTasks {
    final myId = _effectiveUserId;
    return _cards.where((c) {
      if (isDoneList(c.listId)) return false;
      return c.effectiveHandledBy.contains(_user.id) || c.effectiveHandledBy.contains(myId);
    }).toList();
  }

  List<TaskCardModel> get myOverdueTasks {
    final myId = _effectiveUserId;
    return _cards.where((c) {
      if (isDoneList(c.listId)) return false;
      final isMine =
          c.effectiveHandledBy.contains(_user.id) || c.effectiveHandledBy.contains(myId);
      return isMine && c.isOverdue(isDone: false);
    }).toList();
  }

  List<TaskCardModel> get myCompletedTasks {
    final myId = _effectiveUserId;
    return _cards.where((c) {
      if (!isDoneList(c.listId)) return false;
      return c.effectiveHandledBy.contains(_user.id) || c.effectiveHandledBy.contains(myId);
    }).toList();
  }

  int get boardOverdueCount =>
      _cards.where((c) => c.isOverdue(isDone: isDoneList(c.listId))).length;

  int get boardCompletedLateCount =>
      _cards.where((c) => c.isFinishedLate(isDone: isDoneList(c.listId))).length;

  String getStageTitle(String listId) {
    final match = _lists.where((l) => l.id == listId).firstOrNull;
    return match?.title ?? 'Stage';
  }

  Future<void> _initSession() async {
    final storageState = await _clientStorage.loadState();
    _savedClientSessions = storageState.savedSessions;

    final client = SupabaseService.client;
    final currentAuthUser = client?.auth.currentUser;
    if (currentAuthUser != null) {
      _isClientPortalMode = false;
      _isAuthenticated = true;
      await _clientStorage.setActiveToken(storageState.activeToken, activeMode: false);
      await _loadUserData();
    } else if (storageState.isClientModeActive && storageState.activeToken != null) {
      await resumeClientSession(storageState.activeToken!);
    } else {
      _isAuthenticated = false;
    }
    notifyListeners();
  }

  void _partitionJoinRequests(List<BoardJoinRequestModel> allRequests) {
    final myId = _effectiveUserId;
    final adminBoardIds = _boards.where(isBoardAdmin).map((b) => b.id).toSet();

    _myOutgoingJoinRequests = allRequests.where((r) => r.userId == myId).toList();
    _pendingJoinRequests = allRequests
        .where((r) => r.userId != myId && adminBoardIds.contains(r.boardId))
        .toList();
  }

  Future<void> _refreshGlobalMeta() async {
    if (_isDemoMode || !_isAuthenticated) return;
    final freshBoards = await _repo.fetchBoards();
    _boards = freshBoards;

    if (_activeBoard != null) {
      final updatedActive = _boards.where((b) => b.id == _activeBoard!.id).firstOrNull;
      if (updatedActive != null) {
        _activeBoard = updatedActive;
      } else if (_boards.isNotEmpty) {
        _activeBoard = _boards.first;
        await _loadBoardData(_activeBoard!.id);
      } else {
        _activeBoard = null;
        _lists = [];
        _cards = [];
        _boardMembers = [];
        _realtime.unsubscribeBoard();
      }
    } else if (_boards.isNotEmpty) {
      _activeBoard = _boards.first;
      await _loadBoardData(_activeBoard!.id);
    }

    final allReqs = await _repo.fetchAllPendingJoinRequestsForOwner();
    _partitionJoinRequests(allReqs);
    _incomingInvitations = await _repo.fetchIncomingInvitations();
    await _refreshPendingClientRequestsForAdminBoards();
    notifyListeners();
  }

  Future<void> _refreshPendingClientRequestsForAdminBoards() async {
    final adminBoardIds = _boards.where(isBoardAdmin).map((b) => b.id).toList();
    if (adminBoardIds.isEmpty) {
      _allPendingClientRequests = [];
      return;
    }
    if (_isDemoMode) {
      final list = <ClientRequestModel>[];
      for (final bid in adminBoardIds) {
        final reqs = _clientRequestsByBoard[bid] ?? const [];
        list.addAll(reqs.where((r) => r.status == ClientRequestStatus.pending));
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _allPendingClientRequests = list;
      return;
    }
    _allPendingClientRequests =
        await _repo.fetchPendingClientRequestsForBoards(adminBoardIds);
  }

  Future<void> _loadUserData({String? preferredBoardId}) async {
    final profile = await _repo.fetchCurrentProfile();
    if (profile != null) _user = profile;

    final targetId = preferredBoardId ?? _activeBoard?.id;
    final realBoards = await _repo.fetchBoards();
    _boards = realBoards;
    _incomingInvitations = await _repo.fetchIncomingInvitations();
    final allRequests = await _repo.fetchAllPendingJoinRequestsForOwner();
    _partitionJoinRequests(allRequests);

    _realtime.subscribeGlobal(
      userId: _effectiveUserId,
      onGlobalChange: () {
        _refreshGlobalMeta();
      },
    );

    if (_boards.isNotEmpty) {
      final preserved = targetId != null
          ? _boards.where((b) => b.id == targetId).firstOrNull
          : null;
      _activeBoard = preserved ?? _boards.first;
      await _loadBoardData(_activeBoard!.id);
    } else {
      _activeBoard = null;
      _lists = [];
      _cards = [];
      _boardMembers = [];
      _realtime.unsubscribeBoard();
      await _refreshPendingClientRequestsForAdminBoards();
    }
    notifyListeners();
  }

  Future<void> _loadBoardData(String boardId) async {
    final targetBoard = getBoardById(boardId) ?? _activeBoard;
    if (_isDemoMode) {
      _lists = MockData.getSampleLists(boardId);
      _cards = MockData.getSampleCards(boardId);
      final sampleMembers = MockData.getSampleMembers(boardId);
      _boardMembers = sampleMembers;
      _membersByBoard[boardId] = sampleMembers;
      for (final card in _cards) {
        _taskActivities[card.id] = MockData.getSampleActivities(card.id, boardId);
      }
      _clientRequestsByBoard.putIfAbsent(
        boardId,
        () => [
          ClientRequestModel(
            id: 'creq-demo-1',
            boardId: boardId,
            requesterName: 'Budi Client (Acme Corp)',
            requestType: ClientRequestType.featureRequest,
            priority: TaskPriority.high,
            title: 'Add PDF Sprint Summary Export',
            description: 'Need a weekly PDF export from the client portal for stakeholder sign-off.',
            status: ClientRequestStatus.pending,
            createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
      );
    } else {
      _lists = await _repo.fetchLists(boardId);
      _cards = await _repo.fetchCards(boardId);
      final members = await _repo.fetchBoardMembers(
        boardId,
        ownerUserId: targetBoard?.createdBy,
      );
      _boardMembers = members;
      _membersByBoard[boardId] = members;
      _syncBoardMemberNames(boardId, members);
      _recomputeActiveBoardTaskCounts(notify: false);

      final allRequests = await _repo.fetchAllPendingJoinRequestsForOwner();
      _partitionJoinRequests(allRequests);

      final allActivities = await _repo.fetchBoardActivities(boardId);
      _taskActivities.clear();
      for (final act in allActivities) {
        _taskActivities.putIfAbsent(act.cardId, () => []).add(act);
      }

      if (targetBoard != null && isBoardAdmin(targetBoard)) {
        _clientRequestsByBoard[boardId] =
            await _repo.fetchClientRequestsForBoard(boardId);
      } else {
        _clientRequestsByBoard.remove(boardId);
      }

      _realtime.subscribeBoard(
        boardId: boardId,
        onBoardChange: () {
          if (_activeBoard?.id == boardId && !_isDemoMode) {
            _loadBoardData(boardId);
            refreshBoardById(boardId);
          }
        },
      );
    }
    await _refreshPendingClientRequestsForAdminBoards();
    notifyListeners();
  }

  void _syncBoardMemberNames(String boardId, List<BoardMemberModel> members) {
    final names = members
        .map((m) => m.displayName.trim())
        .where((n) => n.isNotEmpty)
        .toSet()
        .toList();
    if (names.isEmpty) return;

    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx != -1) {
      _boards[idx] = _boards[idx].copyWith(memberNames: names);
      if (_activeBoard?.id == boardId) {
        _activeBoard = _boards[idx];
      }
    }
  }

  void _recomputeActiveBoardTaskCounts({bool notify = true}) {
    if (_activeBoard == null) return;
    final boardId = _activeBoard!.id;
    final total = _cards.length;
    final completed = _cards.where((c) => isDoneList(c.listId)).length;

    _activeBoard = _activeBoard!.copyWith(
      totalTasks: total,
      completedTasks: completed,
    );
    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx != -1) {
      _boards[idx] = _activeBoard!;
    }
    if (notify) notifyListeners();
  }

  Future<void> loadBoardMembersFor(String boardId) async {
    final targetBoard = getBoardById(boardId);
    if (_isDemoMode) {
      final sample = _membersByBoard[boardId] ?? MockData.getSampleMembers(boardId);
      _membersByBoard[boardId] = sample;
      if (_activeBoard?.id == boardId) _boardMembers = sample;
      notifyListeners();
      return;
    }

    final members = await _repo.fetchBoardMembers(
      boardId,
      ownerUserId: targetBoard?.createdBy,
    );
    _membersByBoard[boardId] = members;
    if (_activeBoard?.id == boardId) {
      _boardMembers = members;
    }
    _syncBoardMemberNames(boardId, members);
    notifyListeners();
  }

  Future<void> refreshBoardById(String boardId) async {
    if (_isDemoMode) return;
    final freshBoard = await _repo.fetchBoard(boardId);
    if (freshBoard != null) {
      final idx = _boards.indexWhere((b) => b.id == freshBoard.id);
      if (idx != -1) {
        _boards[idx] = freshBoard;
      } else {
        _boards.insert(0, freshBoard);
      }
      if (_activeBoard?.id == freshBoard.id) {
        _activeBoard = freshBoard;
      }
      notifyListeners();
    }
  }

  Future<void> refreshActiveBoard() async {
    if (_activeBoard == null || _isDemoMode) return;
    await refreshBoardById(_activeBoard!.id);
    await _loadBoardData(_activeBoard!.id);
  }

  Future<void> refreshData() async {
    if (_isDemoMode) {
      notifyListeners();
      return;
    }
    await _loadUserData(preferredBoardId: _activeBoard?.id);
  }

  void continueInDemoMode() {
    _realtime.unsubscribeAll();
    _isDemoMode = true;
    _isAuthenticated = true;
    _user = MockData.currentUser;
    _boards = List.from(MockData.sampleBoards);
    _incomingInvitations = List.from(MockData.getSampleIncomingInvitations());
    _pendingJoinRequests = [];
    _myOutgoingJoinRequests = [];
    if (_boards.isNotEmpty) {
      _activeBoard = _boards.first;
      _loadBoardData(_boards.first.id);
    }
    notifyListeners();
  }

  Future<void> acceptIncomingInvite(IncomingInvitationModel invite) async {
    if (_isDemoMode) {
      _incomingInvitations.removeWhere((i) => i.id == invite.id);
      final target = _boards.where((b) => b.id == invite.boardId).firstOrNull ?? _boards.first;
      setActiveBoard(target);
      notifyListeners();
      return;
    }

    final success = await _repo.acceptInvitation(invite);
    if (success) {
      _incomingInvitations.removeWhere((i) => i.id == invite.id);
      await _loadUserData(preferredBoardId: invite.boardId);
      final target = _boards.where((b) => b.id == invite.boardId).firstOrNull;
      if (target != null) setActiveBoard(target);
    }
  }

  Future<void> declineIncomingInvite(String invitationId) async {
    if (_isDemoMode) {
      _incomingInvitations.removeWhere((i) => i.id == invitationId);
      notifyListeners();
      return;
    }

    final success = await _repo.declineInvitation(invitationId);
    if (success) {
      _incomingInvitations.removeWhere((i) => i.id == invitationId);
      notifyListeners();
    }
  }

  Future<String?> signInWithSupabase({
    required String email,
    required String password,
  }) async {
    final client = SupabaseService.client;
    if (client == null) return 'Supabase client is not initialized.';

    try {
      final res = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (res.user != null) {
        _clearLocalSessionState();
        _isDemoMode = false;
        _isAuthenticated = true;
        await _clientStorage.setActiveToken(_activeClientToken, activeMode: false);
        await _loadUserData();
        return null;
      }
      return 'Authentication failed.';
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to connect to authentication server. Please try again.';
    }
  }

  Future<String?> signUpWithSupabase({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = SupabaseService.client;
    if (client == null) return 'Supabase client is not initialized.';

    try {
      final res = await client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName, 'role_title': 'Lead Engineer'},
      );
      if (res.user != null) {
        _clearLocalSessionState();
        _isDemoMode = false;
        _isAuthenticated = true;
        await _clientStorage.setActiveToken(_activeClientToken, activeMode: false);
        await _loadUserData();
        return null;
      }
      return 'Sign up failed.';
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to complete registration. Please check your connection.';
    }
  }

  void _clearLocalSessionState() {
    _realtime.unsubscribeAll();
    _isAuthenticated = false;
    _isDemoMode = false;
    _isClientPortalMode = false;
    _clientSnapshot = null;
    _currentTab = AppNavigationTab.home;
    _activeView = WorkingOnViewType.kanban;
    _boards = [];
    _lists = [];
    _cards = [];
    _boardMembers = [];
    _membersByBoard.clear();
    _incomingInvitations = [];
    _pendingJoinRequests = [];
    _myOutgoingJoinRequests = [];
    _taskActivities.clear();
    _cardArtifacts.clear();
    _clientRequestsByBoard.clear();
    _allPendingClientRequests = [];
    _activeBoard = null;
    _user = MockData.currentUser;
  }

  Future<void> signOut() async {
    final client = SupabaseService.client;
    final wasDemo = _isDemoMode;
    _clearLocalSessionState();
    await _clientStorage.setActiveToken(_activeClientToken, activeMode: false);
    notifyListeners();

    if (!wasDemo && client != null) {
      try {
        await client.auth.signOut();
      } catch (e) {
        debugPrint('[AppStateProvider] signOut error: $e');
      }
    }
  }

  void setNavigationTab(AppNavigationTab tab) {
    _currentTab = tab;
    notifyListeners();

    if (!_isDemoMode && _activeBoard != null) {
      if (tab == AppNavigationTab.workingOn ||
          tab == AppNavigationTab.collab ||
          tab == AppNavigationTab.clientRequests) {
        _loadBoardData(_activeBoard!.id);
      } else if (tab == AppNavigationTab.projects || tab == AppNavigationTab.home) {
        _refreshGlobalMeta();
      }
    }
  }

  void setActiveView(WorkingOnViewType view) {
    _activeView = view;
    notifyListeners();
  }

  void setActiveBoard(BoardModel board, {bool navigateToWorkspace = true}) {
    _activeBoard = board;
    _loadBoardData(board.id);
    if (navigateToWorkspace) {
      _currentTab = AppNavigationTab.workingOn;
    }
    notifyListeners();
  }

  Future<void> loadTaskActivities(String cardId) async {
    if (_isDemoMode || _activeBoard == null) {
      if (!_taskActivities.containsKey(cardId)) {
        _taskActivities[cardId] = MockData.getSampleActivities(cardId, _activeBoard?.id ?? 'board-01');
      }
    } else {
      final activities = await _repo.fetchTaskActivities(cardId);
      _taskActivities[cardId] = activities;
    }
    notifyListeners();
  }

  Future<void> logActivity(String cardId, String actionType, String description) async {
    final newAct = TaskActivityModel(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      cardId: cardId,
      boardId: _activeBoard?.id ?? '',
      actorId: _effectiveUserId,
      actorName: _user.displayName,
      actorAvatar: _user.avatarUrl,
      actionType: actionType,
      description: description,
      createdAt: DateTime.now(),
    );

    final currentList = _taskActivities[cardId] ?? [];
    _taskActivities[cardId] = [newAct, ...currentList];
    notifyListeners();

    if (!_isDemoMode && _activeBoard != null) {
      await _repo.logTaskActivity(
        cardId: cardId,
        boardId: _activeBoard!.id,
        actionType: actionType,
        description: description,
      );
    }
  }

  String? _validateMoveToTarget(TaskCardModel card, BoardListModel targetList) {
    if (card.isLocked) {
      return 'This completed task is locked by an Admin. Unlock it first to change its stage.';
    }
    if (!canMoveTask(card)) {
      return 'Your project role cannot move this task.';
    }
    final targetIsDone = targetList.isDoneStage || targetList.title.trim().toLowerCase() == 'done';
    final alreadyDone = isDoneList(card.listId);
    if (targetIsDone &&
        !alreadyDone &&
        (_activeBoard?.rules.requireVerificationToComplete ?? false) &&
        card.verifiedBy.isEmpty) {
      if (isCurrentUserAdmin) {
        return 'Peer verification required: assign a Reporter or Watcher to "Verified By" before marking Done.';
      }
      return 'Awaiting Reviewer: an Owner or Co-Admin must assign a Reporter or Watcher to "Verified By" before marking Done.';
    }
    return null;
  }

  Future<String?> _performStageMove({
    required int cardIndex,
    required TaskCardModel currentCard,
    required BoardListModel targetList,
    required String activityMessage,
  }) async {
    final validationError = _validateMoveToTarget(currentCard, targetList);
    if (validationError != null) return validationError;

    final myId = _effectiveUserId;
    final currentHandled = List<String>.from(currentCard.effectiveHandledBy);
    final currentHandledNames = List<String>.from(currentCard.effectiveHandledByNames);
    bool addedSelfAsHandler = false;

    if (!currentHandled.contains(myId) && !currentHandled.contains(_user.id)) {
      currentHandled.add(myId);
      currentHandledNames.add(_user.displayName);
      addedSelfAsHandler = true;
    }

    final targetIsDone =
        targetList.isDoneStage || targetList.title.trim().toLowerCase() == 'done';
    final wasDone = isDoneList(currentCard.listId);
    bool nextCompletedLate = currentCard.completedLate;
    DateTime? nextCompletedAt = currentCard.completedAt;
    if (targetIsDone && !wasDone) {
      nextCompletedAt = DateTime.now();
      if (currentCard.isOverdue(isDone: false)) {
        nextCompletedLate = true;
      }
    }

    _cards[cardIndex] = currentCard.copyWith(
      listId: targetList.id,
      handledBy: currentHandled,
      handledByNames: currentHandledNames,
      assignedTo: currentHandled.isNotEmpty ? currentHandled.first : null,
      assigneeName: currentHandledNames.isNotEmpty ? currentHandledNames.first : null,
      completedLate: nextCompletedLate,
      completedAt: nextCompletedAt,
    );
    _recomputeActiveBoardTaskCounts();

    if (!_isDemoMode) {
      final ok = await _repo.moveCard(
        currentCard.id,
        targetList.id,
        updatedHandledBy: addedSelfAsHandler ? currentHandled : null,
        completedLate: (targetIsDone && !wasDone) ? nextCompletedLate : null,
        completedAt: (targetIsDone && !wasDone) ? nextCompletedAt : null,
      );
      if (!ok) {
        _cards[cardIndex] = currentCard;
        _recomputeActiveBoardTaskCounts();
        return 'Failed to sync stage change. Please check permissions or connection.';
      }
    }

    final lateSuffix = (targetIsDone && !wasDone && nextCompletedLate)
        ? ' • Flagged: Finished Late'
        : '';
    final suffix = addedSelfAsHandler ? ' (auto-assigned as handler)' : '';
    await logActivity(
      currentCard.id,
      'moved_stage',
      '$activityMessage$lateSuffix$suffix',
    );
    return null;
  }

  Future<String?> advanceCardToNextList(String cardId) async {
    final cardIndex = _cards.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) return 'Task not found.';

    final currentCard = _cards[cardIndex];
    final currentListIndex = _lists.indexWhere((l) => l.id == currentCard.listId);
    if (currentListIndex == -1 || currentListIndex >= _lists.length - 1) return null;

    final nextList = _lists[currentListIndex + 1];
    return _performStageMove(
      cardIndex: cardIndex,
      currentCard: currentCard,
      targetList: nextList,
      activityMessage: 'Advanced task to stage "${nextList.title}"',
    );
  }

  Future<String?> regressCardToPreviousList(String cardId) async {
    final cardIndex = _cards.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) return 'Task not found.';

    final currentCard = _cards[cardIndex];
    final currentListIndex = _lists.indexWhere((l) => l.id == currentCard.listId);
    if (currentListIndex <= 0) return null;

    final prevList = _lists[currentListIndex - 1];
    return _performStageMove(
      cardIndex: cardIndex,
      currentCard: currentCard,
      targetList: prevList,
      activityMessage: 'Moved task back to stage "${prevList.title}"',
    );
  }

  Future<String?> moveCardToList(String cardId, String targetListId) async {
    final cardIndex = _cards.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) return 'Task not found.';

    final currentCard = _cards[cardIndex];
    if (currentCard.listId == targetListId) return null;

    final targetList = _lists.where((l) => l.id == targetListId).firstOrNull;
    if (targetList == null) return 'Target stage not found.';

    return _performStageMove(
      cardIndex: cardIndex,
      currentCard: currentCard,
      targetList: targetList,
      activityMessage: 'Moved task to stage "${targetList.title}"',
    );
  }

  Future<String?> addNewTask({
    required String title,
    required String description,
    required IssueType issueType,
    required TaskPriority priority,
    required String listId,
    int? storyPoints,
    DateTime? startDate,
    DateTime? dueDate,
    List<String>? handledBy,
    List<String>? handledByNames,
    String? spottedBy,
    String? spottedByName,
    List<String>? verifiedBy,
    List<String>? verifiedByNames,
    List<String>? watchedBy,
    List<String>? watchedByNames,
    bool isClientRequest = false,
    String? clientRequesterName,
    bool allowEmptyHandlers = false,
  }) async {
    if (_activeBoard == null || !canCreateTask) {
      return 'You do not have permission to create tasks in this project.';
    }

    final myId = _effectiveUserId;
    final start = startDate ?? DateTime.now();
    final due = dueDate ?? start.add(const Duration(days: 3));

    final effectiveHandled = (handledBy != null && handledBy.isNotEmpty)
        ? handledBy
        : (allowEmptyHandlers ? const <String>[] : [myId]);
    final effectiveHandledNames = (handledByNames != null && handledByNames.isNotEmpty)
        ? handledByNames
        : (allowEmptyHandlers ? const <String>[] : [_user.displayName]);

    // Spotted By is NEVER auto-assigned; only Owners/Co-Admins may manually set it
    final effectiveSpotted =
        (isCurrentUserAdmin && spottedBy != null && spottedBy.isNotEmpty) ? spottedBy : null;
    final effectiveSpottedName =
        effectiveSpotted != null ? spottedByName : null;

    final draftTask = TaskCardModel(
      id: 'card-${DateTime.now().millisecondsSinceEpoch}',
      boardId: _activeBoard!.id,
      listId: listId,
      title: title,
      description: description,
      issueType: issueType,
      priority: priority,
      createdBy: myId,
      assignedTo: effectiveHandled.isNotEmpty ? effectiveHandled.first : null,
      assigneeName:
          effectiveHandledNames.isNotEmpty ? effectiveHandledNames.first : null,
      handledBy: effectiveHandled,
      handledByNames: effectiveHandledNames,
      spottedBy: effectiveSpotted,
      spottedByName: effectiveSpottedName,
      verifiedBy: isCurrentUserAdmin ? (verifiedBy ?? const []) : const [],
      verifiedByNames: isCurrentUserAdmin ? (verifiedByNames ?? const []) : const [],
      watchedBy: watchedBy ?? const [],
      watchedByNames: watchedByNames ?? const [],
      position: _cards.where((c) => c.listId == listId).length,
      storyPoints: storyPoints,
      startDate: start,
      dueDate: due,
      isClientRequest: isClientRequest,
      clientRequesterName: clientRequesterName,
    );

    final creationAuditDesc = isClientRequest
        ? 'Created from Client Request (${clientRequesterName ?? "Client"})'
        : (effectiveSpottedName != null
            ? 'Created task (Spotted By: $effectiveSpottedName)'
            : 'Created task');

    if (_isDemoMode) {
      _cards.insert(0, draftTask);
      _recomputeActiveBoardTaskCounts();
      await logActivity(
        draftTask.id,
        'created',
        creationAuditDesc,
      );
      return null;
    }

    final persisted = await _repo.createCard(draftTask);
    if (persisted == null) {
      return 'Failed to save task to database. Please try again.';
    }

    _cards.insert(0, persisted);
    _recomputeActiveBoardTaskCounts();

    await logActivity(
      persisted.id,
      'created',
      creationAuditDesc,
    );
    return null;
  }

  Future<String?> updateTaskDetails({
    required String cardId,
    required String title,
    required String description,
    required IssueType issueType,
    required TaskPriority priority,
    int? storyPoints,
  }) async {
    final index = _cards.indexWhere((c) => c.id == cardId);
    if (index == -1) return 'Task not found.';

    final old = _cards[index];
    if (!canEditTaskDetails(old)) {
      return 'Permission denied: you do not have edit access for this task.';
    }

    _cards[index] = old.copyWith(
      title: title,
      description: description,
      issueType: issueType,
      priority: priority,
      storyPoints: storyPoints,
      clearStoryPoints: storyPoints == null,
    );
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.updateCardDetails(
        cardId: cardId,
        title: title,
        description: description,
        issueType: issueType,
        priority: priority,
        storyPoints: storyPoints,
      );
      if (!ok) {
        _cards[index] = old;
        notifyListeners();
        return 'Failed to save task changes to database.';
      }
    }

    await logActivity(
      cardId,
      'updated',
      'Updated task details ("$title")',
    );
    return null;
  }

  Future<String?> updateTaskDates(
    String cardId,
    DateTime startDate,
    DateTime dueDate,
  ) async {
    final index = _cards.indexWhere((c) => c.id == cardId);
    if (index == -1) return 'Task not found.';

    final old = _cards[index];
    if (!canRescheduleTask(old)) {
      if (old.isLocked) {
        return 'This completed task is locked and cannot be rescheduled.';
      }
      if (isDoneList(old.listId) || old.completedLate) {
        return 'Only the Project Owner can change the due date of a finished or late-flagged task.';
      }
      return 'Read-only access: your role cannot reschedule tasks.';
    }

    bool? updatedCompletedLate;
    if (isDoneList(old.listId) || old.completedLate) {
      final refDate = old.completedAt ?? DateTime.now();
      final refDay = DateTime(refDate.year, refDate.month, refDate.day);
      final newDueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
      updatedCompletedLate = refDay.isAfter(newDueDay);
    }

    _cards[index] = old.copyWith(
      startDate: startDate,
      dueDate: dueDate,
      completedLate: updatedCompletedLate,
    );
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.updateCardDates(
        cardId,
        startDate,
        dueDate,
        completedLate: updatedCompletedLate,
      );
      if (!ok) {
        _cards[index] = old;
        notifyListeners();
        return 'Failed to update schedule in database.';
      }
    }

    await logActivity(
      cardId,
      'rescheduled',
      'Rescheduled timeline (${startDate.day}/${startDate.month} to ${dueDate.day}/${dueDate.month})',
    );
    return null;
  }

  Future<String?> updateCardCollaborators({
    required String cardId,
    List<String>? handledBy,
    List<String>? handledByNames,
    String? spottedBy,
    String? spottedByName,
    bool clearSpottedBy = false,
    List<String>? verifiedBy,
    List<String>? verifiedByNames,
    List<String>? watchedBy,
    List<String>? watchedByNames,
  }) async {
    final index = _cards.indexWhere((c) => c.id == cardId);
    if (index == -1) return 'Task not found.';

    final old = _cards[index];
    if (old.isLocked) {
      return 'This completed task is locked and cannot be modified.';
    }

    if ((spottedBy != null || clearSpottedBy) && !canAssignTaskReporterFor(old)) {
      return 'Only Project Owners and Co-Admins can assign or clear "Spotted By".';
    }
    if (verifiedBy != null && !canAssignTaskVerifierFor(old)) {
      return 'Only Project Owners and Co-Admins can assign "Verified By" reviewers.';
    }
    if ((handledBy != null || watchedBy != null) && !canManageTaskHandlersAndWatchers(old)) {
      return 'Your role cannot modify assignees or watchers on this task.';
    }

    final nextHandled = handledBy ?? old.handledBy;
    final nextHandledNames = handledByNames ?? old.handledByNames;
    final clearingHandled = handledBy != null && handledBy.isEmpty;

    if (verifiedBy != null && verifiedBy.isNotEmpty) {
      final eligibleIds = getEligibleReviewersForTask(
        old.copyWith(handledBy: nextHandled),
      ).map((m) => m.userId).toSet();
      final hasIneligible = verifiedBy.any((uid) => !eligibleIds.contains(uid));
      if (hasIneligible) {
        return 'Invalid reviewer: only Reporters or Watchers (never Handlers) can be assigned to Verified By.';
      }
    }

    _cards[index] = old.copyWith(
      handledBy: nextHandled,
      handledByNames: nextHandledNames,
      assignedTo: nextHandled.isNotEmpty ? nextHandled.first : null,
      assigneeName: nextHandledNames.isNotEmpty ? nextHandledNames.first : null,
      clearAssignedTo: clearingHandled,
      spottedBy: spottedBy ?? old.spottedBy,
      spottedByName: spottedByName ?? old.spottedByName,
      clearSpottedBy: clearSpottedBy,
      verifiedBy: verifiedBy ?? old.verifiedBy,
      verifiedByNames: verifiedByNames ?? old.verifiedByNames,
      watchedBy: watchedBy ?? old.watchedBy,
      watchedByNames: watchedByNames ?? old.watchedByNames,
    );
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.updateCardCollaborators(
        cardId: cardId,
        handledBy: handledBy,
        spottedBy: spottedBy,
        clearSpottedBy: clearSpottedBy,
        verifiedBy: verifiedBy,
        watchedBy: watchedBy,
      );
      if (!ok) {
        _cards[index] = old;
        notifyListeners();
        return 'Failed to sync collaborator changes to database.';
      }
    }

    final summaryParts = <String>[];
    if (handledByNames != null) {
      summaryParts.add(
        handledByNames.isEmpty
            ? 'Cleared Handled By'
            : 'Handled By: ${handledByNames.join(", ")}',
      );
    }
    if (clearSpottedBy) {
      summaryParts.add('Cleared Spotted By');
    } else if (spottedByName != null) {
      summaryParts.add('Spotted By: $spottedByName');
    }
    if (verifiedByNames != null) {
      summaryParts.add(
        verifiedByNames.isEmpty
            ? 'Cleared Verified By'
            : 'Verified By: ${verifiedByNames.join(", ")}',
      );
    }
    if (watchedByNames != null) {
      summaryParts.add(
        watchedByNames.isEmpty
            ? 'Cleared Watched By'
            : 'Watched By: ${watchedByNames.join(", ")}',
      );
    }

    await logActivity(
      cardId,
      'handlers_updated',
      summaryParts.isNotEmpty
          ? summaryParts.join(' • ')
          : 'Updated task collaborators',
    );
    return null;
  }

  Future<String?> sendInvitation({
    required String email,
    required String role,
    String? boardId,
  }) async {
    final targetBoardId = boardId ?? _activeBoard?.id;
    if (targetBoardId == null) return 'No active project selected.';

    if (_isDemoMode) {
      final newMember = BoardMemberModel(
        id: 'mem-${DateTime.now().millisecondsSinceEpoch}',
        boardId: targetBoardId,
        userId: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        displayName: email.split('@').first,
        email: email,
        role: BoardMemberRole.fromString(role),
        roleTitle: 'Invited Member',
        joinedAt: DateTime.now(),
      );
      final list = List<BoardMemberModel>.from(_membersByBoard[targetBoardId] ?? []);
      list.add(newMember);
      _membersByBoard[targetBoardId] = list;
      if (_activeBoard?.id == targetBoardId) _boardMembers = list;
      notifyListeners();
      return null;
    }

    final success = await _repo.inviteMemberByEmail(
      boardId: targetBoardId,
      email: email,
      role: role,
    );
    if (success) {
      await loadBoardMembersFor(targetBoardId);
      return null;
    }
    return 'Failed to send invitation.';
  }

  Future<String?> joinBoardWithCode(String code) async {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) return 'Please enter an invite code.';

    if (_isDemoMode) {
      final matching = _boards.where(
        (b) => b.inviteCode.toUpperCase() == cleanCode,
      ).firstOrNull;
      if (matching == null) {
        return 'Invalid or expired invite code.';
      }
      if (matching.rules.isLocked) {
        return 'This project is at full capacity and closed to new members.';
      }

      final newInviteCode = 'SYT-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';
      final bIdx = _boards.indexWhere((b) => b.id == matching.id);
      if (bIdx != -1) {
        _boards[bIdx] = _boards[bIdx].copyWith(inviteCode: newInviteCode);
      }

      setActiveBoard(_boards[bIdx != -1 ? bIdx : 0]);
      _currentTab = AppNavigationTab.workingOn;
      notifyListeners();
      return null;
    }

    final res = await _repo.joinBoardByCode(cleanCode);
    if (res.success) {
      if (res.isPendingApproval) {
        final allReqs = await _repo.fetchAllPendingJoinRequestsForOwner();
        _partitionJoinRequests(allReqs);
        notifyListeners();
        return 'PENDING_APPROVAL:${res.message ?? "Join request submitted! The project owner must approve your request before you can access the workspace."}';
      }
      if (res.board != null) {
        await _loadUserData(preferredBoardId: res.board!.id);
        final found = _boards.where((b) => b.id == res.board!.id).firstOrNull ?? res.board!;
        setActiveBoard(found);
        _currentTab = AppNavigationTab.workingOn;
        notifyListeners();
        return null;
      }
    }
    return res.message ?? 'Invalid or expired invite code.';
  }

  Future<String?> approveJoinRequest(
    String requestId, [
    BoardMemberRole role = BoardMemberRole.client,
  ]) async {
    final req = _pendingJoinRequests.where((r) => r.id == requestId).firstOrNull;
    if (_isDemoMode) {
      _pendingJoinRequests.removeWhere((r) => r.id == requestId);
      notifyListeners();
      return null;
    }

    final success = await _repo.approveJoinRequest(requestId: requestId, role: role);
    if (success) {
      _pendingJoinRequests.removeWhere((r) => r.id == requestId);
      final targetBoardId = req?.boardId ?? _activeBoard?.id;
      if (targetBoardId != null) {
        await loadBoardMembersFor(targetBoardId);
        await refreshBoardById(targetBoardId);
      }
      notifyListeners();
      return null;
    }
    return 'Failed to approve join request.';
  }

  Future<String?> rejectJoinRequest(String requestId) async {
    if (_isDemoMode) {
      _pendingJoinRequests.removeWhere((r) => r.id == requestId);
      notifyListeners();
      return null;
    }
    final success = await _repo.rejectJoinRequest(requestId);
    if (success) {
      _pendingJoinRequests.removeWhere((r) => r.id == requestId);
      notifyListeners();
      return null;
    }
    return 'Failed to decline request.';
  }

  bool isBoardOwner(BoardModel board) {
    final authId = !_isDemoMode ? SupabaseService.client?.auth.currentUser?.id : null;
    return board.createdBy == _user.id || (authId != null && board.createdBy == authId);
  }

  BoardMemberRole? getRoleOnBoard(BoardModel board) {
    if (isBoardOwner(board)) return BoardMemberRole.owner;
    final authId = !_isDemoMode ? SupabaseService.client?.auth.currentUser?.id : null;

    final cachedMembers = _membersByBoard[board.id];
    if (cachedMembers != null) {
      final found = cachedMembers
          .where((m) => m.userId == _user.id || (authId != null && m.userId == authId))
          .firstOrNull;
      if (found != null) return found.role;
    }

    if (board.currentUserRoleName != null && board.currentUserRoleName!.isNotEmpty) {
      return BoardMemberRole.fromString(board.currentUserRoleName!);
    }
    return null;
  }

  bool isBoardAdmin(BoardModel board) {
    if (isBoardOwner(board)) return true;
    final role = getRoleOnBoard(board);
    return role == BoardMemberRole.owner || role == BoardMemberRole.lead;
  }

  bool get isCurrentUserOwner => _activeBoard != null && isBoardOwner(_activeBoard!);

  BoardMemberRole? get currentUserRole =>
      _activeBoard != null ? getRoleOnBoard(_activeBoard!) : null;

  bool get isCurrentUserAdmin => _activeBoard != null && isBoardAdmin(_activeBoard!);

  bool get canCreateTask {
    if (_activeBoard == null) return false;
    final role = currentUserRole;
    if (role == null) return false;
    if (role == BoardMemberRole.client || role == BoardMemberRole.viewer) return false;
    if (isCurrentUserAdmin) return true;
    if (role == BoardMemberRole.reporter) return true;
    if (role == BoardMemberRole.developer) {
      return !_activeBoard!.rules.onlyAdminCanCreateTasks;
    }
    return false;
  }

  bool get canAssignTaskReporter => isCurrentUserAdmin;

  bool get canAssignTaskVerifier => isCurrentUserAdmin;

  bool canAssignTaskReporterFor(TaskCardModel task) =>
      !task.isLocked && isCurrentUserAdmin;

  bool canAssignTaskVerifierFor(TaskCardModel task) =>
      !task.isLocked && isCurrentUserAdmin;

  bool canLockOrUnlockTask(TaskCardModel task) {
    if (_activeBoard == null || !isCurrentUserAdmin) return false;
    return isDoneList(task.listId) || task.isLocked;
  }

  Future<String?> toggleTaskLock(String cardId) async {
    final index = _cards.indexWhere((c) => c.id == cardId);
    if (index == -1) return 'Task not found.';

    final old = _cards[index];
    if (!isCurrentUserAdmin) {
      return 'Only Project Owners and Co-Admins can lock or unlock completed tasks.';
    }
    if (!old.isLocked && !isDoneList(old.listId)) {
      return 'Only tasks in the Done stage can be locked.';
    }

    final nextLocked = !old.isLocked;
    _cards[index] = old.copyWith(isLocked: nextLocked);
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.updateCardLock(cardId, nextLocked);
      if (!ok) {
        _cards[index] = old;
        notifyListeners();
        return 'Failed to update task lock state in database.';
      }
    }

    await logActivity(
      cardId,
      nextLocked ? 'locked' : 'unlocked',
      nextLocked ? 'Locked completed task' : 'Unlocked completed task',
    );
    return null;
  }

  bool canRescheduleTask(TaskCardModel task) {
    if (_activeBoard == null || task.isLocked) return false;
    // Tier 1 Done Schedule Integrity: once Done or stamped completedLate, ONLY Project Owner can alter dates
    if (isDoneList(task.listId) || task.completedLate) {
      return isCurrentUserOwner;
    }
    return canEditTaskDetails(task);
  }

  bool canEditTaskDetails(TaskCardModel task) {
    if (_activeBoard == null || task.isLocked) return false;
    final role = currentUserRole;
    if (role == null || role == BoardMemberRole.client || role == BoardMemberRole.viewer) {
      return false;
    }
    if (isCurrentUserAdmin) return true;

    final rules = _activeBoard!.rules;
    // When Restricted Task Creation is enabled, only Owners & Co-Admins can edit tasks
    if (rules.onlyAdminCanCreateTasks) return false;

    final myId = _effectiveUserId;
    final isCreator =
        task.createdBy != null && (task.createdBy == _user.id || task.createdBy == myId);

    // Nested creator-only edit governance rule
    if (rules.onlyCreatorOrAdminCanEditTasks) {
      return isCreator;
    }

    if (role == BoardMemberRole.developer) return true;
    if (role == BoardMemberRole.reporter) return isCreator;
    return false;
  }

  bool canManageTaskHandlersAndWatchers(TaskCardModel task) {
    if (_activeBoard == null || task.isLocked) return false;
    if (isCurrentUserAdmin) return true;
    if (currentUserRole != BoardMemberRole.developer) return false;
    return canEditTaskDetails(task);
  }

  bool canManageTaskCollaborators(TaskCardModel task) {
    if (task.isLocked) return false;
    return canManageTaskHandlersAndWatchers(task) ||
        canAssignTaskReporterFor(task) ||
        canAssignTaskVerifierFor(task);
  }

  bool canMoveTask(TaskCardModel task) {
    if (_activeBoard == null || task.isLocked) return false;
    final role = currentUserRole;
    if (role == null) return false;
    if (role == BoardMemberRole.client ||
        role == BoardMemberRole.viewer ||
        role == BoardMemberRole.reporter) {
      return false;
    }
    if (isCurrentUserAdmin) return true;
    if (role == BoardMemberRole.developer) {
      if (_activeBoard!.rules.onlyHandledByCanMoveTasks) {
        final myId = _effectiveUserId;
        return task.effectiveHandledBy.contains(_user.id) ||
            task.effectiveHandledBy.contains(myId);
      }
      return true;
    }
    return false;
  }

  bool get canMoveTasks {
    final role = currentUserRole;
    return role != null &&
        role != BoardMemberRole.client &&
        role != BoardMemberRole.viewer &&
        role != BoardMemberRole.reporter;
  }

  bool get canDeleteTask {
    if (_activeBoard == null) return false;
    if (isCurrentUserOwner) return true;
    if (!_activeBoard!.rules.onlyAdminCanDeleteTasks) {
      final role = currentUserRole;
      return role != null &&
          role != BoardMemberRole.client &&
          role != BoardMemberRole.viewer &&
          role != BoardMemberRole.reporter;
    }
    return isCurrentUserAdmin;
  }

  bool canDeleteSpecificTask(TaskCardModel task) => !task.isLocked && canDeleteTask;

  Future<bool> deleteTask(String cardId) async {
    if (!canDeleteTask) return false;
    final cardIndex = _cards.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) return false;
    if (_cards[cardIndex].isLocked) return false;

    final removed = _cards[cardIndex];
    _cards.removeAt(cardIndex);
    _taskActivities.remove(cardId);
    _cardArtifacts.remove(cardId);
    _recomputeActiveBoardTaskCounts();

    if (!_isDemoMode) {
      await _repo.deleteAllStorageArtifactsForCard(cardId);
      final ok = await _repo.deleteCard(cardId);
      if (!ok) {
        _cards.insert(cardIndex.clamp(0, _cards.length), removed);
        _recomputeActiveBoardTaskCounts();
        return false;
      }
    }
    return true;
  }

  bool canInviteOnBoard(BoardModel board) {
    if (board.rules.isLocked) return false;
    final isOwner = isBoardOwner(board);
    switch (board.rules.whoCanInvite) {
      case 'anyone':
        final role = getRoleOnBoard(board);
        return isOwner ||
            (role != null &&
                role != BoardMemberRole.client &&
                role != BoardMemberRole.viewer);
      case 'admin_only':
        return isBoardAdmin(board);
      case 'owner_only':
      default:
        return isOwner;
    }
  }

  bool get canInviteMembers => _activeBoard != null && canInviteOnBoard(_activeBoard!);

  Future<String?> updateBoardRules(String boardId, ProjectRulesModel newRules) async {
    final targetBoard = getBoardById(boardId);
    if (targetBoard == null) return 'Project not found.';
    if (!isBoardAdmin(targetBoard)) {
      return 'Permission denied: only Project Owners and Co-Admins can modify rules.';
    }

    final updatedBoard = targetBoard.copyWith(rules: newRules);
    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx != -1) _boards[idx] = updatedBoard;
    if (_activeBoard?.id == boardId) _activeBoard = updatedBoard;

    if (newRules.isLocked) {
      _pendingJoinRequests.removeWhere((r) => r.boardId == boardId);
    }
    notifyListeners();

    if (!_isDemoMode) {
      final success = await _repo.updateBoardRules(
        boardId: boardId,
        rules: newRules,
      );
      if (!success) {
        if (idx != -1) _boards[idx] = targetBoard;
        if (_activeBoard?.id == boardId) _activeBoard = targetBoard;
        notifyListeners();
        return 'Failed to save rules to Supabase.';
      }
    }
    return null;
  }

  Future<String?> updateActiveBoardRules(ProjectRulesModel newRules) async {
    if (_activeBoard == null) return 'No active board selected.';
    return updateBoardRules(_activeBoard!.id, newRules);
  }

  Future<String?> updateBoardMemberRole(
    String boardId,
    String memberUserId,
    BoardMemberRole newRole,
  ) async {
    final targetBoard = getBoardById(boardId);
    if (targetBoard == null) return 'Project not found.';
    if (!isBoardAdmin(targetBoard)) {
      return 'Only Project Owners and Co-Admins can change member roles.';
    }
    if (memberUserId == targetBoard.createdBy) {
      return 'Project Owner role cannot be reassigned.';
    }

    final existingList = List<BoardMemberModel>.from(_membersByBoard[boardId] ?? const []);
    final idx = existingList.indexWhere((m) => m.userId == memberUserId);
    BoardMemberModel? oldMember;
    if (idx != -1) {
      oldMember = existingList[idx];
      existingList[idx] = oldMember.copyWith(role: newRole);
      _membersByBoard[boardId] = existingList;
      if (_activeBoard?.id == boardId) _boardMembers = existingList;
      notifyListeners();
    }

    if (!_isDemoMode) {
      final success = await _repo.updateBoardMemberRole(
        boardId: boardId,
        userId: memberUserId,
        role: newRole,
      );
      if (!success) {
        if (idx != -1 && oldMember != null) {
          existingList[idx] = oldMember;
          _membersByBoard[boardId] = existingList;
          if (_activeBoard?.id == boardId) _boardMembers = existingList;
          notifyListeners();
        }
        return 'Failed to update member role in Supabase.';
      }
    }
    return null;
  }

  Future<String?> updateMemberRole(String memberUserId, BoardMemberRole newRole) async {
    if (_activeBoard == null) return 'No active board.';
    return updateBoardMemberRole(_activeBoard!.id, memberUserId, newRole);
  }

  Future<String?> removeMemberFromBoard(String boardId, String memberUserId) async {
    final targetBoard = getBoardById(boardId);
    if (targetBoard == null) return 'Project not found.';
    if (memberUserId == targetBoard.createdBy) {
      return 'The Project Owner cannot leave or be removed from their own project.';
    }

    final myId = _effectiveUserId;
    final isSelfLeave = memberUserId == _user.id || memberUserId == myId;
    if (!isSelfLeave && !isBoardAdmin(targetBoard)) {
      return 'Only Project Owners and Co-Admins can remove collaborators.';
    }

    if (!_isDemoMode) {
      final success = await _repo.removeBoardMember(
        boardId: boardId,
        userId: memberUserId,
      );
      if (!success) return 'Failed to update workspace membership in Supabase.';
    }

    if (isSelfLeave) {
      _boards.removeWhere((b) => b.id == boardId);
      _membersByBoard.remove(boardId);
      if (_activeBoard?.id == boardId) {
        if (_boards.isNotEmpty) {
          _activeBoard = _boards.first;
          await _loadBoardData(_boards.first.id);
        } else {
          _activeBoard = null;
          _lists = [];
          _cards = [];
          _boardMembers = [];
          _realtime.unsubscribeBoard();
        }
      }
      notifyListeners();
      return null;
    }

    final updatedList = List<BoardMemberModel>.from(_membersByBoard[boardId] ?? const [])
      ..removeWhere((m) => m.userId == memberUserId);
    _membersByBoard[boardId] = updatedList;
    if (_activeBoard?.id == boardId) _boardMembers = updatedList;
    _syncBoardMemberNames(boardId, updatedList);
    notifyListeners();
    return null;
  }

  Future<String?> removeMemberFromActiveBoard(String memberUserId) async {
    if (_activeBoard == null) return 'No active board.';
    return removeMemberFromBoard(_activeBoard!.id, memberUserId);
  }

  Future<String?> regenerateBoardInviteCode(String boardId) async {
    final targetBoard = getBoardById(boardId);
    if (targetBoard == null || !canInviteOnBoard(targetBoard)) return null;

    if (_isDemoMode) {
      final newCode = 'SYT-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase().substring(2, 8)}';
      final updated = targetBoard.copyWith(inviteCode: newCode);
      final idx = _boards.indexWhere((b) => b.id == boardId);
      if (idx != -1) _boards[idx] = updated;
      if (_activeBoard?.id == boardId) _activeBoard = updated;
      notifyListeners();
      return newCode;
    }

    final newCode = await _repo.regenerateBoardInviteCode(boardId);
    if (newCode != null) {
      final updated = targetBoard.copyWith(inviteCode: newCode);
      final idx = _boards.indexWhere((b) => b.id == boardId);
      if (idx != -1) _boards[idx] = updated;
      if (_activeBoard?.id == boardId) _activeBoard = updated;
      notifyListeners();
      return newCode;
    }
    return null;
  }

  Future<String?> regenerateActiveBoardInviteCode() async {
    if (_activeBoard == null) return null;
    return regenerateBoardInviteCode(_activeBoard!.id);
  }

  Future<bool> deleteBoardById(String boardId) async {
    final targetBoard = getBoardById(boardId);
    if (targetBoard == null || !isBoardOwner(targetBoard)) return false;

    if (!_isDemoMode) {
      final ok = await _repo.deleteBoard(boardId);
      if (!ok) return false;
    }

    _boards.removeWhere((b) => b.id == boardId);
    _membersByBoard.remove(boardId);
    _pendingJoinRequests.removeWhere((r) => r.boardId == boardId);

    if (_activeBoard?.id == boardId) {
      if (_boards.isNotEmpty) {
        _activeBoard = _boards.first;
        await _loadBoardData(_boards.first.id);
      } else {
        _activeBoard = null;
        _lists = [];
        _cards = [];
        _boardMembers = [];
        _realtime.unsubscribeBoard();
      }
    }
    notifyListeners();
    return true;
  }

  Future<bool> deleteActiveBoard() async {
    if (_activeBoard == null) return false;
    return deleteBoardById(_activeBoard!.id);
  }

  Future<void> createNewBoard({
    required String name,
    required String description,
    required String key,
  }) async {
    if (_isDemoMode) {
      final newBoard = BoardModel(
        id: 'board-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        description: description,
        key: key.toUpperCase(),
        createdBy: _user.id,
        ownerName: _user.displayName,
        memberNames: [_user.displayName],
        createdAt: DateTime.now(),
        currentUserRoleName: 'owner',
      );
      _boards.insert(0, newBoard);
      setActiveBoard(newBoard);
    } else {
      final created = await _repo.createBoard(name: name, key: key, description: description);
      if (created != null) {
        final withRole = created.copyWith(
          ownerName: _user.displayName,
          memberNames: [_user.displayName],
          currentUserRoleName: 'owner',
        );
        _boards.insert(0, withRole);
        setActiveBoard(withRole);
      }
    }
  }

  ClientPortalSnapshot _buildDemoClientSnapshot(
    BoardModel board,
    String clientName,
  ) {
    final lists = MockData.getSampleLists(board.id);
    final cards = MockData.getSampleCards(board.id);
    final members = MockData.getSampleMembers(board.id);
    final activities = [
      for (final card in cards) ...MockData.getSampleActivities(card.id, board.id),
    ];
    final requests = List<ClientRequestModel>.from(
      _clientRequestsByBoard[board.id] ?? const [],
    );

    return ClientPortalSnapshot(
      board: board.copyWith(ownerName: members.first.displayName),
      lists: lists,
      cards: cards,
      members: members,
      activities: activities,
      requests: requests,
      clientName: clientName,
    );
  }

  Future<String?> enterClientPortalWithCode({
    required String code,
    required String clientName,
  }) async {
    final cleanCode = code.trim().toUpperCase();
    final cleanName = clientName.trim().isEmpty ? 'Client Watcher' : clientName.trim();
    if (cleanCode.isEmpty) return 'Please enter a project invite code.';

    if (SupabaseService.client == null) {
      final board = MockData.sampleBoards.where(
        (b) => b.inviteCode.toUpperCase() == cleanCode,
      ).firstOrNull;
      if (board == null) {
        return 'Offline demo mode: use sample code SYT-8X9P, ECM-4K2L, or CPR-7M3Q.';
      }
      final token = 'demo-${board.id}';
      final snapshot = _buildDemoClientSnapshot(board, cleanName);
      final record = ClientSessionRecord(
        sessionToken: token,
        boardId: board.id,
        boardName: board.name,
        boardKey: board.key,
        ownerName: snapshot.board.ownerName,
        clientName: cleanName,
        lastAccessedAt: DateTime.now(),
      );
      _savedClientSessions = await _clientStorage.saveSession(record);
      _activeClientToken = token;
      _clientSnapshot = snapshot;
      _isClientPortalMode = true;
      _isAuthenticated = false;
      _isDemoMode = false;
      notifyListeners();
      return null;
    }

    final res = await _repo.redeemClientPortalCode(
      code: cleanCode,
      clientName: cleanName,
    );
    if (res.session == null || res.snapshot == null) {
      return res.error ?? 'Invalid or expired project code.';
    }

    _savedClientSessions = await _clientStorage.saveSession(res.session!);
    _activeClientToken = res.session!.sessionToken;
    _clientSnapshot = res.snapshot;
    _isClientPortalMode = true;
    _isAuthenticated = false;
    _isDemoMode = false;
    notifyListeners();
    return null;
  }

  Future<String?> resumeClientSession(String sessionToken) async {
    if (sessionToken.startsWith('demo-')) {
      final boardId = sessionToken.substring('demo-'.length);
      final board = MockData.sampleBoards.where((b) => b.id == boardId).firstOrNull;
      if (board == null) {
        await removeSavedClientSession(sessionToken);
        return 'Demo workspace not found.';
      }
      final existing = _savedClientSessions
          .where((s) => s.sessionToken == sessionToken)
          .firstOrNull;
      final clientName = existing?.clientName ?? 'Client Watcher';
      _clientSnapshot = _buildDemoClientSnapshot(board, clientName);
      _activeClientToken = sessionToken;
      _isClientPortalMode = true;
      _isAuthenticated = false;
      await _clientStorage.setActiveToken(sessionToken, activeMode: true);
      notifyListeners();
      return null;
    }

    final res = await _repo.fetchClientPortalSnapshot(sessionToken);
    if (res.snapshot != null) {
      final board = res.snapshot!.board;
      final record = ClientSessionRecord(
        sessionToken: sessionToken,
        boardId: board.id,
        boardName: board.name,
        boardKey: board.key,
        ownerName: board.ownerName,
        clientName: res.snapshot!.clientName,
        lastAccessedAt: DateTime.now(),
      );
      _savedClientSessions = await _clientStorage.saveSession(record);
      _activeClientToken = sessionToken;
      _clientSnapshot = res.snapshot;
      _isClientPortalMode = true;
      _isAuthenticated = false;
      notifyListeners();
      return null;
    }

    if (res.isRevoked) {
      _savedClientSessions = await _clientStorage.removeSession(sessionToken);
      if (_activeClientToken == sessionToken) {
        _activeClientToken = null;
        _clientSnapshot = null;
        _isClientPortalMode = false;
      }
      notifyListeners();
    }
    return res.error ?? 'Could not resume client portal session.';
  }

  Future<String?> refreshClientPortal() async {
    final token = _activeClientToken;
    if (token == null) return null;
    return resumeClientSession(token);
  }

  Future<void> removeSavedClientSession(String sessionToken) async {
    _savedClientSessions = await _clientStorage.removeSession(sessionToken);
    if (_activeClientToken == sessionToken) {
      if (_isClientPortalMode && _savedClientSessions.isNotEmpty) {
        await resumeClientSession(_savedClientSessions.first.sessionToken);
        return;
      }
      _activeClientToken = null;
      _clientSnapshot = null;
      _isClientPortalMode = false;
    }
    notifyListeners();
  }

  Future<void> exitClientPortalToLogin() async {
    _isClientPortalMode = false;
    _clientSnapshot = null;
    await _clientStorage.setActiveToken(_activeClientToken, activeMode: false);
    notifyListeners();
  }

  Future<String?> submitClientRequest({
    required ClientRequestType type,
    required TaskPriority priority,
    required String title,
    required String description,
  }) async {
    final token = _activeClientToken;
    final snapshot = _clientSnapshot;
    if (token == null || snapshot == null) return 'No active client session.';
    if (title.trim().isEmpty) return 'Please enter a request title.';

    if (token.startsWith('demo-')) {
      final newReq = ClientRequestModel(
        id: 'creq-${DateTime.now().millisecondsSinceEpoch}',
        boardId: snapshot.board.id,
        requesterName: snapshot.clientName,
        requestType: type,
        priority: priority,
        title: title.trim(),
        description: description.trim(),
        status: ClientRequestStatus.pending,
        createdAt: DateTime.now(),
      );
      final updatedReqs = [newReq, ...snapshot.requests];
      _clientRequestsByBoard[snapshot.board.id] = updatedReqs;
      _clientSnapshot = ClientPortalSnapshot(
        board: snapshot.board,
        lists: snapshot.lists,
        cards: snapshot.cards,
        members: snapshot.members,
        activities: snapshot.activities,
        requests: updatedReqs,
        clientName: snapshot.clientName,
      );
      notifyListeners();
      return null;
    }

    final err = await _repo.submitClientPortalRequest(
      sessionToken: token,
      requestType: type,
      priority: priority,
      title: title,
      description: description,
    );
    if (err == null) {
      await refreshClientPortal();
    }
    return err;
  }

  Future<String?> reviewClientRequest({
    required ClientRequestModel request,
    required ClientRequestStatus newStatus,
    String? adminResponse,
    bool createTaskOnApprove = false,
    List<String>? assignedHandlerIds,
    List<String>? assignedHandlerNames,
    String? targetListId,
    DateTime? dueDate,
  }) async {
    if (_activeBoard == null || !isCurrentUserAdmin) {
      return 'Only Project Owners and Co-Admins can review Client Requests.';
    }

    String? createdCardId;
    if (createTaskOnApprove &&
        newStatus == ClientRequestStatus.approved &&
        _lists.isNotEmpty) {
      final createErr = await addNewTask(
        title: request.title,
        description: request.description.trim(),
        issueType: request.requestType == ClientRequestType.bugReport
            ? IssueType.bug
            : (request.requestType == ClientRequestType.featureRequest
                ? IssueType.story
                : IssueType.task),
        priority: request.priority,
        listId: targetListId ?? _lists.first.id,
        dueDate: dueDate,
        handledBy: assignedHandlerIds,
        handledByNames: assignedHandlerNames,
        allowEmptyHandlers: true,
        isClientRequest: true,
        clientRequesterName: request.requesterName,
      );
      if (createErr != null) {
        return createErr;
      }
      if (_cards.isNotEmpty) {
        createdCardId = _cards.first.id;
      }
    }

    final list = List<ClientRequestModel>.from(
      _clientRequestsByBoard[request.boardId] ?? const [],
    );
    final idx = list.indexWhere((r) => r.id == request.id);
    ClientRequestModel? oldItem;
    if (idx != -1) {
      oldItem = list[idx];
      list[idx] = oldItem.copyWith(
        status: newStatus,
        adminResponse: adminResponse?.trim(),
        reviewerName: _user.displayName,
        convertedCardId: createdCardId,
        reviewedAt: DateTime.now(),
      );
      _clientRequestsByBoard[request.boardId] = list;
    }
    if (newStatus != ClientRequestStatus.pending) {
      _allPendingClientRequests.removeWhere((r) => r.id == request.id);
    }
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.reviewClientRequest(
        requestId: request.id,
        status: newStatus,
        adminResponse: adminResponse,
        convertedCardId: createdCardId,
      );
      if (!ok) {
        if (idx != -1 && oldItem != null) {
          list[idx] = oldItem;
          _clientRequestsByBoard[request.boardId] = list;
        }
        await _refreshPendingClientRequestsForAdminBoards();
        notifyListeners();
        return 'Failed to save client request decision in Supabase.';
      }
    }
    return null;
  }

  void _syncOwnProfileAcrossCachedMembers() {
    final myId = _effectiveUserId;
    List<BoardMemberModel> patchList(List<BoardMemberModel> source) {
      return source.map((m) {
        if (m.userId == myId || m.userId == _user.id) {
          return BoardMemberModel(
            id: m.id,
            boardId: m.boardId,
            userId: m.userId,
            displayName: _user.displayName,
            email: m.email,
            avatarUrl: _user.avatarUrl,
            role: m.role,
            roleTitle: _user.roleTitle,
            joinedAt: m.joinedAt,
          );
        }
        return m;
      }).toList();
    }

    _boardMembers = patchList(_boardMembers);
    for (final boardId in _membersByBoard.keys.toList()) {
      _membersByBoard[boardId] = patchList(_membersByBoard[boardId]!);
    }
  }

  Future<String?> updateUserProfile({
    required String displayName,
    required String roleTitle,
    required String bio,
  }) async {
    final cleanName = displayName.trim();
    final cleanRole = roleTitle.trim();
    final cleanBio = bio.trim();

    if (cleanName.isEmpty) return 'Display name cannot be empty.';
    if (cleanRole.isEmpty) return 'Role title cannot be empty.';
    if (cleanBio.length > 160) return 'Bio must be 160 characters or fewer.';

    final old = _user;
    _user = old.copyWith(
      displayName: cleanName,
      roleTitle: cleanRole,
      bio: cleanBio,
    );
    _syncOwnProfileAcrossCachedMembers();
    notifyListeners();

    if (!_isDemoMode) {
      final err = await _repo.updateUserProfile(
        displayName: cleanName,
        roleTitle: cleanRole,
        bio: cleanBio,
      );
      if (err != null) {
        _user = old;
        _syncOwnProfileAcrossCachedMembers();
        notifyListeners();
        return err;
      }
    }
    return null;
  }

  Future<String?> uploadUserAvatar(Uint8List bytes) async {
    if (bytes.lengthInBytes > maxAvatarSizeBytes) {
      return 'Profile image must be 1 MB or smaller.';
    }
    if (_isDemoMode) {
      return 'Custom avatar upload requires a live Supabase account.';
    }
    final res = await _repo.uploadUserAvatar(bytes);
    if (res.url == null) {
      return res.error ?? 'Failed to upload profile photo.';
    }
    _user = _user.copyWith(avatarUrl: res.url);
    _syncOwnProfileAcrossCachedMembers();
    notifyListeners();
    return null;
  }

  Future<String?> removeUserAvatar() async {
    final old = _user;
    _user = old.copyWith(clearAvatar: true);
    _syncOwnProfileAcrossCachedMembers();
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.removeUserAvatar();
      if (!ok) {
        _user = old;
        _syncOwnProfileAcrossCachedMembers();
        notifyListeners();
        return 'Failed to remove profile photo.';
      }
    }
    return null;
  }

  Future<String?> updateUserPassword(String newPassword) async {
    if (newPassword.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    if (_isDemoMode) {
      return 'Password updates are only available for Supabase accounts.';
    }
    return _repo.updatePassword(newPassword);
  }

  bool canUploadArtifact(TaskCardModel task) =>
      !task.isLocked && canEditTaskDetails(task);

  bool canDeleteArtifact(TaskCardModel task, TaskArtifactModel artifact) {
    if (task.isLocked) return false;
    if (isCurrentUserAdmin) return true;
    final myId = _effectiveUserId;
    return artifact.uploadedBy == myId || artifact.uploadedBy == _user.id;
  }

  Future<void> loadCardArtifacts(String cardId) async {
    if (_isDemoMode) {
      _cardArtifacts.putIfAbsent(cardId, () => []);
      notifyListeners();
      return;
    }
    _cardArtifacts[cardId] = await _repo.fetchCardArtifacts(cardId);
    notifyListeners();
  }

  ({String fileType, String mimeType})? _resolveArtifactMeta(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return (fileType: 'image', mimeType: 'image/jpeg');
      case 'png':
        return (fileType: 'image', mimeType: 'image/png');
      case 'webp':
        return (fileType: 'image', mimeType: 'image/webp');
      case 'pdf':
        return (fileType: 'document', mimeType: 'application/pdf');
      case 'txt':
        return (fileType: 'document', mimeType: 'text/plain');
      case 'md':
        return (fileType: 'document', mimeType: 'text/markdown');
      case 'csv':
        return (fileType: 'document', mimeType: 'text/csv');
      case 'doc':
        return (fileType: 'document', mimeType: 'application/msword');
      case 'docx':
        return (
          fileType: 'document',
          mimeType:
              'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        );
      case 'xls':
        return (fileType: 'document', mimeType: 'application/vnd.ms-excel');
      case 'xlsx':
        return (
          fileType: 'document',
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
      default:
        return null;
    }
  }

  Future<String?> uploadCardArtifact({
    required TaskCardModel task,
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (task.isLocked) return 'This task is locked and cannot accept new files.';
    if (!canEditTaskDetails(task)) {
      return 'You do not have permission to attach artifacts to this task.';
    }
    final existing = _cardArtifacts[task.id] ?? const [];
    if (existing.length >= maxArtifactsPerTask) {
      return 'Maximum $maxArtifactsPerTask artifacts per task reached.';
    }
    if (bytes.lengthInBytes > maxArtifactSizeBytes) {
      return 'File exceeds the 3 MB limit per artifact.';
    }

    final dotIdx = fileName.lastIndexOf('.');
    final ext = (dotIdx != -1 && dotIdx < fileName.length - 1)
        ? fileName.substring(dotIdx + 1).toLowerCase()
        : '';
    final meta = _resolveArtifactMeta(ext);
    if (meta == null) {
      return 'Unsupported file type. Allowed: JPG, PNG, WEBP, PDF, TXT, MD, CSV, DOC/X, XLS/X.';
    }

    if (_isDemoMode) {
      return 'Task artifact uploads require a live Supabase workspace.';
    }

    final res = await _repo.uploadCardArtifact(
      boardId: task.boardId,
      cardId: task.id,
      fileName: fileName,
      bytes: bytes,
      mimeType: meta.mimeType,
      fileType: meta.fileType,
      extension: ext,
    );
    if (res.artifact == null) {
      return res.error ?? 'Failed to upload artifact.';
    }

    _cardArtifacts[task.id] = [res.artifact!, ...existing];
    notifyListeners();
    await logActivity(
      task.id,
      'artifact_added',
      'Attached ${meta.fileType}: $fileName (${res.artifact!.formattedSize})',
    );
    return null;
  }

  Future<String?> getArtifactSignedUrl(TaskArtifactModel artifact) async {
    if (_isDemoMode) return null;
    return _repo.getArtifactSignedUrl(artifact.filePath);
  }

  Future<String?> deleteCardArtifact(
    TaskCardModel task,
    TaskArtifactModel artifact,
  ) async {
    if (!canDeleteArtifact(task, artifact)) {
      return 'You do not have permission to delete this artifact.';
    }
    final current = List<TaskArtifactModel>.from(_cardArtifacts[task.id] ?? const []);
    _cardArtifacts[task.id] = current.where((a) => a.id != artifact.id).toList();
    notifyListeners();

    if (!_isDemoMode) {
      final ok = await _repo.deleteCardArtifact(artifact);
      if (!ok) {
        _cardArtifacts[task.id] = current;
        notifyListeners();
        return 'Failed to delete artifact from storage.';
      }
    }

    await logActivity(
      task.id,
      'artifact_removed',
      'Removed attachment: ${artifact.fileName}',
    );
    return null;
  }
}
