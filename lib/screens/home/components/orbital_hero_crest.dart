import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Cache persistente dos 2 anéis tracejados, do shader radial e dos `Paint`s
/// reutilizados por [_HeroOrbitalRingsPainter] (zero `computeMetrics()` por frame).
class _HeroOrbitalRingsCache {
  double? cachedBaseRadius;
  Path? outerDashedRing;
  Path? innerDashedRing;

  double? cachedShaderBase;
  AppModeStyle? cachedFromStyle;
  AppModeStyle? cachedToStyle;
  Shader? swirlShader;

  final Paint swirlPaint = Paint()..style = PaintingStyle.fill;
  final Paint shockPaint = Paint()..style = PaintingStyle.stroke;
  final Paint outerRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Colors.white.withValues(alpha: 0.22)
    ..strokeWidth = 1.5;
  final Paint innerRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;
  final Paint starPaint = Paint()..style = PaintingStyle.fill;
  final Path starPath = Path();

  void ensureRings(double base) {
    if (cachedBaseRadius == base &&
        outerDashedRing != null &&
        innerDashedRing != null) {
      return;
    }

    cachedBaseRadius = base;
    outerDashedRing = _buildDashedCircle(
      radius: base * 0.74,
      dashLength: 13,
      gapLength: 9,
    );
    innerDashedRing = _buildDashedCircle(
      radius: base * 0.56,
      dashLength: 8,
      gapLength: 8,
    );
  }

  void ensureStaticSwirlShader({
    required double base,
    required AppModeStyle fromStyle,
    required AppModeStyle toStyle,
  }) {
    if (cachedShaderBase == base &&
        cachedFromStyle == fromStyle &&
        cachedToStyle == toStyle &&
        swirlShader != null) {
      return;
    }

    cachedShaderBase = base;
    cachedFromStyle = fromStyle;
    cachedToStyle = toStyle;
    swirlShader = RadialGradient(
      colors: [
        toStyle.swirlInner,
        toStyle.swirlMid,
        const Color(0x00160F2E),
      ],
      stops: const [0.0, 0.52, 1.0],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: base));
  }

  static Path _buildDashedCircle({
    required double radius,
    required double dashLength,
    required double gapLength,
  }) {
    final circlePath = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: radius));
    final dashedPath = Path();

    for (final PathMetric metric in circlePath.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        dashedPath.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dashLength + gapLength;
      }
    }
    return dashedPath;
  }
}

/// Componente central do emblema do modo + anéis orbitais tracejados + pulso
/// arcano + medalhões de elementos em órbita compartilhando o mesmo centro.
class OrbitalHeroCrest extends StatefulWidget {
  final GameMode mode;
  final String assetPath;
  final AppModeStyle style;
  final double artSize;

  const OrbitalHeroCrest({
    super.key,
    required this.mode,
    required this.assetPath,
    required this.style,
    required this.artSize,
  });

  @override
  State<OrbitalHeroCrest> createState() => _OrbitalHeroCrestState();
}

