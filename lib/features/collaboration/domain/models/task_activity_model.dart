class TaskActivityModel {
  final String id;
  final String cardId;
  final String boardId;
  final String actorId;
  final String actorName;
  final String? actorAvatar;
  final String actionType;
  final String description;
  final DateTime createdAt;

  const TaskActivityModel({
    required this.id,
    required this.cardId,
    required this.boardId,
    required this.actorId,
    required this.actorName,
    this.actorAvatar,
    required this.actionType,
    required this.description,
    required this.createdAt,
  });

  factory TaskActivityModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>? ?? {};
    return TaskActivityModel(
      id: json['id'] as String? ?? '',
      cardId: json['card_id'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      actorId: json['actor_id'] as String? ?? '',
      actorName: profile['display_name'] as String? ?? 'Team Member',
      actorAvatar: profile['avatar_url'] as String?,
      actionType: json['action_type'] as String? ?? 'updated',
      description: json['description'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  String get relativeTime {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }
}
