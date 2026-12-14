enum BoardMemberRole {
  owner,
  lead,
  developer,
  reporter,
  client,
  viewer;

  String get label {
    switch (this) {
      case BoardMemberRole.owner:
        return 'Project Owner';
      case BoardMemberRole.lead:
        return 'Co-Admin (Lead)';
      case BoardMemberRole.developer:
        return 'Member (Handled By)';
      case BoardMemberRole.reporter:
        return 'Reporter (Spotted By)';
      case BoardMemberRole.client:
        return 'Watcher / Client (Watched By)';
      case BoardMemberRole.viewer:
        return 'Viewer (Observer)';
    }
  }

  static BoardMemberRole fromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'owner':
        return BoardMemberRole.owner;
      case 'lead':
      case 'co-admin':
      case 'co_admin':
      case 'admin':
        return BoardMemberRole.lead;
      case 'reporter':
      case 'spotted_by':
        return BoardMemberRole.reporter;
      case 'client':
      case 'watcher':
      case 'watched_by':
        return BoardMemberRole.client;
      case 'viewer':
      case 'observer':
        return BoardMemberRole.viewer;
      default:
        return BoardMemberRole.developer;
    }
  }
}

class BoardMemberModel {
  final String id;
  final String boardId;
  final String userId;
  final String displayName;
  final String email;
  final String? avatarUrl;
  final BoardMemberRole role;
  final String roleTitle;
  final DateTime joinedAt;

  const BoardMemberModel({
    required this.id,
    required this.boardId,
    required this.userId,
    required this.displayName,
    required this.email,
    this.avatarUrl,
    this.role = BoardMemberRole.developer,
    this.roleTitle = 'Software Engineer',
    required this.joinedAt,
  });

  BoardMemberModel copyWith({
    String? id,
    String? boardId,
    String? userId,
    String? displayName,
    String? email,
    String? avatarUrl,
    BoardMemberRole? role,
    String? roleTitle,
    DateTime? joinedAt,
  }) {
    return BoardMemberModel(
      id: id ?? this.id,
      boardId: boardId ?? this.boardId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      roleTitle: roleTitle ?? this.roleTitle,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  factory BoardMemberModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>? ?? {};
    return BoardMemberModel(
      id: json['id'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      displayName: profile['display_name'] as String? ?? 'Team Member',
      email: profile['email'] as String? ?? '',
      avatarUrl: profile['avatar_url'] as String?,
      role: BoardMemberRole.fromString(json['role'] as String?),
      roleTitle: profile['role_title'] as String? ?? 'Engineer',
      joinedAt: DateTime.tryParse(json['joined_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
