class BoardJoinRequestModel {
  final String id;
  final String boardId;
  final String boardName;
  final String boardKey;
  final String userId;
  final String userDisplayName;
  final String userEmail;
  final String? userAvatarUrl;
  final DateTime requestedAt;

  const BoardJoinRequestModel({
    required this.id,
    required this.boardId,
    required this.boardName,
    required this.boardKey,
    required this.userId,
    required this.userDisplayName,
    required this.userEmail,
    this.userAvatarUrl,
    required this.requestedAt,
  });

  factory BoardJoinRequestModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>? ?? {};
    final board = json['boards'] as Map<String, dynamic>? ?? {};

    return BoardJoinRequestModel(
      id: json['id'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      boardName: board['name'] as String? ?? '',
      boardKey: board['project_key'] as String? ?? 'PRJ',
      userId: json['user_id'] as String? ?? '',
      userDisplayName: profile['display_name'] as String? ?? 'Developer',
      userEmail: profile['email'] as String? ?? '',
      userAvatarUrl: profile['avatar_url'] as String?,
      requestedAt: DateTime.tryParse(json['requested_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
