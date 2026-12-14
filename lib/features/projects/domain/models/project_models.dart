enum IssueType {
  task,
  bug,
  story,
  epic;

  String get label {
    switch (this) {
      case IssueType.task:
        return 'Task';
      case IssueType.bug:
        return 'Bug';
      case IssueType.story:
        return 'Story';
      case IssueType.epic:
        return 'Epic';
    }
  }

  static IssueType fromString(String val) {
    switch (val.toLowerCase()) {
      case 'bug':
        return IssueType.bug;
      case 'story':
        return IssueType.story;
      case 'epic':
        return IssueType.epic;
      default:
        return IssueType.task;
    }
  }
}

enum TaskPriority {
  urgent,
  high,
  medium,
  low;

  String get label {
    switch (this) {
      case TaskPriority.urgent:
        return 'Urgent';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  static TaskPriority fromString(String val) {
    switch (val.toLowerCase()) {
      case 'urgent':
        return TaskPriority.urgent;
      case 'high':
        return TaskPriority.high;
      case 'low':
        return TaskPriority.low;
      default:
        return TaskPriority.medium;
    }
  }
}

class UserProfile {
  final String id;
  final String displayName;
  final String email;
  final String? avatarUrl;
  final String roleTitle;
  final String bio;

  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    this.roleTitle = 'Software Engineer',
    this.bio = '',
  });

  UserProfile copyWith({
    String? displayName,
    String? email,
    String? avatarUrl,
    bool clearAvatar = false,
    String? roleTitle,
    String? bio,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
      roleTitle: roleTitle ?? this.roleTitle,
      bio: bio ?? this.bio,
    );
  }
}

class ProjectRulesModel {
  final bool onlyAdminCanCreateTasks;
  final bool onlyCreatorOrAdminCanEditTasks;
  final bool onlyAdminCanDeleteTasks;
  final bool onlyHandledByCanMoveTasks;
  final bool requireVerificationToComplete;
  final String whoCanInvite; // 'owner_only', 'admin_only', 'anyone'
  final bool isLocked; // project locked / full capacity / private

  const ProjectRulesModel({
    this.onlyAdminCanCreateTasks = false,
    this.onlyCreatorOrAdminCanEditTasks = false,
    this.onlyAdminCanDeleteTasks = true,
    this.onlyHandledByCanMoveTasks = false,
    this.requireVerificationToComplete = false,
    this.whoCanInvite = 'owner_only',
    this.isLocked = false,
  });

  Map<String, dynamic> toJson() => {
    'only_admin_can_create_tasks': onlyAdminCanCreateTasks,
    'only_creator_or_admin_can_edit_tasks': onlyCreatorOrAdminCanEditTasks,
    'only_admin_can_delete_tasks': onlyAdminCanDeleteTasks,
    'only_handled_by_can_move_tasks': onlyHandledByCanMoveTasks,
    'require_verification_to_complete': requireVerificationToComplete,
    'who_can_invite': whoCanInvite,
    'is_locked': isLocked,
  };

