import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:seeyourtask/common/utils/app_toast.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/core/state/app_state_provider.dart';
import 'package:seeyourtask/features/projects/domain/models/project_models.dart';
import 'package:seeyourtask/features/working_on/domain/models/task_artifact_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'artifact_image_preview_dialog.dart';

class TaskArtifactsSection extends StatefulWidget {
  final TaskCardModel task;

  const TaskArtifactsSection({
    super.key,
    required this.task,
  });

  @override
  State<TaskArtifactsSection> createState() => _TaskArtifactsSectionState();
}

class _TaskArtifactsSectionState extends State<TaskArtifactsSection> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;
  String? _openingArtifactId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppStateProvider>().loadCardArtifacts(widget.task.id);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TaskArtifactsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task.id != widget.task.id) {
      context.read<AppStateProvider>().loadCardArtifacts(widget.task.id);
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() => _isUploading = true);
      final err = await context.read<AppStateProvider>().uploadCardArtifact(
            task: widget.task,
            fileName: picked.name,
            bytes: bytes,
          );
      if (!mounted) return;
      setState(() => _isUploading = false);

      if (err != null) {
        AppToast.error(context, err);
      } else {
        AppToast.success(context, 'Image artifact attached.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      AppToast.error(context, 'Unable to read selected image.');
    }
  }

  Future<void> _pickAndUploadDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions:
            AppStateProvider.allowedDocumentArtifactExtensions.toList(),
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;

      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) {
        AppToast.error(context, 'Could not read document bytes.');
        return;
      }

      setState(() => _isUploading = true);
      final err = await context.read<AppStateProvider>().uploadCardArtifact(
            task: widget.task,
            fileName: file.name,
            bytes: bytes,
          );
      if (!mounted) return;
      setState(() => _isUploading = false);

      if (err != null) {
        AppToast.error(context, err);
      } else {
        AppToast.success(context, 'Document artifact attached.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      AppToast.error(context, 'Unable to attach selected document.');
    }
  }

  Future<void> _openArtifact(TaskArtifactModel artifact) async {
    if (_openingArtifactId != null) return;
    setState(() => _openingArtifactId = artifact.id);

    final signedUrl =
        await context.read<AppStateProvider>().getArtifactSignedUrl(artifact);
    if (!mounted) return;
    setState(() => _openingArtifactId = null);

    if (signedUrl == null || signedUrl.isEmpty) {
      AppToast.error(context, 'Unable to generate secure download link.');
      return;
    }

    if (artifact.isImage) {
      await ArtifactImagePreviewDialog.show(
        context,
        fileName: artifact.fileName,
        imageUrl: signedUrl,
      );
      return;
    }

    final uri = Uri.tryParse(signedUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        AppToast.error(context, 'No external viewer available for this document.');
      }
    }
  }

  Future<void> _confirmDelete(TaskArtifactModel artifact) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkTealSlate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Remove Artifact?',
          style: TextStyle(color: AppColors.urgentRed, fontSize: 16),
        ),
        content: Text(
          'Permanently delete "${artifact.fileName}" from this task and free storage?',
          style: const TextStyle(color: AppColors.mutedSilver, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.mutedSilver)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.urgentRed),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.offWhite, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final err = await context
        .read<AppStateProvider>()
        .deleteCardArtifact(widget.task, artifact);
    if (!mounted) return;
    if (err != null) {
      AppToast.error(context, err);
    } else {
      AppToast.info(context, 'Artifact deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateProvider>();
    final artifacts = state.getCardArtifacts(widget.task.id);
    final canUpload = state.canUploadArtifact(widget.task) &&
        artifacts.length < AppStateProvider.maxArtifactsPerTask;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'ARTIFACTS (${artifacts.length}/${AppStateProvider.maxArtifactsPerTask})',
              style: const TextStyle(
                color: AppColors.mutedSilver,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Text(
                'Max 3 MB',
                style: TextStyle(color: AppColors.mutedSilver, fontSize: 10),
              ),
            ),
          ],
        ),
        if (canUpload) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploading ? null : _pickAndUploadImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 15),
                  label: const Text('Add Image', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.softAqua,
                    side: BorderSide(color: AppColors.electricTeal.withAlpha(110)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploading ? null : _pickAndUploadDocument,
                  icon: const Icon(Icons.attach_file_rounded, size: 15),
                  label: const Text('Add Document', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.electricTeal,
                    side: BorderSide(color: AppColors.electricTeal.withAlpha(110)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (_isUploading) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(
            color: AppColors.electricTeal,
            backgroundColor: AppColors.deepMidnight,
          ),
        ],
        const SizedBox(height: 10),
        if (artifacts.isEmpty)
          const Text(
            'No images or documents attached to this task yet.',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          )
        else
          ...artifacts.map((artifact) {
            final canDelete = state.canDeleteArtifact(widget.task, artifact);
            final isOpening = _openingArtifactId == artifact.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.deepMidnight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: (artifact.isImage
                              ? AppColors.electricTeal
                              : AppColors.softAqua)
                          .withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      artifact.isImage
                          ? Icons.image_outlined
                          : Icons.description_outlined,
                      size: 16,
                      color: artifact.isImage
                          ? AppColors.electricTeal
                          : AppColors.softAqua,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () => _openArtifact(artifact),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            artifact.fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.offWhite,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${artifact.formattedSize} • ${artifact.uploaderName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.mutedSilver,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isOpening)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.electricTeal,
                        ),
                      ),
                    )
                  else
                    IconButton(
                      onPressed: () => _openArtifact(artifact),
                      icon: Icon(
                        artifact.isImage
                            ? Icons.visibility_outlined
                            : Icons.open_in_new_rounded,
                        size: 17,
                        color: AppColors.softAqua,
                      ),
                      tooltip: artifact.isImage ? 'Preview Image' : 'Open Document',
                      visualDensity: VisualDensity.compact,
                    ),
                  if (canDelete)
                    IconButton(
                      onPressed: () => _confirmDelete(artifact),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 17,
                        color: AppColors.urgentRed,
                      ),
                      tooltip: 'Delete Artifact',
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
