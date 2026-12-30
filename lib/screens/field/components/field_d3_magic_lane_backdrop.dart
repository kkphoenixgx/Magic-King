import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/models/field_lane_zone_effect.dart';

/// Fundo de glassmorphism azul mágico padrão da 3ª faixa do tabuleiro (`D3`,
/// RF-UI-02).
///
/// Delega ao [FieldLaneZoneBackdrop] com efeito [FieldLaneZoneEffect.magicBlue]
/// por padrão (ou qualquer [FieldLaneZoneEffect] ativo), nunca exibindo rótulos
/// de texto flutuantes sobre a faixa.
class FieldD3MagicLaneBackdrop extends StatelessWidget {
  final FieldLaneZoneEffect effect;
  final double borderRadius;
  final double blurSigma;
  final Widget? child;

  const FieldD3MagicLaneBackdrop({
    super.key,
    this.effect = FieldLaneZoneEffect.magicBlue,
    this.borderRadius = 12.0,
    this.blurSigma = 6.5,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return FieldLaneZoneBackdrop(
      effect: effect,
      borderRadius: borderRadius,
      blurSigma: blurSigma,
      child: child,
    );
  }
}

/// Superfície de zona elemental/mágica translúcida aplicável a qualquer uma das
/// 5 faixas (`D1`–`D5`) conforme efeitos de cartas (`sombras`, `iluminado`,
/// `molhado`, `pegando fogo`, `azul mágico`, `congelado`, `natureza`).
///
/// Preserva o acabamento cristalino de vidro da faixa central (sem rótulo de
/// texto e sem alocações por frame no `paint()`).
class FieldLaneZoneBackdrop extends StatefulWidget {
  final FieldLaneZoneEffect effect;
  final double borderRadius;
  final double blurSigma;
  final Widget? child;

  const FieldLaneZoneBackdrop({
    super.key,
    required this.effect,
    this.borderRadius = 12.0,
    this.blurSigma = 6.5,
    this.child,
  });

  @override
  State<FieldLaneZoneBackdrop> createState() => _FieldLaneZoneBackdropState();
}

class _FieldLaneZoneBackdropState extends State<FieldLaneZoneBackdrop>
    with SingleTickerProviderStateMixin {
  AnimationController? _localController;
  Animation<double>? _effectiveAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbientAnimation();
  }

  void _syncAmbientAnimation() {
    final animate = shouldAnimateAmbient(context);
    if (!animate) {
      _localController?.stop();
      _effectiveAnimation = null;
      return;
    }

    final sharedClock = AmbientClockScope.maybeOf(context);
    if (sharedClock != null) {
      _localController?.stop();
      _effectiveAnimation = sharedClock;
      return;
    }

    final controller = _localController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    if (!controller.isAnimating) {
      controller.repeat();
    }
    _effectiveAnimation = controller;
  }

  @override
  void dispose() {
    _localController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.effect == FieldLaneZoneEffect.none) {
      return widget.child ?? const SizedBox.shrink();
    }

    final metrics = FieldMetrics.maybeOf(context);
    final scale = metrics?.scaleMin ?? 1.0;
    final palette = FieldLaneZonePalette.forEffect(widget.effect);

