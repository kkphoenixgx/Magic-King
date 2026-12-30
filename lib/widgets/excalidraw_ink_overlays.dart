import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';

/// Variantes de aura desenhada à mão (*Excalidraw Magic Ink*) para diferentes
/// pontos focais do Magic King.
enum ExcalidrawAuraVariant {
  /// Aura ampla ao redor do brasão orbital na Home.
  hero,

  /// Aura lateral + espirais e estrelas doodle no preview ao vivo da Loja Real.
  shopPreview,

  /// Aura compacta ladeando o slot `Arquetype` no Deck Composer.
  archetype,
}

/// Moldura dupla orgânica desenhada à mão (`#0A080F`) com animação de traçado
/// na entrada (*ink draw-on*) e leve *line boil* artesanal (~5 FPS) inspirado
/// em animação 2D desenhada à mão.
class SketchyBorderOverlay extends StatefulWidget {
  final double radius;
  final double strokeWidth;
  final Color color;
  final bool doubleStroke;
  final bool animate;

  const SketchyBorderOverlay({
    super.key,
    this.radius = 9.0,
    this.strokeWidth = 2.2,
    this.color = const Color(0xF00A080F),
    this.doubleStroke = true,
    this.animate = true,
  });

  @override
  State<SketchyBorderOverlay> createState() => _SketchyBorderOverlayState();
}

class _SketchyBorderPathCache {
  static const int boilSteps = 12;

  Size? _cachedSize;
  double? _cachedRadius;
  final List<Path?> primary = List<Path?>.filled(boilSteps, null);
  final List<Path?> secondary = List<Path?>.filled(boilSteps, null);

  void ensureFor(Size size, double radius) {
    if (_cachedSize == size && _cachedRadius == radius) return;
    _cachedSize = size;
    _cachedRadius = radius;
    primary.fillRange(0, boilSteps, null);
    secondary.fillRange(0, boilSteps, null);
  }
}

class _SketchyBorderOverlayState extends State<SketchyBorderOverlay>
    with TickerProviderStateMixin {
  static const int _boilSteps = _SketchyBorderPathCache.boilSteps;

  late final AnimationController _drawController;
  AnimationController? _boilController;
  final ValueNotifier<int> _boilStep = ValueNotifier<int>(0);
  final _SketchyBorderPathCache _pathCache = _SketchyBorderPathCache();
  late final Listenable _repaintSignal;
  bool _drawFinished = false;
  bool _ambientEnabled = true;

  @override
  void initState() {
    super.initState();
    _drawFinished = !widget.animate;
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: widget.animate ? 0.0 : 1.0,
    )..addStatusListener(_onDrawStatus);
    _repaintSignal = Listenable.merge([_drawController, _boilStep]);
  }

  void _onDrawStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _drawFinished = true;
      _drawController.stop();
    }
  }

  void _onBoilTick() {
    final controller = _boilController;
    if (controller == null) return;
    final nextStep = (controller.value * _boilSteps).floor() % _boilSteps;
    if (nextStep != _boilStep.value) {
      _boilStep.value = nextStep;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ambientEnabled = shouldAnimateAmbient(context);
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant SketchyBorderOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    final shouldAnimate = widget.animate && _ambientEnabled;
    if (shouldAnimate) {
      if (!_drawFinished && !_drawController.isAnimating) {
        _drawController.forward();
      }
      final boil = _boilController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..addListener(_onBoilTick);
      if (!boil.isAnimating) {
        boil.repeat();
      }
    } else {
      if (!_drawFinished) {
        _drawFinished = true;
        _drawController.stop();
        _drawController.value = 1.0;
      }
      _boilController?.stop();
    }
  }

  @override
  void dispose() {
    _drawController.removeStatusListener(_onDrawStatus);
    _drawController.dispose();
    _boilController?.removeListener(_onBoilTick);
    _boilController?.dispose();
    _boilStep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SketchyBorderPainter(
            radius: widget.radius,
            strokeWidth: widget.strokeWidth,
            color: widget.color,
            doubleStroke: widget.doubleStroke,
            drawProgress: _drawController,
            boilStep: _boilStep,
            pathCache: _pathCache,
            repaintSignal: _repaintSignal,
          ),
        ),
      ),
    );
  }
}

