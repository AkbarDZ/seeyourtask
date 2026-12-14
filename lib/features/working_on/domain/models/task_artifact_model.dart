/// Represents an image or document attachment belonging to a task card.
class TaskArtifactModel {
  final String id;
  final String cardId;
  final String boardId;
  final String? uploadedBy;
  final String uploaderName;
  final String fileName;
  final String filePath;
  final String fileType; // 'image' | 'document'
  final String mimeType;
  final int fileSizeBytes;
  final DateTime createdAt;

  const TaskArtifactModel({
    required this.id,
    required this.cardId,
    required this.boardId,
    this.uploadedBy,
    this.uploaderName = 'Team Member',
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.mimeType,
    required this.fileSizeBytes,
    required this.createdAt,
  });

  bool get isImage => fileType.toLowerCase() == 'image';

  String get fileExtension {
    final idx = fileName.lastIndexOf('.');
    if (idx == -1 || idx == fileName.length - 1) return '';
    return fileName.substring(idx + 1).toLowerCase();
  }

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  factory TaskArtifactModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return TaskArtifactModel(
      id: json['id']?.toString() ?? '',
      cardId: json['card_id']?.toString() ?? '',
      boardId: json['board_id']?.toString() ?? '',
      uploadedBy: json['uploaded_by']?.toString(),
      uploaderName: (profile?['display_name'] as String?)?.trim().isNotEmpty == true
          ? (profile!['display_name'] as String).trim()
          : 'Team Member',
      fileName: json['file_name']?.toString() ?? 'Attachment',
      filePath: json['file_path']?.toString() ?? '',
      fileType: json['file_type']?.toString() ?? 'document',
      mimeType: json['mime_type']?.toString() ?? 'application/octet-stream',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