    final resolvedRadius = BorderRadius.circular(widget.borderRadius * scale);
    final borderStroke = (1.8 * scale).clamp(1.2, 2.8);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: resolvedRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: widget.blurSigma,
            sigmaY: widget.blurSigma,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.gradientStart.withValues(alpha: palette.fillAlphaStart),
                  palette.gradientMid.withValues(alpha: palette.fillAlphaMid),
                  palette.gradientEnd.withValues(alpha: palette.fillAlphaEnd),
                ],
              ),
              borderRadius: resolvedRadius,
              border: Border.all(
                color: palette.borderColor.withValues(alpha: palette.borderAlpha),
                width: borderStroke,
              ),
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _LaneZoneOverlayPainter(
                        effect: widget.effect,
                        palette: palette,
                        animation: _effectiveAnimation,
                        scale: scale,
                      ),
                    ),
                  ),
                ),
                if (widget.child != null) widget.child!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Desenha os detalhes cristalinos e temáticos da zona de faixa (reflexo
/// diagonal, 4 cantoneiras, onda interna e partículas por elemento — estrelas,
/// brasas, gotículas, névoa de sombras ou raios solares), reutilizando `Paint`
/// e `Path` para zero alocação por frame.
class _LaneZoneOverlayPainter extends CustomPainter {
  static const List<_SparkleSpec> _sparkles = [
    _SparkleSpec(nx: 0.08, ny: 0.28, baseRadius: 4.8, phaseOffset: 0.0),
    _SparkleSpec(nx: 0.12, ny: 0.74, baseRadius: 3.1, phaseOffset: 1.6),
    _SparkleSpec(nx: 0.34, ny: 0.25, baseRadius: 3.6, phaseOffset: 3.1),
    _SparkleSpec(nx: 0.48, ny: 0.76, baseRadius: 4.3, phaseOffset: 4.7),
  ];

  final FieldLaneZoneEffect effect;
  final FieldLaneZonePalette palette;
  final Animation<double>? animation;
  final double scale;

  final Paint _reflectionPaint = Paint()..style = PaintingStyle.fill;
  final Paint _cornerPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _wavePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Paint _starPaint = Paint()..style = PaintingStyle.fill;

  final Path _reflectionPath = Path();
  final Path _cornerPath = Path();
  final Path _wavePath = Path();
  final Path _secondaryWavePath = Path();
  final Path _starPath = Path();

  Size? _cachedSize;
  double? _cachedScale;

  _LaneZoneOverlayPainter({
    required this.effect,
    required this.palette,
    required this.animation,
    required this.scale,
  }) : super(repaint: animation);

  void _ensureGeometry(Size size) {
    if (_cachedSize == size && _cachedScale == scale) return;
    _cachedSize = size;
    _cachedScale = scale;

    final w = size.width;
    final h = size.height;

    // 1. Reflexos diagonais cristalinos sutis.
    _reflectionPath.reset();
    final slant = h * 0.55;
    _addDiagonalBand(_reflectionPath, w * 0.08, w * 0.17, h, slant);
    _addDiagonalBand(_reflectionPath, w * 0.22, w * 0.26, h, slant);
    _addDiagonalBand(_reflectionPath, w * 0.54, w * 0.62, h, slant);

    // 2. Cantoneiras/filigranas nos 4 cantos.
    _cornerPath.reset();
    final inset = (7.0 * scale).clamp(4.0, 12.0);
    final arm = math.min(14.0 * scale, math.min(w, h) * 0.22);

    _cornerPath
      ..moveTo(inset, inset + arm)
      ..lineTo(inset, inset)
      ..lineTo(inset + arm, inset)
      ..moveTo(w - inset - arm, inset)
      ..lineTo(w - inset, inset)
      ..lineTo(w - inset, inset + arm)
      ..moveTo(inset, h - inset - arm)
      ..lineTo(inset, h - inset)
      ..lineTo(inset + arm, h - inset)
      ..moveTo(w - inset - arm, h - inset)
      ..lineTo(w - inset, h - inset)
      ..lineTo(w - inset, h - inset - arm);

    // 3. Onda arcana / líquida / térmica horizontal central.
    _wavePath.reset();
    _secondaryWavePath.reset();
    final startX = inset + arm * 0.5;
    final endX = w - inset - arm * 0.5;
    if (endX > startX) {
      final midY = h * 0.5;
      final amp = (h * 0.075).clamp(2.0, 7.0);
      const segments = 24;
      final span = endX - startX;
      for (var i = 0; i <= segments; i++) {
        final t = i / segments;
        final x = startX + span * t;
        final y = midY - math.sin(t * 2 * math.pi) * amp;
        final y2 = midY + math.cos(t * 3 * math.pi) * (amp * 0.72);
        if (i == 0) {
          _wavePath.moveTo(x, y);
          _secondaryWavePath.moveTo(x, y2);
        } else {
          _wavePath.lineTo(x, y);
          _secondaryWavePath.lineTo(x, y2);
        }
      }
    }
  }

  void _addDiagonalBand(
    Path path,
    double startX,
    double endX,
    double height,
    double slant,
  ) {
    path
      ..moveTo(startX, height)
      ..lineTo(startX + slant, 0)
      ..lineTo(endX + slant, 0)
      ..lineTo(endX, height)
      ..close();
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double outerRadius,
    Color color,
    double alpha,
  ) {
    final inner = outerRadius * 0.28;
    _starPath
      ..reset()
      ..moveTo(center.dx, center.dy - outerRadius)
      ..quadraticBezierTo(
        center.dx + inner * 0.55,
        center.dy - inner * 0.55,
        center.dx + outerRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner * 0.55,
        center.dy + inner * 0.55,
        center.dx,
        center.dy + outerRadius,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.55,
        center.dy + inner * 0.55,
        center.dx - outerRadius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.55,
        center.dy - inner * 0.55,
        center.dx,
        center.dy - outerRadius,
      )
      ..close();

    _starPaint.color = color.withValues(alpha: alpha);
    canvas.drawPath(_starPath, _starPaint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    _ensureGeometry(size);

    // Reflexo diagonal cristalino.
    _reflectionPaint.color = palette.reflectionColor.withValues(
      alpha: palette.reflectionAlpha,
    );
    canvas.drawPath(_reflectionPath, _reflectionPaint);

    // Onda central (dupla para molhado/fogo/sombras).
    _wavePaint
      ..color = palette.waveColor.withValues(alpha: palette.waveAlpha)
      ..strokeWidth = (1.1 * scale).clamp(0.8, 1.8);
    canvas.drawPath(_wavePath, _wavePaint);

    if (effect == FieldLaneZoneEffect.wet ||
        effect == FieldLaneZoneEffect.burning ||
        effect == FieldLaneZoneEffect.shadow) {
      _wavePaint
        ..color = palette.secondaryParticleColor.withValues(
          alpha: palette.waveAlpha * 0.65,
        )
        ..strokeWidth = (0.9 * scale).clamp(0.7, 1.5);
      canvas.drawPath(_secondaryWavePath, _wavePaint);
    }

    // Cantoneiras nos 4 cantos.
    _cornerPaint
      ..color = palette.cornerColor.withValues(alpha: palette.cornerAlpha)
      ..strokeWidth = (1.5 * scale).clamp(1.0, 2.2);
    canvas.drawPath(_cornerPath, _cornerPaint);

    // Partículas temáticas sutis (4 pontos).
    final animValue = animation?.value ?? 0.0;
    final basePhase = animValue * 2 * math.pi;
    for (final spec in _sparkles) {
      final twinkle = 0.5 + 0.5 * math.sin(basePhase + spec.phaseOffset);
      final alpha = (0.48 + (0.44 * twinkle)).clamp(0.0, 1.0);
      final radius =
          (spec.baseRadius * scale).clamp(2.2, 7.5) * (0.86 + 0.24 * twinkle);

      switch (effect) {
        case FieldLaneZoneEffect.burning:
          // Brasas subindo sutilmente no calor.
          final rise = ((animValue + spec.phaseOffset / 6.28) % 1.0);
          final cx = size.width * spec.nx + math.sin(basePhase + spec.phaseOffset) * 3.0 * scale;
          final cy = size.height * (0.85 - rise * 0.68);
          _starPaint.color = palette.secondaryParticleColor.withValues(
            alpha: (1.0 - rise) * 0.55,
          );
          canvas.drawCircle(Offset(cx, cy), radius * 0.85, _starPaint);
          _starPaint.color = palette.particleColor.withValues(
            alpha: (1.0 - rise) * 0.88,
          );
          canvas.drawCircle(Offset(cx, cy), radius * 0.42, _starPaint);
        case FieldLaneZoneEffect.wet:
          // Gotículas aquáticas com micro-brilho.
          final cx = size.width * spec.nx;
          final cy = size.height * spec.ny + math.sin(basePhase + spec.phaseOffset) * 2.0 * scale;
          _starPaint.color = palette.secondaryParticleColor.withValues(
            alpha: alpha * 0.45,
          );
          canvas.drawCircle(Offset(cx, cy), radius * 0.72, _starPaint);
          _starPaint.color = palette.particleColor.withValues(alpha: alpha * 0.9);
          canvas.drawCircle(
            Offset(cx - radius * 0.18, cy - radius * 0.18),
            radius * 0.26,
            _starPaint,
          );
        case FieldLaneZoneEffect.shadow:
          // Névoa escura + centelhas eclipsadas.
          final cx = size.width * spec.nx;
          final cy = size.height * spec.ny;
          _starPaint.color = palette.secondaryParticleColor.withValues(
            alpha: alpha * 0.36,
          );
          canvas.drawCircle(Offset(cx, cy), radius * 1.15, _starPaint);
          _drawFourPointStar(
            canvas,
            Offset(cx, cy),
            radius * 0.75,
            palette.particleColor,
            alpha * 0.78,
          );
        case FieldLaneZoneEffect.none:
        case FieldLaneZoneEffect.magicBlue:
        case FieldLaneZoneEffect.illuminated:
        case FieldLaneZoneEffect.frozen:
        case FieldLaneZoneEffect.nature:
          _drawFourPointStar(
            canvas,
            Offset(size.width * spec.nx, size.height * spec.ny),
            radius,
            palette.particleColor,
            alpha,
          );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LaneZoneOverlayPainter oldDelegate) {
    return oldDelegate.effect != effect ||
        oldDelegate.palette != palette ||
        oldDelegate.animation != animation ||
        oldDelegate.scale != scale;
  }
}

class _SparkleSpec {
  final double nx;
  final double ny;
  final double baseRadius;
  final double phaseOffset;

  const _SparkleSpec({
    required this.nx,
    required this.ny,
    required this.baseRadius,
    required this.phaseOffset,
  });
}