  factory ProjectRulesModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectRulesModel();
    return ProjectRulesModel(
      onlyAdminCanCreateTasks: json['only_admin_can_create_tasks'] as bool? ?? false,
      onlyCreatorOrAdminCanEditTasks:
          json['only_creator_or_admin_can_edit_tasks'] as bool? ?? false,
      onlyAdminCanDeleteTasks: json['only_admin_can_delete_tasks'] as bool? ?? true,
      onlyHandledByCanMoveTasks: json['only_handled_by_can_move_tasks'] as bool? ?? false,
      requireVerificationToComplete: json['require_verification_to_complete'] as bool? ?? false,
      whoCanInvite: json['who_can_invite'] as String? ?? 'owner_only',
      isLocked: json['is_locked'] as bool? ?? false,
    );
  }

  ProjectRulesModel copyWith({
    bool? onlyAdminCanCreateTasks,
    bool? onlyCreatorOrAdminCanEditTasks,
    bool? onlyAdminCanDeleteTasks,
    bool? onlyHandledByCanMoveTasks,
    bool? requireVerificationToComplete,
    String? whoCanInvite,
    bool? isLocked,
  }) {
    return ProjectRulesModel(
      onlyAdminCanCreateTasks: onlyAdminCanCreateTasks ?? this.onlyAdminCanCreateTasks,
      onlyCreatorOrAdminCanEditTasks:
          onlyCreatorOrAdminCanEditTasks ?? this.onlyCreatorOrAdminCanEditTasks,
      onlyAdminCanDeleteTasks: onlyAdminCanDeleteTasks ?? this.onlyAdminCanDeleteTasks,
      onlyHandledByCanMoveTasks: onlyHandledByCanMoveTasks ?? this.onlyHandledByCanMoveTasks,
      requireVerificationToComplete: requireVerificationToComplete ?? this.requireVerificationToComplete,
      whoCanInvite: whoCanInvite ?? this.whoCanInvite,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

class BoardModel {
  final String id;
  final String name;
  final String description;
  final String key;
  final String createdBy;
  final String ownerName;
  final int totalTasks;
  final int completedTasks;
  final List<String> memberNames;
  final String inviteCode;
  final DateTime createdAt;
  final ProjectRulesModel rules;
  final String? currentUserRoleName;

  const BoardModel({
    required this.id,
    required this.name,
    required this.description,
    required this.key,
    required this.createdBy,
    this.ownerName = 'Project Owner',
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.memberNames = const [],
    this.inviteCode = 'SYT-8X9P',
    required this.createdAt,
    this.rules = const ProjectRulesModel(),
    this.currentUserRoleName,
  });

  BoardModel copyWith({
    String? id,
    String? name,
    String? description,
    String? key,
    String? createdBy,
    String? ownerName,
    int? totalTasks,
    int? completedTasks,
    List<String>? memberNames,
    String? inviteCode,
    DateTime? createdAt,
    ProjectRulesModel? rules,
    String? currentUserRoleName,
  }) {
    return BoardModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      key: key ?? this.key,
      createdBy: createdBy ?? this.createdBy,
      ownerName: ownerName ?? this.ownerName,
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      memberNames: memberNames ?? this.memberNames,
      inviteCode: inviteCode ?? this.inviteCode,
      createdAt: createdAt ?? this.createdAt,
      rules: rules ?? this.rules,
      currentUserRoleName: currentUserRoleName ?? this.currentUserRoleName,
    );
  }

  double get progressPercentage {
    if (totalTasks == 0) return 0.0;
    return (completedTasks / totalTasks).clamp(0.0, 1.0);
  }
}

class BoardListModel {
  final String id;
  final String boardId;
  final String title;
  final int position;
  final bool isDoneStage;

  const BoardListModel({
    required this.id,
    required this.boardId,
    required this.title,
    required this.position,
    this.isDoneStage = false,
  });
}

class TaskCardModel {
  final String id;
  final String boardId;
  final String listId;
  final String title;
  final String description;
  final IssueType issueType;
  final TaskPriority priority;
  final String? createdBy;

  // Option D Collaboration Fields
  // Handled By: Multi-developer assignees
  final List<String> handledBy;
  final List<String> handledByNames;

  // Spotted By: Single reporter (manually assigned by Owner / Co-Admins)
  final String? spottedBy;
  final String? spottedByName;

  // Verified By: Multi-developer code reviewers & QA testers
  final List<String> verifiedBy;
  final List<String> verifiedByNames;

  // Watched By: Multi-stakeholder / client observers
  final List<String> watchedBy;
  final List<String> watchedByNames;

  // Backward compatibility legacy fields
  final String? assignedTo;
  final String? assigneeName;
  final String? assigneeAvatar;

  final int position;
  final int? storyPoints;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int checklistTotal;
  final int checklistCompleted;
  final bool isLocked;
  final bool completedLate;
  final DateTime? completedAt;
  final bool isClientRequest;
  final String? clientRequesterName;

  const TaskCardModel({
    required this.id,
    required this.boardId,
    required this.listId,
    required this.title,
    this.description = '',
    this.issueType = IssueType.task,
    this.priority = TaskPriority.medium,
    this.createdBy,
    this.handledBy = const [],
    this.handledByNames = const [],
    this.spottedBy,
    this.spottedByName,
    this.verifiedBy = const [],
    this.verifiedByNames = const [],
    this.watchedBy = const [],
    this.watchedByNames = const [],
    this.assignedTo,
    this.assigneeName,
    this.assigneeAvatar,
    this.position = 0,
    this.storyPoints,
    this.startDate,
    this.dueDate,
    this.checklistTotal = 0,
    this.checklistCompleted = 0,
    this.isLocked = false,
    this.completedLate = false,
    this.completedAt,
    this.isClientRequest = false,
    this.clientRequesterName,
  });

  List<String> get effectiveHandledBy =>
      handledBy.isNotEmpty ? handledBy : (assignedTo != null ? [assignedTo!] : const []);

  List<String> get effectiveHandledByNames =>
      handledByNames.isNotEmpty ? handledByNames : (assigneeName != null ? [assigneeName!] : const []);

  int? get daysUntilDue {
    if (dueDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDay.difference(today).inDays;
  }

  bool isOverdue({required bool isDone}) {
    if (isDone || dueDate == null) return false;
    return (daysUntilDue ?? 0) < 0;
  }

  bool isDueToday({required bool isDone}) {
    if (isDone || dueDate == null) return false;
    return daysUntilDue == 0;
  }

  bool isFinishedLate({required bool isDone}) {
    if (completedLate) return true;
    if (!isDone || dueDate == null) return false;
    final compareDate = completedAt;
    if (compareDate == null) return false;
    final completedDay = DateTime(compareDate.year, compareDate.month, compareDate.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return completedDay.isAfter(dueDay);
  }

  TaskCardModel copyWith({
    String? id,
    String? listId,
    String? title,
    String? description,
    IssueType? issueType,
    TaskPriority? priority,
    String? createdBy,
    List<String>? handledBy,
    List<String>? handledByNames,
    String? spottedBy,
    String? spottedByName,
    bool clearSpottedBy = false,
    List<String>? verifiedBy,
    List<String>? verifiedByNames,
    List<String>? watchedBy,
    List<String>? watchedByNames,
    String? assignedTo,
    String? assigneeName,
    bool clearAssignedTo = false,
    int? position,
    int? storyPoints,
    bool clearStoryPoints = false,
    DateTime? startDate,
    DateTime? dueDate,
    int? checklistTotal,
    int? checklistCompleted,
    bool? isLocked,
    bool? completedLate,
    DateTime? completedAt,
    bool? isClientRequest,
    String? clientRequesterName,
  }) {
    return TaskCardModel(
      id: id ?? this.id,
      boardId: boardId,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      description: description ?? this.description,
      issueType: issueType ?? this.issueType,
      priority: priority ?? this.priority,
      createdBy: createdBy ?? this.createdBy,
      handledBy: handledBy ?? this.handledBy,
      handledByNames: handledByNames ?? this.handledByNames,
      spottedBy: clearSpottedBy ? null : (spottedBy ?? this.spottedBy),
      spottedByName: clearSpottedBy ? null : (spottedByName ?? this.spottedByName),
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verifiedByNames: verifiedByNames ?? this.verifiedByNames,
      watchedBy: watchedBy ?? this.watchedBy,
      watchedByNames: watchedByNames ?? this.watchedByNames,
      assignedTo: clearAssignedTo ? null : (assignedTo ?? this.assignedTo),
      assigneeName: clearAssignedTo ? null : (assigneeName ?? this.assigneeName),
      assigneeAvatar: clearAssignedTo ? null : assigneeAvatar,
      position: position ?? this.position,
      storyPoints: clearStoryPoints ? null : (storyPoints ?? this.storyPoints),
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      checklistTotal: checklistTotal ?? this.checklistTotal,
      checklistCompleted: checklistCompleted ?? this.checklistCompleted,
      isLocked: isLocked ?? this.isLocked,
      completedLate: completedLate ?? this.completedLate,
      completedAt: completedAt ?? this.completedAt,
      isClientRequest: isClientRequest ?? this.isClientRequest,
      clientRequesterName: clientRequesterName ?? this.clientRequesterName,
    );
  }
}