class _SketchyBorderPainter extends CustomPainter {
  static const int _boilSteps = _SketchyBorderPathCache.boilSteps;

  final double radius;
  final double strokeWidth;
  final Color color;
  final bool doubleStroke;
  final Animation<double> drawProgress;
  final ValueListenable<int> boilStep;
  final _SketchyBorderPathCache pathCache;

  final Paint _primaryPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Paint _secondaryPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Path _partialScratch = Path();

  _SketchyBorderPainter({
    required this.radius,
    required this.strokeWidth,
    required this.color,
    required this.doubleStroke,
    required this.drawProgress,
    required this.boilStep,
    required this.pathCache,
    required Listenable repaintSignal,
  }) : super(repaint: repaintSignal);

  static double _jitter(int step, int seed, [double amp = 0.65]) =>
      math.sin((step * 1.9) + (seed * 2.37)) * amp;

  Path _primaryPathFor(Size size, int step) {
    final cached = pathCache.primary[step];
    if (cached != null) return cached;

    final r = radius.clamp(4.0, math.min(size.width, size.height) * 0.35);
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(r + 1.0 + _jitter(step, 1, 0.4), 0.4 + _jitter(step, 2, 0.35))
      ..cubicTo(
        w * 0.34,
        1.3 + _jitter(step, 3),
        w * 0.66,
        1.5 + _jitter(step, 4),
        w - r + _jitter(step, 5, 0.4),
        1.0 + _jitter(step, 6, 0.35),
      )
      ..quadraticBezierTo(w + 0.4, 1.2, w - 0.3 + _jitter(step, 7, 0.35), r)
      ..cubicTo(
        w - 1.1 + _jitter(step, 8),
        h * 0.36,
        w - 1.0 + _jitter(step, 9),
        h * 0.66,
        w - 0.1 + _jitter(step, 10, 0.35),
        h - r,
      )
      ..quadraticBezierTo(
        w + 0.1,
        h + 0.2,
        w - r - 1.2,
        h - 0.4 + _jitter(step, 11, 0.35),
      )
      ..cubicTo(
        w * 0.65,
        h - 1.2 + _jitter(step, 12),
        w * 0.35,
        h - 1.1 + _jitter(step, 13),
        r,
        h - 0.1 + _jitter(step, 14, 0.35),
      )
      ..quadraticBezierTo(-0.2, h - 0.3, 0.2 + _jitter(step, 15, 0.35), h - r)
      ..cubicTo(
        1.0 + _jitter(step, 16),
        h * 0.65,
        1.0 + _jitter(step, 17),
        h * 0.35,
        0.2 + _jitter(step, 18, 0.35),
        r,
      )
      ..quadraticBezierTo(0.0, 0.3, r + 3.5 + _jitter(step, 19, 0.4), 0.0);

    pathCache.primary[step] = path;
    return path;
  }

  Path _secondaryPathFor(Size size, int step) {
    final cached = pathCache.secondary[step];
    if (cached != null) return cached;

    final w = size.width;
    final h = size.height;
    final topInset = math.min(w * 0.12, 16.0);
    final sideInset = math.min(h * 0.12, 16.0);

    final path = Path()
      ..moveTo(topInset, 1.3 + _jitter(step, 20, 0.45))
      ..quadraticBezierTo(
        w * 0.50,
        -0.3 + _jitter(step, 21, 0.55),
        w - topInset,
        1.1,
      )
      ..moveTo(w - 0.4 + _jitter(step, 22, 0.45), sideInset)
      ..quadraticBezierTo(
        w - 1.8 + _jitter(step, 23, 0.55),
        h * 0.50,
        w - 0.8,
        h - sideInset,
      )
      ..moveTo(w - topInset, h - 1.2 + _jitter(step, 24, 0.45))
      ..quadraticBezierTo(
        w * 0.50,
        h + 0.4 + _jitter(step, 25, 0.55),
        topInset,
        h - 0.9,
      );

    pathCache.secondary[step] = path;
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 8 || size.height <= 8) return;

