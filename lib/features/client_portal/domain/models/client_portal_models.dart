import 'package:seeyourtask/features/collaboration/domain/models/board_member_model.dart';
import 'package:seeyourtask/features/collaboration/domain/models/task_activity_model.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';

class ClientSessionRecord {
  final String sessionToken;
  final String boardId;
  final String boardName;
  final String boardKey;
  final String ownerName;
  final String clientName;
  final DateTime lastAccessedAt;

  const ClientSessionRecord({
    required this.sessionToken,
    required this.boardId,
    required this.boardName,
    required this.boardKey,
    required this.ownerName,
    required this.clientName,
    required this.lastAccessedAt,
  });

  ClientSessionRecord copyWith({
    String? boardName,
    String? boardKey,
    String? ownerName,
    String? clientName,
    DateTime? lastAccessedAt,
  }) {
    return ClientSessionRecord(
      sessionToken: sessionToken,
      boardId: boardId,
      boardName: boardName ?? this.boardName,
      boardKey: boardKey ?? this.boardKey,
      ownerName: ownerName ?? this.ownerName,
      clientName: clientName ?? this.clientName,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'session_token': sessionToken,
        'board_id': boardId,
        'board_name': boardName,
        'board_key': boardKey,
        'owner_name': ownerName,
        'client_name': clientName,
        'last_accessed_at': lastAccessedAt.toIso8601String(),
      };

  factory ClientSessionRecord.fromJson(Map<String, dynamic> json) {
    return ClientSessionRecord(
      sessionToken: json['session_token'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      boardName: json['board_name'] as String? ?? 'Project',
      boardKey: json['board_key'] as String? ?? 'PRJ',
      ownerName: json['owner_name'] as String? ?? 'Project Owner',
      clientName: json['client_name'] as String? ?? 'Client Watcher',
      lastAccessedAt:
          DateTime.tryParse(json['last_accessed_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

enum ClientRequestType {
  featureRequest,
  scopeChange,
  bugReport,
  priorityEscalation,
  generalInquiry;

  String get label {
    switch (this) {
      case ClientRequestType.featureRequest:
        return 'Feature Request';
      case ClientRequestType.scopeChange:
        return 'Scope Change';
      case ClientRequestType.bugReport:
        return 'Bug / Issue';
      case ClientRequestType.priorityEscalation:
        return 'Priority Escalation';
      case ClientRequestType.generalInquiry:
        return 'General Inquiry';
    }
  }

  String get dbValue {
    switch (this) {
      case ClientRequestType.featureRequest:
        return 'feature_request';
      case ClientRequestType.scopeChange:
        return 'scope_change';
      case ClientRequestType.bugReport:
        return 'bug_report';
      case ClientRequestType.priorityEscalation:
        return 'priority_escalation';
      case ClientRequestType.generalInquiry:
        return 'general_inquiry';
    }
  }

  static ClientRequestType fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'feature_request':
      case 'featurerequest':
        return ClientRequestType.featureRequest;
      case 'scope_change':
      case 'scopechange':
        return ClientRequestType.scopeChange;
      case 'bug_report':
      case 'bugreport':
        return ClientRequestType.bugReport;
      case 'priority_escalation':
      case 'priorityescalation':
        return ClientRequestType.priorityEscalation;
      default:
        return ClientRequestType.generalInquiry;
    }
  }
}

enum ClientRequestStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case ClientRequestStatus.pending:
        return 'Pending Review';
      case ClientRequestStatus.approved:
        return 'Approved';
      case ClientRequestStatus.rejected:
        return 'Rejected';
    }
  }

  static ClientRequestStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'approved':
        return ClientRequestStatus.approved;
      case 'rejected':
        return ClientRequestStatus.rejected;
      default:
        return ClientRequestStatus.pending;
    }
  }
}

class ClientRequestModel {
  final String id;
  final String boardId;
  final String requesterName;
  final ClientRequestType requestType;
  final TaskPriority priority;
  final String title;
  final String description;
  final ClientRequestStatus status;
  final String? adminResponse;
  final String? reviewerName;
  final String? convertedCardId;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  const ClientRequestModel({
    required this.id,
    required this.boardId,
    required this.requesterName,
    required this.requestType,
    required this.priority,
    required this.title,
    required this.description,
    required this.status,
    this.adminResponse,
    this.reviewerName,
    this.convertedCardId,
    required this.createdAt,
    this.reviewedAt,
  });

