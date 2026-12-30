import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';

/// Dado de combate marfim idêntico nas 5 faixas (`D1`–`D5`, RF-UI-03).
///
/// Mantém acabamento limpo **pouco 3D** (face marfim `#F6EFE2` + base inferior
/// `#D8CCB8` + contorno `#100C18`), exibe pontos clássicos para `valueB` de
/// `1` a `6` e numeral em `Space Grotesk Bold` para valores acima de `6`, com
/// micro-animação tátil de `220ms` ao atualizar `valueB`.
class FieldDieWidget extends StatefulWidget {
  final int valueB;
  final double size;
  final VoidCallback? onTap;
  final bool isCenterLane;

  const FieldDieWidget({
    super.key,
    required this.valueB,
    required this.size,
    this.onTap,
    this.isCenterLane = false,
  });

  @override
  State<FieldDieWidget> createState() => _FieldDieWidgetState();
}

class _FieldDieWidgetState extends State<FieldDieWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rollController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void didUpdateWidget(covariant FieldDieWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valueB != widget.valueB && shouldAnimateAmbient(context)) {
      _rollController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _rollController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
    widget.onTap?.call();
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dim = widget.size;
    final bevelDepth = (dim * 0.13).clamp(2.5, 6.0);
    final showPips = widget.valueB >= 1 && widget.valueB <= 6;

    final dieBody = SizedBox(
      width: dim,
      height: dim,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _FieldDiePainter(
                valueB: widget.valueB,
                showPips: showPips,
                bevelDepth: bevelDepth,
              ),
            ),
          ),
          if (!showPips)
            Positioned(
              left: dim * 0.14,
              right: dim * 0.14,
              top: dim * 0.08,
              bottom: bevelDepth + (dim * 0.08),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${widget.valueB}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: dim * 0.46,
                      fontWeight: FontWeight.w700,
                      color: FieldColors.diePip,
                      height: 1.0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final animatedDie = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _rollController,
        child: dieBody,
        builder: (context, child) {
          final t = _rollController.value;
          final bounceScale =
              (1.0 + math.sin(t * math.pi) * 0.14) * (_isPressed ? 0.94 : 1.0);
          final tiltAngle = math.sin(t * math.pi * 2) * 0.14 * (1.0 - t);

          return Transform.rotate(
            angle: tiltAngle,
            child: Transform.scale(
              scale: bounceScale,
              child: child,
            ),
          );
        },
      ),
    );

    final interactiveDie = widget.onTap == null
        ? animatedDie
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _handleTapDown,
              onTapUp: _handleTapUp,
              onTapCancel: _handleTapCancel,
              child: animatedDie,
            ),
          );

    return Semantics(
      label: 'Dado valor ${widget.valueB}',
      button: widget.onTap != null,
      child: interactiveDie,
    );
  }
}

/// Pinta o corpo marfim pouco 3D (`#F6EFE2` + base `#D8CCB8` + contorno
/// `#100C18`) e os pips clássicos (`1` a `6`) do [FieldDieWidget].
class _FieldDiePainter extends CustomPainter {
  static const Map<int, List<Offset>> _pipLayouts = {
    1: [Offset(0.50, 0.50)],
    2: [Offset(0.28, 0.28), Offset(0.72, 0.72)],
    3: [Offset(0.26, 0.26), Offset(0.50, 0.50), Offset(0.74, 0.74)],
    4: [
      Offset(0.28, 0.28),
      Offset(0.72, 0.28),
      Offset(0.28, 0.72),
      Offset(0.72, 0.72),
    ],
    5: [
      Offset(0.27, 0.27),
      Offset(0.73, 0.27),
      Offset(0.50, 0.50),
      Offset(0.27, 0.73),
      Offset(0.73, 0.73),
    ],
    6: [
      Offset(0.28, 0.23),
      Offset(0.72, 0.23),
      Offset(0.28, 0.50),
      Offset(0.72, 0.50),
      Offset(0.28, 0.77),
      Offset(0.72, 0.77),
    ],
  };

  final int valueB;
  final bool showPips;
  final double bevelDepth;

  final Paint _shadowPaint = Paint()
    ..color = FieldColors.contactShadow
    ..style = PaintingStyle.fill;
  final Paint _bevelPaint = Paint()
    ..color = FieldColors.dieBevel
    ..style = PaintingStyle.fill;
  final Paint _facePaint = Paint()
    ..color = FieldColors.dieIvory
    ..style = PaintingStyle.fill;
  final Paint _sheenPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _outlinePaint = Paint()
    ..color = FieldColors.inkOutline
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  final Paint _pipPaint = Paint()
    ..color = FieldColors.diePip
    ..style = PaintingStyle.fill;

  _FieldDiePainter({
    required this.valueB,
    required this.showPips,
    required this.bevelDepth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final strokeWidth = (size.shortestSide * 0.052).clamp(1.6, 2.4);
    final halfStroke = strokeWidth * 0.5;
    final cornerRadius = Radius.circular(size.shortestSide * 0.24);

    // Sombra de contato curta logo abaixo do dado.
    final shadowRect = Rect.fromLTWH(
      halfStroke,
      halfStroke + 2.0,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, cornerRadius),
      _shadowPaint,
    );

    // Base inferior 3D sutil (#D8CCB8) com contorno #100C18.
    final bodyRect = Rect.fromLTWH(
      halfStroke,
      halfStroke,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final bodyRRect = RRect.fromRectAndRadius(bodyRect, cornerRadius);
    canvas.drawRRect(bodyRRect, _bevelPaint);

    // Face superior marfim (#F6EFE2) deslocada acima da base 3D.
    final faceHeight = math.max(8.0, bodyRect.height - bevelDepth);
    final faceRect = Rect.fromLTWH(
      bodyRect.left,
      bodyRect.top,
      bodyRect.width,
      faceHeight,
    );
    final faceRRect = RRect.fromRectAndRadius(faceRect, cornerRadius);
    canvas.drawRRect(faceRRect, _facePaint);

    // Filete sutil de brilho na borda superior da face marfim.
    final sheenInset = cornerRadius.x * 0.65;
    _sheenPaint.strokeWidth = (strokeWidth * 0.6).clamp(1.0, 1.5);
    canvas.drawLine(
      Offset(faceRect.left + sheenInset, faceRect.top + strokeWidth),
      Offset(faceRect.right - sheenInset, faceRect.top + strokeWidth),
      _sheenPaint,
    );

    // Contornos externos e divisória da face superior.
    _outlinePaint.strokeWidth = strokeWidth;
    canvas.drawRRect(faceRRect, _outlinePaint);
    canvas.drawRRect(bodyRRect, _outlinePaint);

    if (!showPips) return;

    final pips = _pipLayouts[valueB];
    if (pips == null) return;

    final pipBase = math.min(faceRect.width, faceRect.height);
    final pipRadius = (valueB == 1 ? pipBase * 0.125 : pipBase * 0.102)
        .clamp(1.9, 6.8);

    for (final normalized in pips) {
      final cx = faceRect.left + faceRect.width * normalized.dx;
      final cy = faceRect.top + faceRect.height * normalized.dy;
      canvas.drawCircle(Offset(cx, cy), pipRadius, _pipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldDiePainter oldDelegate) {
    return oldDelegate.valueB != valueB ||
        oldDelegate.showPips != showPips ||
        oldDelegate.bevelDepth != bevelDepth;
  }
}