    pathCache.ensureFor(size, radius);
    final step = boilStep.value % _boilSteps;

    _primaryPaint
      ..color = color
      ..strokeWidth = strokeWidth;

    final path1 = _primaryPathFor(size, step);
    final rawDraw = drawProgress.value;
    final isFull = rawDraw >= 0.999;
    final drawT = isFull ? 1.0 : Curves.easeOutCubic.transform(rawDraw);

    if (isFull) {
      canvas.drawPath(path1, _primaryPaint);
    } else {
      _drawPartialPath(canvas, path1, _primaryPaint, drawT, _partialScratch);
    }

    if (!doubleStroke || drawT < 0.22) return;

    _secondaryPaint
      ..color = color.withValues(alpha: color.a * 0.72)
      ..strokeWidth = strokeWidth * 0.72;

    final path2 = _secondaryPathFor(size, step);
    if (isFull) {
      canvas.drawPath(path2, _secondaryPaint);
    } else {
      final secondaryT = ((drawT - 0.22) / 0.78).clamp(0.0, 1.0);
      _drawPartialPath(
        canvas,
        path2,
        _secondaryPaint,
        secondaryT,
        _partialScratch,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SketchyBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.color != color ||
        oldDelegate.doubleStroke != doubleStroke;
  }
}

/// Traços de impacto/movimento estilo nanquim (`Sketch/ImpactTicks`) nos cantos
/// dos CTAs principais (`JOGAR`, `COMPRAR`, `save`), com entrada desenhada,
/// pulsação elástica contínua e expansão responsiva ao hover/press.
class SketchyImpactTicksOverlay extends StatefulWidget {
  final Color color;
  final double strokeWidth;
  final bool isHovered;
  final bool isPressed;

  const SketchyImpactTicksOverlay({
    super.key,
    this.color = const Color(0xF50A080F),
    this.strokeWidth = 2.6,
    this.isHovered = false,
    this.isPressed = false,
  });

  @override
  State<SketchyImpactTicksOverlay> createState() =>
      _SketchyImpactTicksOverlayState();
}

class _SketchyImpactTicksOverlayState extends State<SketchyImpactTicksOverlay>
    with TickerProviderStateMixin {
  static const double _hoverKickValue = 0.85;
  static const double _pressedKickValue = 1.0;

  late final AnimationController _drawController;
  late final AnimationController _pulseController;
  late final AnimationController _kickController;
  late final Listenable _repaintSignal;
  bool _drawFinished = false;
  bool _ambientEnabled = true;

  double get _kickTarget => widget.isPressed
      ? _pressedKickValue
      : (widget.isHovered ? _hoverKickValue : 0.0);

  @override
  void initState() {
    super.initState();
    _drawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..addStatusListener(_onDrawStatus);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _kickController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      value: _kickTarget,
    );
    _repaintSignal = Listenable.merge([
      _drawController,
      _pulseController,
      _kickController,
    ]);
  }

