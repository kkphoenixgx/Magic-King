import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';

/// Sobreposição vetorial reutilizável dos brilhos de bolha do estilo
/// *Starry Bubble Glass* (gota inclinada no topo direito + arcos nos cantos
/// inferiores) com cintilação líquida suave contínua.
class BubbleHighlightsOverlay extends StatefulWidget {
  final double strokeWidth;
  final double inset;
  final double cornerSpan;
  final Size pillSize;
  final bool animate;
  final double opacity;

  const BubbleHighlightsOverlay({
    super.key,
    this.strokeWidth = 1.5,
    this.inset = 4.5,
    this.cornerSpan = 9.0,
    this.pillSize = const Size(8.5, 4.5),
    this.animate = true,
    this.opacity = 1.0,
  });

  @override
  State<BubbleHighlightsOverlay> createState() =>
      _BubbleHighlightsOverlayState();
}

class _BubbleHighlightsOverlayState extends State<BubbleHighlightsOverlay>
    with SingleTickerProviderStateMixin {
  AnimationController? _gleamController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant BubbleHighlightsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final shouldRun = widget.animate && shouldAnimateAmbient(context);
    if (shouldRun) {
      final controller = _gleamController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3800),
      );
      if (!controller.isAnimating) {
        controller.repeat();
      }
    } else {
      _gleamController?.stop();
    }
  }

  @override
  void dispose() {
    _gleamController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _BubbleHighlightsPainter(
            strokeWidth: widget.strokeWidth,
            inset: widget.inset,
            cornerSpan: widget.cornerSpan,
            pillSize: widget.pillSize,
            opacity: widget.opacity,
            progress: _gleamController,
          ),
        ),
      ),
    );
  }
}

class _BubbleHighlightsPainter extends CustomPainter {
  final double strokeWidth;
  final double inset;
  final double cornerSpan;
  final Size pillSize;
  final double opacity;
  final Animation<double>? progress;

  final Paint _pillPaint = Paint();
  final Paint _arcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Path _leftArc = Path();
  final Path _rightArc = Path();
  Size? _cachedArcSize;
  double? _cachedInset;
  double? _cachedCornerSpan;

  _BubbleHighlightsPainter({
    required this.strokeWidth,
    required this.inset,
    required this.cornerSpan,
    required this.pillSize,
    required this.opacity,
    required this.progress,
  }) : super(repaint: progress);

  void _ensureArcPaths(Size size) {
    if (_cachedArcSize == size &&
        _cachedInset == inset &&
        _cachedCornerSpan == cornerSpan) {
      return;
    }
    _cachedArcSize = size;
    _cachedInset = inset;
    _cachedCornerSpan = cornerSpan;

    final arcHeight = cornerSpan * 0.78;
    final bottomY = size.height - inset;

    _leftArc
      ..reset()
      ..moveTo(inset, bottomY - arcHeight)
      ..cubicTo(
        inset,
        bottomY - (arcHeight * 0.25),
        inset + (cornerSpan * 0.35),
        bottomY,
        inset + cornerSpan,
        bottomY,
      );

    final rightX = size.width - inset;
    _rightArc
      ..reset()
      ..moveTo(rightX - cornerSpan, bottomY)
      ..cubicTo(
        rightX - (cornerSpan * 0.35),
        bottomY,
        rightX,
        bottomY - (arcHeight * 0.25),
        rightX,
        bottomY - arcHeight,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || opacity <= 0.0) return;

    final clampedOpacity = opacity.clamp(0.0, 1.0);
    final phase = (progress?.value ?? 0.0) * 2 * math.pi;
    final glint = 0.5 + 0.5 * math.sin(phase);
    final pillAlpha = (0.72 + (0.22 * glint)) * clampedOpacity;
    final pillScale = 0.94 + (0.10 * glint);
    final arcAlpha =
        (0.64 + (0.20 * (0.5 + 0.5 * math.cos(phase)))) * clampedOpacity;

    if (pillSize.width > 0 && pillSize.height > 0) {
      canvas.save();
      canvas.translate(
        size.width - inset - (pillSize.width * 0.9),
        inset + (pillSize.height * 0.65),
      );
      canvas.rotate((28 + math.sin(phase) * 2.5) * math.pi / 180);
      _pillPaint.color = Colors.white.withValues(alpha: pillAlpha);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: pillSize.width * pillScale,
          height: pillSize.height * pillScale,
        ),
        _pillPaint,
      );
      canvas.restore();
    }

    _ensureArcPaths(size);
    _arcPaint
      ..color = Colors.white.withValues(alpha: arcAlpha)
      ..strokeWidth = strokeWidth;

    canvas.drawPath(_leftArc, _arcPaint);
    canvas.drawPath(_rightArc, _arcPaint);
  }

  @override
  bool shouldRepaint(covariant _BubbleHighlightsPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.inset != inset ||
        oldDelegate.cornerSpan != cornerSpan ||
        oldDelegate.pillSize != pillSize ||
        oldDelegate.opacity != opacity ||
        oldDelegate.progress != progress;
  }
}
