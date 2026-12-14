import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';

/// Interactive round-frame avatar cropper returning compressed PNG bytes (<= 1 MB).
class AvatarCropDialog extends StatefulWidget {
  final Uint8List imageBytes;

  const AvatarCropDialog({
    super.key,
    required this.imageBytes,
  });

  static Future<Uint8List?> show(
    BuildContext context, {
    required Uint8List imageBytes,
  }) {
    return showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AvatarCropDialog(imageBytes: imageBytes),
    );
  }

  @override
  State<AvatarCropDialog> createState() => _AvatarCropDialogState();
}

class _AvatarCropDialogState extends State<AvatarCropDialog> {
  static const double _cropSize = 270;
  static const int _maxAvatarBytes = 1048576;

  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformController = TransformationController();

  double _renderWidth = _cropSize;
  double _renderHeight = _cropSize;
  double _zoom = 1.0;
  bool _isReady = false;
  bool _isExporting = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _prepareImage();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _prepareImage() async {
    try {
      final image = await decodeImageFromList(widget.imageBytes);
      final w = image.width.toDouble();
      final h = image.height.toDouble();
      image.dispose();

      final coverScale = math.max(_cropSize / w, _cropSize / h);
      final renderW = w * coverScale;
      final renderH = h * coverScale;

      if (!mounted) return;
      setState(() {
        _renderWidth = renderW;
        _renderHeight = renderH;
        _resetCropTransform(renderW, renderH);
        _isReady = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = 'Unable to decode selected image.');
    }
  }

  void _resetCropTransform([double? width, double? height]) {
    final w = width ?? _renderWidth;
    final h = height ?? _renderHeight;
    final dx = (w - _cropSize) / 2;
    final dy = (h - _cropSize) / 2;
    _zoom = 1.0;
    _transformController.value = Matrix4.translationValues(-dx, -dy, 0.0);
  }

  void _applyZoomSlider(double nextZoom) {
    final prevZoom = _zoom <= 0 ? 1.0 : _zoom;
    final factor = nextZoom / prevZoom;
    const center = _cropSize / 2;

    final updated = Matrix4.translationValues(center, center, 0.0)
      ..multiply(Matrix4.diagonal3Values(factor, factor, 1.0))
      ..multiply(Matrix4.translationValues(-center, -center, 0.0))
      ..multiply(_transformController.value);

    // Keep translation clamped inside crop bounds so edges never show gaps.
    final scaledW = _renderWidth * nextZoom;
    final scaledH = _renderHeight * nextZoom;
    final currentTx = updated.storage[12];
    final currentTy = updated.storage[13];
    updated.storage[12] = currentTx.clamp(_cropSize - scaledW, 0.0);
    updated.storage[13] = currentTy.clamp(_cropSize - scaledH, 0.0);

    setState(() {
      _zoom = nextZoom;
      _transformController.value = updated;
    });
  }

  Future<Uint8List?> _captureCroppedPng(double pixelRatio) async {
    final boundary = _cropBoundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final captured = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await captured.toByteData(format: ui.ImageByteFormat.png);
    captured.dispose();
    return byteData?.buffer.asUint8List();
  }

  Future<void> _confirmCrop() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      var pngBytes = await _captureCroppedPng(384.0 / _cropSize);
      if (pngBytes != null && pngBytes.lengthInBytes > _maxAvatarBytes) {
        pngBytes = await _captureCroppedPng(256.0 / _cropSize);
      }
      if (!mounted) return;
      Navigator.of(context).pop(pngBytes);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.darkTealSlate,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titlePadding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      contentPadding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
      title: const Row(
        children: [
          Icon(Icons.crop_rounded, color: AppColors.electricTeal, size: 20),
          SizedBox(width: 8),
          Text(
            'Crop Profile Picture',
            style: TextStyle(
              color: AppColors.offWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Drag or pinch to position your face inside the circle.',
            style: TextStyle(color: AppColors.mutedSilver, fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (_loadError != null)
            SizedBox(
              height: _cropSize,
              child: Center(
                child: Text(
                  _loadError!,
                  style: const TextStyle(color: AppColors.urgentRed, fontSize: 13),
                ),
              ),
            )
          else if (!_isReady)
            const SizedBox(
              height: _cropSize,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.electricTeal),
              ),
            )
          else
            SizedBox(
              width: _cropSize,
              height: _cropSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRect(
                    child: RepaintBoundary(
                      key: _cropBoundaryKey,
                      child: ColoredBox(
                        color: AppColors.deepMidnight,
                        child: InteractiveViewer(
                          transformationController: _transformController,
                          constrained: false,
                          minScale: 1.0,
                          maxScale: 4.0,
                          boundaryMargin: EdgeInsets.zero,
                          onInteractionEnd: (_) {
                            if (!mounted) return;
                            setState(() {
                              _zoom = _transformController.value
                                  .getMaxScaleOnAxis()
                                  .clamp(1.0, 4.0);
                            });
                          },
                          child: SizedBox(
                            width: _renderWidth,
                            height: _renderHeight,
                            child: Image.memory(
                              widget.imageBytes,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const IgnorePointer(
                    child: CustomPaint(
                      painter: _CircleMaskOverlayPainter(),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.zoom_out_rounded, color: AppColors.mutedSilver, size: 18),
              Expanded(
                child: Slider(
                  value: _zoom,
                  min: 1.0,
                  max: 4.0,
                  activeColor: AppColors.electricTeal,
                  inactiveColor: AppColors.cardBorder,
                  onChanged: _isReady ? _applyZoomSlider : null,
                ),
              ),
              const Icon(Icons.zoom_in_rounded, color: AppColors.mutedSilver, size: 18),
              IconButton(
                onPressed: _isReady
                    ? () => setState(() => _resetCropTransform())
                    : null,
                icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.softAqua),
                tooltip: 'Reset crop',
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isExporting ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.mutedSilver),
          ),
        ),
        ElevatedButton(
          onPressed: (_isReady && !_isExporting) ? _confirmCrop : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricTeal,
            foregroundColor: AppColors.deepMidnight,
          ),
          child: _isExporting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepMidnight,
                  ),
                )
              : const Text(
                  'Apply Crop',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }
}

class _CircleMaskOverlayPainter extends CustomPainter {
  const _CircleMaskOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    final overlayPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(
      overlayPath,
      Paint()..color = AppColors.deepMidnight.withAlpha(175),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.electricTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