  void _onDrawStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _drawFinished = true;
      _drawController.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ambientEnabled = shouldAnimateAmbient(context);
    if (_ambientEnabled) {
      if (!_drawFinished && !_drawController.isAnimating) {
        _drawController.forward();
      }
      if (!_pulseController.isAnimating) {
        _pulseController.repeat();
      }
    } else {
      if (!_drawFinished) {
        _drawFinished = true;
        _drawController.stop();
        _drawController.value = 1.0;
      }
      if (_pulseController.isAnimating) {
        _pulseController.stop();
      }
      if (_kickController.isAnimating) {
        _kickController
          ..stop()
          ..value = _kickTarget;
      }
    }
  }

  @override
  void didUpdateWidget(covariant SketchyImpactTicksOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPressed != oldWidget.isPressed ||
        widget.isHovered != oldWidget.isHovered) {
      final target = _kickTarget;
      if (_ambientEnabled) {
        _kickController.animateTo(
          target,
          curve: Curves.easeOutBack,
        );
      } else {
        _kickController
          ..stop()
          ..value = target;
      }
    }
  }

  @override
  void dispose() {
    _drawController.removeStatusListener(_onDrawStatus);
    _drawController.dispose();
    _pulseController.dispose();
    _kickController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SketchyImpactTicksPainter(
            color: widget.color,
            strokeWidth: widget.strokeWidth,
            drawProgress: _drawController,
            pulseProgress: _pulseController,
            kickProgress: _kickController,
            repaintSignal: _repaintSignal,
          ),
        ),
      ),
    );
  }
}

class _SketchyImpactTicksPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final Animation<double> drawProgress;
  final Animation<double> pulseProgress;
  final Animation<double> kickProgress;

  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Path _trPath = Path();
  final Path _blPath = Path();
  final Path _partialScratch = Path();

  _SketchyImpactTicksPainter({
    required this.color,
    required this.strokeWidth,
    required this.drawProgress,
    required this.pulseProgress,
    required this.kickProgress,
    required Listenable repaintSignal,
  }) : super(repaint: repaintSignal);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 20 || size.height <= 16) return;

    final phase = pulseProgress.value * 2 * math.pi;
    final step = (pulseProgress.value * 10).floor();
    final boil = math.sin(step * 2.1) * 0.45;
    final breathe = (math.sin(phase) * 1.15) + (kickProgress.value * 3.0);

    _paint
      ..color = color
      ..strokeWidth = strokeWidth + (kickProgress.value * 0.35);

    final w = size.width;
    final h = size.height;

    //? Arco superior direito + segundo pulso lateral (expande no respiro/hover)
    _trPath
      ..reset()
      ..moveTo(w - 16 + breathe * 0.4, -2.5 - breathe + boil)
      ..quadraticBezierTo(
        w + 1.5 + breathe,
        -3.5 - breathe,
        w + 3.5 + breathe,
        6.5 - breathe * 0.3 + boil,
      );
    if (h >= 34) {
      _trPath
        ..moveTo(w + 4.5 + breathe, 12.0 + boil)
        ..quadraticBezierTo(
          w + 6.0 + breathe * 1.1,
          17.5,
          w + 3.5 + breathe,
          22.5 - boil,
        );
    }

    //? Arco inferior esquerdo + sublinhado curto
    _blPath
      ..reset()
      ..moveTo(-3.0 - breathe, h - 18.0 + breathe * 0.3 - boil)
      ..quadraticBezierTo(
        -5.0 - breathe,
        h - 6.0 + breathe * 0.6,
        0.5 - breathe * 0.4,
        h + 1.5 + breathe,
      )
      ..moveTo(7.5 - breathe * 0.2, h + 3.5 + breathe + boil)
      ..quadraticBezierTo(
        15.0,
        h + 5.0 + breathe,
        23.0 + breathe * 0.3,
        h + 2.5 + breathe - boil,
      );

    final rawDraw = drawProgress.value;
    if (rawDraw >= 0.999) {
      canvas.drawPath(_trPath, _paint);
      canvas.drawPath(_blPath, _paint);
    } else {
      final drawT = Curves.easeOutBack.transform(rawDraw).clamp(0.0, 1.0);
      _drawPartialPath(canvas, _trPath, _paint, drawT, _partialScratch);
      _drawPartialPath(canvas, _blPath, _paint, drawT, _partialScratch);
    }
  }

  @override
  bool shouldRepaint(covariant _SketchyImpactTicksPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Linha ondulada desenhada à mão (`Sketch/HeaderWave` / `Sketch/PauseWave`)
/// com fluxo suave contínuo correndo ao longo do traço.
class SketchyWaveLine extends StatefulWidget {
  final double height;
  final Color color;
  final double strokeWidth;
  final int waves;

  const SketchyWaveLine({
    super.key,
    this.height = 4.0,
    this.color = const Color(0xE00A080F),
    this.strokeWidth = 2.0,
    this.waves = 5,
  });

  @override
  State<SketchyWaveLine> createState() => _SketchyWaveLineState();
}

class _SketchyWaveLineState extends State<SketchyWaveLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SketchyWaveLinePainter(
            color: widget.color,
            strokeWidth: widget.strokeWidth,
            waves: widget.waves,
            progress: _controller,
          ),
        ),
      ),
    );
  }
}