class _OrbitalHeroCrestState extends State<OrbitalHeroCrest>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _orbitController;
  late final AnimationController _burstController;
  late final Listenable _ringsRepaintSignal;
  final _HeroOrbitalRingsCache _ringsCache = _HeroOrbitalRingsCache();

  late AppModeStyle _fromStyle;
  late AppModeStyle _toStyle;

  @override
  void initState() {
    super.initState();
    _fromStyle = widget.style;
    _toStyle = widget.style;

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 34),
    );

    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1.0,
    );

    _ringsRepaintSignal = Listenable.merge([_orbitController, _burstController]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = shouldAnimateAmbient(context);
    if (animate) {
      if (!_floatController.isAnimating) {
        _floatController.repeat(reverse: true);
      }
      if (!_orbitController.isAnimating) {
        _orbitController.repeat();
      }
    } else {
      if (_floatController.isAnimating) {
        _floatController.stop();
      }
      if (_orbitController.isAnimating) {
        _orbitController.stop();
      }
    }
  }

  @override
  void didUpdateWidget(covariant OrbitalHeroCrest oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) {
      final t = Curves.easeOutCubic.transform(_burstController.value);
      _fromStyle = AppModeStyle.lerp(_fromStyle, _toStyle, t);
      _toStyle = widget.style;
      _burstController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _orbitController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stageSize = (widget.artSize + 52).r;
    final artDim = widget.artSize.r;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx =
        AppServices.instance.imageCachePolicy.bucketDimension(artDim, dpr);

    final crestImage = RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (widgetChild, animation) {
          final scale = Tween<double>(begin: 0.74, end: 1.0).animate(animation);
          final turns = Tween<double>(begin: -0.04, end: 0.0).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: RotationTransition(
              turns: turns,
              child: ScaleTransition(
                scale: scale,
                child: widgetChild,
              ),
            ),
          );
        },
        child: Image.asset(
          widget.assetPath,
          key: ValueKey<String>(widget.assetPath),
          width: artDim,
          height: artDim,
          cacheWidth: cachePx,
          cacheHeight: cachePx,
          filterQuality: FilterQuality.medium,
          fit: BoxFit.contain,
          alignment: Alignment.center,
        ),
      ),
    );

    return SizedBox(
      width: stageSize,
      height: stageSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: OverflowBox(
              maxWidth: stageSize * 1.45,
              maxHeight: stageSize * 1.45,
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(stageSize * 1.35, stageSize * 1.35),
                  painter: _HeroOrbitalRingsPainter(
                    fromStyle: _fromStyle,
                    toStyle: _toStyle,
                    progress: _orbitController,
                    burstProgress: _burstController,
                    repaintSignal: _ringsRepaintSignal,
                    cache: _ringsCache,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: OverflowBox(
              maxWidth: stageSize * 1.45,
              maxHeight: stageSize * 1.45,
              child: SizedBox(
                width: stageSize * 1.32,
                height: stageSize * 1.24,
                child: const ExcalidrawAuraBackdrop(
                  variant: ExcalidrawAuraVariant.hero,
                ),
              ),
            ),
          ),
          //? Medalhões de elementos orbitando o brasão do modo ativo
          Positioned.fill(
            child: OverflowBox(
              maxWidth: stageSize * 1.55,
              maxHeight: stageSize * 1.45,
              child: SizedBox(
                width: stageSize * 1.36,
                height: stageSize * 1.24,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeInCubic,
                  child: OrbitingElementMedallions(
                    key: ValueKey<GameMode>(widget.mode),
                    anchors: _orbitalAnchorsForMode(widget.mode),
                    glowColor: widget.style.iconAccent.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _floatController,
            child: crestImage,
            builder: (context, animatedChild) {
              final curveVal =
                  Curves.easeInOutSine.transform(_floatController.value);
              final offsetY = -3.5.r + (7.0.r * curveVal);
              return Transform.translate(
                offset: Offset(0, offsetY),
                child: animatedChild,
              );
            },
          ),
        ],
      ),
    );
  }

  static List<OrbitalMedallionAnchor> _orbitalAnchorsForMode(GameMode mode) {
    final assets = switch (mode) {
      GameMode.classic => const [
          ElementAssets.combate,
          ElementAssets.defensivo,
          ElementAssets.fogo,
          ElementAssets.agua,
          ElementAssets.natureza,
          ElementAssets.magico,
        ],
      GameMode.story => const [
          ElementAssets.arcano,
          ElementAssets.tempo,
          ElementAssets.luz,
          ElementAssets.noturno,
          ElementAssets.infinito,
          ElementAssets.primordial,
        ],
      GameMode.ranked => const [
          ElementAssets.combate,
          ElementAssets.fogo,
          ElementAssets.raio,
          ElementAssets.abismo,
          ElementAssets.gelo,
          ElementAssets.primordial,
        ],
      GameMode.custom => const [
          ElementAssets.magico,
          ElementAssets.vento,
          ElementAssets.cura,
          ElementAssets.montaria,
          ElementAssets.terra,
          ElementAssets.infinito,
        ],
    };

    return [
      OrbitalMedallionAnchor(
        assetPath: assets[0],
        alignmentX: -0.78,
        alignmentY: -0.68,
        size: 18,
        phaseOffset: 0.0,
      ),
      OrbitalMedallionAnchor(
        assetPath: assets[1],
        alignmentX: 0.78,
        alignmentY: -0.66,
        size: 18,
        phaseOffset: 1.05,
      ),
      OrbitalMedallionAnchor(
        assetPath: assets[2],
        alignmentX: -0.94,
        alignmentY: 0.04,
        size: 18,
        phaseOffset: 2.10,
      ),
      OrbitalMedallionAnchor(
        assetPath: assets[3],
        alignmentX: 0.94,
        alignmentY: 0.02,
        size: 18,
        phaseOffset: 3.15,
      ),
      OrbitalMedallionAnchor(
        assetPath: assets[4],
        alignmentX: -0.74,
        alignmentY: 0.74,
        size: 17,
        phaseOffset: 4.20,
      ),
      OrbitalMedallionAnchor(
        assetPath: assets[5],
        alignmentX: 0.74,
        alignmentY: 0.72,
        size: 17,
        phaseOffset: 5.25,
      ),
    ];
  }
}

