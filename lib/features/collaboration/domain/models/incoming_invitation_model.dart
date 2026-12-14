import 'board_member_model.dart';

class IncomingInvitationModel {
  final String id;
  final String boardId;
  final String boardName;
  final String boardKey;
  final String inviterName;
  final BoardMemberRole role;
  final DateTime createdAt;

  const IncomingInvitationModel({
    required this.id,
    required this.boardId,
    required this.boardName,
    required this.boardKey,
    required this.inviterName,
    required this.role,
    required this.createdAt,
  });

  factory IncomingInvitationModel.fromJson(Map<String, dynamic> json) {
    final board = json['boards'] as Map<String, dynamic>? ?? {};
    final inviter = json['profiles'] as Map<String, dynamic>? ?? {};

    return IncomingInvitationModel(
      id: json['id'] as String? ?? '',
      boardId: json['board_id'] as String? ?? '',
      boardName: board['name'] as String? ?? 'Project Workspace',
      boardKey: board['project_key'] as String? ?? 'PRJ',
      inviterName: inviter['display_name'] as String? ?? 'Squad Lead',
      role: BoardMemberRole.fromString(json['role'] as String?),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