class _SketchyWaveLinePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int waves;
  final Animation<double> progress;

  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Path _path = Path();

  _SketchyWaveLinePainter({
    required this.color,
    required this.strokeWidth,
    required this.waves,
    required this.progress,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4 || waves <= 0) return;
    _paint
      ..color = color
      ..strokeWidth = strokeWidth;

    final midY = size.height * 0.5;
    final amp = math.min(size.height * 0.40, 1.85);
    final phase = progress.value * 2 * math.pi;
    final samples = waves * 6;

    _path.reset();
    for (var i = 0; i <= samples; i++) {
      final t = i / samples;
      final x = size.width * t;
      //? Envelope suave nas extremidades para não cortar nas bordas
      final edge = math.sin(t * math.pi).clamp(0.25, 1.0);
      final y = midY + math.sin((t * waves * math.pi) - phase) * amp * edge;
      if (i == 0) {
        _path.moveTo(x, y);
      } else {
        _path.lineTo(x, y);
      }
    }
    canvas.drawPath(_path, _paint);
  }

  @override
  bool shouldRepaint(covariant _SketchyWaveLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.waves != waves;
  }
}

/// Camada animada de auras verticais, espirais e estrelinhas rabiscadas em
/// nanquim (*Excalidraw Magic Ink*) com ondas viajando para cima, espirais
/// respirando e estrelas cintilantes com rotação artesanal.
class ExcalidrawAuraBackdrop extends StatefulWidget {
  final ExcalidrawAuraVariant variant;

  const ExcalidrawAuraBackdrop({
    super.key,
    required this.variant,
  });

  @override
  State<ExcalidrawAuraBackdrop> createState() => _ExcalidrawAuraBackdropState();
}

class _ExcalidrawAuraBackdropState extends State<ExcalidrawAuraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ExcalidrawAuraPainter(
            variant: widget.variant,
            progress: _controller,
          ),
        ),
      ),
    );
  }
}

class _ExcalidrawAuraPainter extends CustomPainter {
  final ExcalidrawAuraVariant variant;
  final Animation<double> progress;

