import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Fundo estrelado estilo Van Gogh com vinheta suave e pontos estelares
/// cintilantes ao fundo da Home (anéis orbitais agora ficam acoplados ao
/// centro exato da arte do modo em `HomeHeroStageComponent`).
class StarrySkyBackdrop extends StatefulWidget {
  final AppModeStyle style;

  const StarrySkyBackdrop({
    super.key,
    required this.style,
  });

  @override
  State<StarrySkyBackdrop> createState() => _StarrySkyBackdropState();
}

class _StarrySkyBackdropState extends State<StarrySkyBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleController;

  @override
  void initState() {
    super.initState();
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _twinkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF160F2E)),
        Image(
          image: AppServices.instance.imageCachePolicy.resizedAssetProvider(
            'assets/images/purple_vangogh_bg.jpg',
            logicalWidth: viewportWidth > 0 ? viewportWidth : 915.0,
            devicePixelRatio: dpr,
          ),
          fit: BoxFit.cover,
          alignment: Alignment.center,
          filterQuality: FilterQuality.medium,
        ),
        // Vinheta sutil para garantir contraste do texto sobre a pintura
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0x55120C1F),
                Color(0x18120C1F),
                Color(0x33120C1F),
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: CustomPaint(
            painter: _StarrySkyDotsPainter(
              style: widget.style,
              progress: _twinkleController,
            ),
          ),
        ),
      ],
    );
  }
}

class _StarrySkyDotsPainter extends CustomPainter {
  final AppModeStyle style;
  final Animation<double> progress;
  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;

  _StarrySkyDotsPainter({
    required this.style,
    required this.progress,
  }) : super(repaint: progress);

  static const double _designWidth = 915.0;
  static const double _designHeight = 412.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final sr = math.min(sx, sy);
    final angle = progress.value * 2 * math.pi;

    //? Pontos luminosos sutis espalhados no céu (Sky/StarDot1..3)
    _drawStarDot(
      canvas: canvas,
      center: Offset(471 * sx, 79 * sy),
      radius: 3.0 * sr,
      color: const Color(0xFFFFE169),
      phase: angle * 2,
    );
    _drawStarDot(
      canvas: canvas,
      center: Offset(764.5 * sx, 58.5 * sy),
      radius: 2.6 * sr,
      color: style.iconAccent,
      phase: angle * 2 + 1.8,
    );
    _drawStarDot(
      canvas: canvas,
      center: Offset(394.5 * sx, 106.5 * sy),
      radius: 2.5 * sr,
      color: const Color(0xFFFFF6E3),
      phase: angle * 2 + 3.4,
    );
    _drawStarDot(
      canvas: canvas,
      center: Offset(536 * sx, 138 * sy),
      radius: 2.0 * sr,
      color: const Color(0xFFFFFFFF),
      phase: angle * 2 + 4.9,
    );
  }

  void _drawStarDot({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required Color color,
    required double phase,
  }) {
    final wave = 0.5 + 0.5 * math.sin(phase);
    _dotPaint.color = color.withValues(alpha: 0.45 + 0.40 * wave);
    canvas.drawCircle(
      center,
      radius * (0.85 + 0.25 * wave),
      _dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StarrySkyDotsPainter oldDelegate) {
    return oldDelegate.style != style;
  }
}