  ClientRequestModel copyWith({
    ClientRequestStatus? status,
    String? adminResponse,
    String? reviewerName,
    String? convertedCardId,
    DateTime? reviewedAt,
  }) {
    return ClientRequestModel(
      id: id,
      boardId: boardId,
      requesterName: requesterName,
      requestType: requestType,
      priority: priority,
      title: title,
      description: description,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      reviewerName: reviewerName ?? this.reviewerName,
      convertedCardId: convertedCardId ?? this.convertedCardId,
      createdAt: createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  factory ClientRequestModel.fromJson(Map<String, dynamic> json) {
    final reviewerProfile = json['profiles'] as Map<String, dynamic>?;
    return ClientRequestModel(
      id: json['id'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      requesterName: json['requester_name'] as String? ?? 'Client',
      requestType: ClientRequestType.fromString(json['request_type'] as String?),
      priority: TaskPriority.fromString(json['priority'] as String? ?? 'medium'),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: ClientRequestStatus.fromString(json['status'] as String?),
      adminResponse: json['admin_response'] as String?,
      reviewerName: (json['reviewer_name'] as String?) ??
          (reviewerProfile?['display_name'] as String?),
      convertedCardId: json['converted_card_id'] as String?,
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      reviewedAt: DateTime.tryParse(json['reviewed_at'] as String? ?? ''),
    );
  }
}

class TeamMemberContribution {
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final BoardMemberRole role;
  final String roleTitle;
  final int assignedTasksCount;
  final int completedTasksCount;
  final int inProgressTasksCount;
  final int overdueTasksCount;
  final int verifiedReviewsCount;
  final int activityCount;

  const TeamMemberContribution({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.role,
    required this.roleTitle,
    required this.assignedTasksCount,
    required this.completedTasksCount,
    required this.inProgressTasksCount,
    required this.overdueTasksCount,
    required this.verifiedReviewsCount,
    required this.activityCount,
  });

  double get completionRate =>
      assignedTasksCount == 0 ? 0.0 : (completedTasksCount / assignedTasksCount).clamp(0.0, 1.0);
}

class ClientPortalSnapshot {
  final BoardModel board;
  final List<BoardListModel> lists;
  final List<TaskCardModel> cards;
  final List<BoardMemberModel> members;
  final List<TaskActivityModel> activities;
  final List<ClientRequestModel> requests;
  final String clientName;

  const ClientPortalSnapshot({
    required this.board,
    required this.lists,
    required this.cards,
    required this.members,
    required this.activities,
    required this.requests,
    required this.clientName,
  });

  bool isDoneList(String listId) {
    final match = lists.where((l) => l.id == listId).firstOrNull;
    if (match == null) return false;
    return match.isDoneStage || match.title.trim().toLowerCase() == 'done';
  }

  String stageTitle(String listId) {
    final match = lists.where((l) => l.id == listId).firstOrNull;
    return match?.title ?? 'Stage';
  }

  List<TaskActivityModel> activitiesForCard(String cardId) =>
      activities.where((a) => a.cardId == cardId).toList();

  List<TeamMemberContribution> computeMemberContributions() {
    return members.map((member) {
      final uid = member.userId;
      final assignedCards =
          cards.where((c) => c.effectiveHandledBy.contains(uid)).toList();
      final completed = assignedCards.where((c) => isDoneList(c.listId)).length;
      final overdue = assignedCards
          .where((c) => c.isOverdue(isDone: isDoneList(c.listId)))
          .length;
      final inProgress = assignedCards.length - completed;
      final reviews = cards.where((c) => c.verifiedBy.contains(uid)).length;
      final actions = activities.where((a) => a.actorId == uid).length;

      return TeamMemberContribution(
        userId: uid,
        displayName: member.displayName,
        avatarUrl: member.avatarUrl,
        role: member.role,
        roleTitle: member.roleTitle,
        assignedTasksCount: assignedCards.length,
        completedTasksCount: completed,
        inProgressTasksCount: inProgress,
        overdueTasksCount: overdue,
        verifiedReviewsCount: reviews,
        activityCount: actions,
      );
    }).toList();
  }
}