  final Paint _wispPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xEB08050D)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Paint _doodlePaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xF00A080F)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Path _scratchPath = Path();

  _ExcalidrawAuraPainter({
    required this.variant,
    required this.progress,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final phase = progress.value * 2 * math.pi;
    final boilStep = (progress.value * 14).floor();
    _wispPaint.strokeWidth =
        variant == ExcalidrawAuraVariant.archetype ? 2.0 : 2.35;

    final w = size.width;
    final h = size.height;

    switch (variant) {
      case ExcalidrawAuraVariant.hero:
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.08, h * 0.88, h * 0.14, 7.5, phase);
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.22, h * 0.89, h * 0.24, 5.2, phase + 1.4);
        _drawFlowingWisp(canvas, _wispPaint, w * 0.78, h * 0.89, h * 0.24, -5.2,
            phase + 2.6);
        _drawFlowingWisp(canvas, _wispPaint, w * 0.92, h * 0.88, h * 0.12, -7.5,
            phase + 3.8);
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.50, h * 0.26, h * 0.04, 4.0, phase + 0.8);
        _drawSwirl(canvas, _doodlePaint, Offset(w * 0.17, h * 0.87), 6.2, phase);
        _drawSwirl(
            canvas, _doodlePaint, Offset(w * 0.83, h * 0.85), 5.6, -phase + 1.8);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.07, h * 0.14), 5.8,
            phase, boilStep);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.93, h * 0.17), 5.0,
            phase + 2.0, boilStep + 3);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.94, h * 0.62), 4.2,
            phase + 4.1, boilStep + 6);

      case ExcalidrawAuraVariant.shopPreview:
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.16, h * 0.86, h * 0.16, 6.2, phase);
        _drawFlowingWisp(canvas, _wispPaint, w * 0.84, h * 0.85, h * 0.16, -6.5,
            phase + 2.1);
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.39, h * 0.26, h * 0.03, 3.2, phase + 0.9);
        _drawFlowingWisp(canvas, _wispPaint, w * 0.61, h * 0.25, h * 0.04, -3.2,
            phase + 3.0);
        _drawSwirl(canvas, _doodlePaint, Offset(w * 0.14, h * 0.88), 5.8, phase);
        _drawSwirl(
            canvas, _doodlePaint, Offset(w * 0.85, h * 0.86), 5.2, -phase + 1.9);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.12, h * 0.18), 5.6,
            phase, boilStep);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.88, h * 0.24), 4.8,
            phase + 2.2, boilStep + 2);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.71, h * 0.08), 4.0,
            phase + 3.4, boilStep + 5);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.10, h * 0.66), 4.0,
            phase + 4.7, boilStep + 7);

      case ExcalidrawAuraVariant.archetype:
        _drawFlowingWisp(
            canvas, _wispPaint, w * 0.16, h * 0.94, h * 0.06, 4.4, phase);
        _drawFlowingWisp(canvas, _wispPaint, w * 0.84, h * 0.94, h * 0.06, -4.4,
            phase + 2.4);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.05, h * 0.48), 4.4,
            phase, boilStep);
        _drawDoodleStar(canvas, _doodlePaint, Offset(w * 0.95, h * 0.45), 4.2,
            phase + 2.8, boilStep + 4);
    }
  }

  /// Desenha um filamento de energia vertical cuja onda viaja continuamente
  /// de baixo para cima como fumaça/chama arcana em nanquim.
  void _drawFlowingWisp(
    Canvas canvas,
    Paint paint,
    double baseX,
    double bottomY,
    double topY,
    double amp,
    double phase,
  ) {
    const steps = 16;
    final dy = bottomY - topY;
    _scratchPath.reset();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = bottomY - (dy * t);
      final envelope = math.sin(t * math.pi * 0.92).clamp(0.18, 1.0);
      final x = baseX +
          math.sin((t * 2.6 * math.pi) - phase) * amp * envelope +
          math.cos((t * 1.2 * math.pi) - phase * 0.5) * (amp * 0.22);
      if (i == 0) {
        _scratchPath.moveTo(x, y);
      } else {
        _scratchPath.lineTo(x, y);
      }
    }
    canvas.drawPath(_scratchPath, paint);
  }

  void _drawSwirl(
    Canvas canvas,
    Paint paint,
    Offset center,
    double radius,
    double phase,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.sin(phase) * 0.22);
    final r = radius * (0.94 + 0.10 * math.sin(phase));
    _scratchPath
      ..reset()
      ..moveTo(-r, r * 0.2)
      ..cubicTo(-r * 1.1, -r * 1.1, r * 1.2, -r * 1.1, r, r * 0.1)
      ..cubicTo(r * 0.9, r * 0.85, -r * 0.25, r * 0.8, -r * 0.15, r * 0.05)
      ..quadraticBezierTo(r * 0.25, -r * 0.25, r * 0.35, r * 0.12);
    canvas.drawPath(_scratchPath, paint);
    canvas.restore();
  }

  void _drawDoodleStar(
    Canvas canvas,
    Paint paint,
    Offset center,
    double radius,
    double phase,
    int boilStep,
  ) {
    final twinkle = 0.84 + 0.24 * (0.5 + 0.5 * math.sin(phase));
    final tilt = math.sin(boilStep * 1.7) * 0.12;
    final r = radius * twinkle;
    final d = r * 0.68;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    canvas.drawLine(Offset(-r * 0.10, -r), Offset(r * 0.12, r), paint);
    canvas.drawLine(Offset(-r, r * 0.10), Offset(r, -r * 0.10), paint);
    canvas.drawLine(Offset(-d, -d), Offset(d, d), paint);
    canvas.drawLine(Offset(d, -d * 0.9), Offset(-d * 0.9, d), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ExcalidrawAuraPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}

/// Filamentos verticais em nanquim (`Aura/WaveRise1..3`, `Aura/DeckWave1..3`,
/// `Aura/WaveWisp1..3`) subindo organicamente da crista das ondas fluidas.
class WaveInkWispsOverlay extends StatefulWidget {
  final int count;
  final double opacity;

  const WaveInkWispsOverlay({
    super.key,
    this.count = 3,
    this.opacity = 0.86,
  });

  @override
  State<WaveInkWispsOverlay> createState() => _WaveInkWispsOverlayState();
}

class _WaveInkWispsOverlayState extends State<WaveInkWispsOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _WaveInkWispsPainter(
            count: widget.count,
            opacity: widget.opacity,
            progress: _controller,
          ),
        ),
      ),
    );
  }
}