class _HeroOrbitalRingsPainter extends CustomPainter {
  final AppModeStyle fromStyle;
  final AppModeStyle toStyle;
  final Animation<double> progress;
  final Animation<double> burstProgress;
  final _HeroOrbitalRingsCache cache;

  _HeroOrbitalRingsPainter({
    required this.fromStyle,
    required this.toStyle,
    required this.progress,
    required this.burstProgress,
    required Listenable repaintSignal,
    required this.cache,
  }) : super(repaint: repaintSignal);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final rawBurst = burstProgress.value;
    final isBurstSettled = rawBurst >= 0.999;
    final burstT = Curves.easeOutCubic.transform(rawBurst);
    final style = (fromStyle == toStyle || isBurstSettled)
        ? toStyle
        : AppModeStyle.lerp(fromStyle, toStyle, burstT);

    final center = Offset(size.width / 2, size.height / 2);
    final base = math.min(size.width, size.height) / 2;
    final spinBoost = (1.0 - burstT) * 1.35;
    final angle = (progress.value * 2 * math.pi) + spinBoost;
    final pulse = 0.5 + 0.5 * math.sin(angle * 3);

    final pulseScale =
        0.94 + 0.05 * pulse + (isBurstSettled ? 0.0 : math.sin(rawBurst * math.pi) * 0.08);

    if (isBurstSettled) {
      cache.ensureStaticSwirlShader(
        base: base,
        fromStyle: fromStyle,
        toStyle: toStyle,
      );
      cache.swirlPaint.shader = cache.swirlShader;
    } else {
      cache.swirlPaint.shader = RadialGradient(
        colors: [
          style.swirlInner,
          style.swirlMid,
          const Color(0x00160F2E),
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: base));
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(pulseScale);
    canvas.drawCircle(Offset.zero, base, cache.swirlPaint);
    canvas.restore();

    if (rawBurst < 0.99) {
      final shockRadius = base * (0.42 + 0.72 * burstT);
      final shockAlpha = (1.0 - burstT).clamp(0.0, 1.0);
      cache.shockPaint
        ..color = style.waveBorder.withValues(alpha: shockAlpha * 0.85)
        ..strokeWidth = 2.6 * (1.0 - burstT * 0.5);
      canvas.drawCircle(center, shockRadius, cache.shockPaint);
    }

    cache.ensureRings(base);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawPath(cache.outerDashedRing!, cache.outerRingPaint);
    canvas.restore();

    cache.innerRingPaint.color = style.ringBorder;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-angle * 1.4 - spinBoost * 1.2);
    canvas.drawPath(cache.innerDashedRing!, cache.innerRingPaint);
    canvas.restore();

    _drawTwinklingStar(
      canvas: canvas,
      center: center + Offset(-base * 0.80, -base * 0.72),
      baseRadius: base * 0.068,
      phase: angle * 4,
    );
    _drawTwinklingStar(
      canvas: canvas,
      center: center + Offset(base * 0.78, -base * 0.62),
      baseRadius: base * 0.056,
      phase: angle * 4 + 2.1,
    );
    _drawTwinklingStar(
      canvas: canvas,
      center: center + Offset(-base * 0.88, base * 0.14),
      baseRadius: base * 0.048,
      phase: angle * 4 + 4.2,
    );
  }

  void _drawTwinklingStar({
    required Canvas canvas,
    required Offset center,
    required double baseRadius,
    required double phase,
  }) {
    final wave = 0.5 + 0.5 * math.sin(phase);
    final outerRadius = baseRadius * (0.82 + 0.24 * wave);
    final innerRadius = outerRadius * 0.35;
    final path = cache.starPath..reset();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final a = (i * math.pi / 4) - (math.pi / 2);
      final x = center.dx + math.cos(a) * radius;
      final y = center.dy + math.sin(a) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    cache.starPaint.color = Colors.white.withValues(alpha: 0.45 + 0.35 * wave);
    canvas.drawPath(path, cache.starPaint);
  }

  @override
  bool shouldRepaint(covariant _HeroOrbitalRingsPainter oldDelegate) {
    return oldDelegate.fromStyle != fromStyle ||
        oldDelegate.toStyle != toStyle ||
        oldDelegate.progress != progress ||
        oldDelegate.burstProgress != burstProgress;
  }
}