class _WaveInkWispsPainter extends CustomPainter {
  final int count;
  final double opacity;
  final Animation<double> progress;

  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.3
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Path _scratchPath = Path();

  _WaveInkWispsPainter({
    required this.count,
    required this.opacity,
    required this.progress,
  }) : super(repaint: progress);

  static const List<
      ({double xFactor, double heightFactor, double amp, double shift})>
      _anchors = [
    (xFactor: 0.16, heightFactor: 0.56, amp: 5.2, shift: 0.0),
    (xFactor: 0.44, heightFactor: 0.50, amp: -4.8, shift: 2.1),
    (xFactor: 0.68, heightFactor: 0.58, amp: 5.6, shift: 4.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final clampedOpacity = opacity.isFinite ? opacity.clamp(0.0, 1.0) : 0.0;
    if (size.width <= 0 || size.height <= 0 || clampedOpacity <= 0.0) return;

    final phase = progress.value * 2 * math.pi;
    _paint.color = const Color(0xFF07040C).withValues(alpha: clampedOpacity);

    final total = count.clamp(1, _anchors.length);
    for (var idx = 0; idx < total; idx++) {
      final a = _anchors[idx];
      final xBase = size.width * a.xFactor;
      final bottomY = size.height * 0.66 + math.sin(phase + a.shift) * 4.0;
      final height = size.height * a.heightFactor;
      final topY = (bottomY - height).clamp(2.0, bottomY - 14.0);

      const steps = 14;
      _scratchPath.reset();
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final y = bottomY - ((bottomY - topY) * t);
        final env = math.sin(t * math.pi * 0.90).clamp(0.15, 1.0);
        final x = xBase +
            math.sin((t * 2.4 * math.pi) - (phase + a.shift)) * a.amp * env;
        if (i == 0) {
          _scratchPath.moveTo(x, y);
        } else {
          _scratchPath.lineTo(x, y);
        }
      }
      canvas.drawPath(_scratchPath, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveInkWispsPainter oldDelegate) {
    return oldDelegate.count != count || oldDelegate.opacity != opacity;
  }
}

/// Desenha uma fração `[0..1]` de todos os contornos de [path] para animação de
/// traçado orgânico na entrada, reutilizando [scratch] para evitar alocações.
void _drawPartialPath(
  Canvas canvas,
  Path path,
  Paint paint,
  double progress,
  Path scratch,
) {
  if (progress <= 0.0) return;
  if (progress >= 0.999) {
    canvas.drawPath(path, paint);
    return;
  }

  scratch.reset();
  for (final PathMetric metric in path.computeMetrics()) {
    final len = metric.length * progress;
    if (len > 0) {
      scratch.addPath(metric.extractPath(0.0, len), Offset.zero);
    }
  }
  canvas.drawPath(scratch, paint);
}
