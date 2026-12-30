import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Cache persistente de shaders, pinceladas tracejadas e buffers mutáveis de
/// [WavePartial], evitando alocações e `Path.computeMetrics()` a cada frame.
class _WavePainterCache {
  Size? cachedBrushSize;
  Path? brush1Dashed;
  Path? brush2Dashed;
  Path? brush3Dashed;

  Size? cachedShaderSize;
  AppModeStyle? cachedFromStyle;
  AppModeStyle? cachedToStyle;
  Shader? backWaveShader;
  Shader? mainWaveShader;

  final Path backCrestPath = Path();
  final Path backFillPath = Path();
  final Path mainCrestPath = Path();
  final Path mainFillPath = Path();

  final Paint backFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint backStrokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = AppStroke.bubble;
  final Paint mainFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint mainStrokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = AppStroke.wave;
  final Paint brushPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round;
  final Paint goldBrushPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = const Color(0xBBFFE169)
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round;
  final Paint debugPaint = Paint()
    ..color = Colors.red
    ..style = PaintingStyle.fill;

  void ensureBrushes(Size size, double sx, double sy) {
    if (cachedBrushSize == size &&
        brush1Dashed != null &&
        brush2Dashed != null &&
        brush3Dashed != null) {
      return;
    }

    cachedBrushSize = size;
    brush1Dashed = _buildDashedPath(
      Path()
        ..moveTo(38 * sx, 106 * sy)
        ..cubicTo(72 * sx, 94 * sy, 118 * sx, 96 * sy, 160 * sx, 108 * sy),
      const [22, 10, 10, 10],
      sx,
    );
    brush2Dashed = _buildDashedPath(
      Path()
        ..moveTo(486 * sx, 96 * sy)
        ..cubicTo(528 * sx, 80 * sy, 574 * sx, 84 * sy, 616 * sx, 92 * sy),
      const [18, 8, 12, 8],
      sx,
    );
    brush3Dashed = _buildDashedPath(
      Path()
        ..moveTo(674 * sx, 88 * sy)
        ..cubicTo(702 * sx, 82 * sy, 728 * sx, 66 * sy, 748 * sx, 56 * sy),
      const [14, 8],
      sx,
    );
  }

  void ensureStaticShaders({
    required Size size,
    required AppModeStyle fromStyle,
    required AppModeStyle toStyle,
    required Rect backRect,
    required Rect mainRect,
  }) {
    if (cachedShaderSize == size &&
        cachedFromStyle == fromStyle &&
        cachedToStyle == toStyle &&
        backWaveShader != null &&
        mainWaveShader != null) {
      return;
    }

    cachedShaderSize = size;
    cachedFromStyle = fromStyle;
    cachedToStyle = toStyle;
    backWaveShader = toStyle.backWaveFill.createShader(backRect);
    mainWaveShader = toStyle.waveFill.createShader(mainRect);
  }

  static Path _buildDashedPath(
    Path path,
    List<double> pattern,
    double scale,
  ) {
    final dashedPath = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      var index = 0;
      while (distance < metric.length) {
        final segmentLength = pattern[index % pattern.length] * scale;
        if (segmentLength <= 0.1) break;
        final nextDistance = (distance + segmentLength).clamp(
          0.0,
          metric.length,
        );
        if (index.isEven) {
          dashedPath.addPath(
            metric.extractPath(distance, nextDistance),
            Offset.zero,
          );
        }
        distance = nextDistance;
        index++;
      }
    }
    return dashedPath;
  }
}

/// Camada inferior de ondas fluidas estilo *Noite Estrelada* com movimento
/// contínuo de maré em paralaxe, pinceladas Van Gogh e transição suave de cor
/// + impulso de maré ao trocar o modo de jogo.
class JadeWaveWidget extends StatefulWidget {
  final AppModeStyle style;
  final double? width;
  final double? height;
  final List<Widget> children;

  const JadeWaveWidget({
    super.key,
    this.style = AppModeStyle.classic,
    this.width,
    this.height,
    this.children = const [],
  });

  @override
  State<JadeWaveWidget> createState() => _JadeWaveWidgetState();
}

class _JadeWaveWidgetState extends State<JadeWaveWidget>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _morphController;
  late final Listenable _repaintSignal;
  final _WavePainterCache _painterCache = _WavePainterCache();

  late AppModeStyle _fromStyle;
  late AppModeStyle _toStyle;

  @override
  void initState() {
    super.initState();
    _fromStyle = widget.style;
    _toStyle = widget.style;

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6800),
    );

    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
      value: 1.0,
    );

    _repaintSignal = Listenable.merge([_waveController, _morphController]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = shouldAnimateAmbient(context);
    if (animate) {
      if (!_waveController.isAnimating) {
        _waveController.repeat();
      }
    } else if (_waveController.isAnimating) {
      _waveController.stop();
    }
  }

  @override
  void didUpdateWidget(covariant JadeWaveWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style) {
      final currentT = Curves.easeInOutCubic.transform(_morphController.value);
      _fromStyle = AppModeStyle.lerp(_fromStyle, _toStyle, currentT);
      _toStyle = widget.style;
      _morphController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _morphController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final calculatedWidth = widget.width ?? constraints.maxWidth;
        final calculatedHeight = widget.height ?? constraints.maxHeight;

        return SizedBox(
          width: calculatedWidth,
          height: calculatedHeight,
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(calculatedWidth, calculatedHeight),
                    painter: WavePartial._withCache(
                      _painterCache,
                      fromStyle: _fromStyle,
                      toStyle: _toStyle,
                      wavePhase: _waveController,
                      morphProgress: _morphController,
                      repaintSignal: _repaintSignal,
                    ),
                  ),
                ),
              ),
              if (calculatedWidth >= 8 && calculatedHeight >= 8)
                const Positioned.fill(
                  child: WaveInkWispsOverlay(count: 3, opacity: 0.78),
                ),
              ...widget.children,
            ],
          ),
        );
      },
    );
  }
}

/// Painter fluido das duas ondas (`BackSwirl` + `JadeMain`) e das 3 pinceladas
/// tracejadas extraídas do design oficial `magic_king_home.fig` (base 767×198).
class WavePartial extends CustomPainter {
  final AppModeStyle fromStyle;
  final AppModeStyle toStyle;
  final Animation<double>? wavePhase;
  final Animation<double>? morphProgress;
  final bool showDebug;
  final _WavePainterCache _cache;

  WavePartial({
    AppModeStyle? style,
    AppModeStyle? fromStyle,
    AppModeStyle? toStyle,
    this.wavePhase,
    this.morphProgress,
    Listenable? repaintSignal,
    this.showDebug = false,
  })  : fromStyle = fromStyle ?? style ?? AppModeStyle.classic,
        toStyle = toStyle ?? style ?? AppModeStyle.classic,
        _cache = _WavePainterCache(),
        super(repaint: repaintSignal ?? wavePhase);

  WavePartial._withCache(
    this._cache, {
    required this.fromStyle,
    required this.toStyle,
    this.wavePhase,
    this.morphProgress,
    Listenable? repaintSignal,
  })  : showDebug = false,
        super(repaint: repaintSignal ?? wavePhase);

  static const double _designWidth = 767.0;
  static const double _designHeight = 198.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final rawMorph = morphProgress?.value ?? 1.0;
    final isMorphSettled = rawMorph >= 0.999;
    final morphT = Curves.easeInOutCubic.transform(rawMorph);
    final style = (fromStyle == toStyle || isMorphSettled)
        ? toStyle
        : AppModeStyle.lerp(fromStyle, toStyle, morphT);

    //? Impulso suave de elevação da maré durante a troca de modo
    final surge = isMorphSettled ? 0.0 : math.sin(rawMorph * math.pi) * 14.0;

    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final phase = (wavePhase?.value ?? 0.0) * 2 * math.pi;

    double backDy(double shift, {double amp = 5.0}) =>
        (math.sin(phase + shift) * amp) - (surge * 0.7);
    double mainDy(double shift, {double amp = 6.2}) =>
        (math.sin(phase + shift) * amp) - surge;
    double mainDx(double shift, {double amp = 7.0}) =>
        math.cos(phase + shift) * amp;

    //? Wave/BackSwirl (onda de fundo em contrafase suave)
    final bStartY = 118 + backDy(0.6, amp: 4.5);
    final bC1x = 115 + mainDx(0.8, amp: 6.0);
    final bC1y = 72 + backDy(1.4, amp: 6.0);
    final bC2x = 235 + mainDx(1.6, amp: 6.0);
    final bC2y = 112 + backDy(2.2, amp: 5.5);
    final bP1y = 106 + backDy(2.8, amp: 5.0);

    final bC3x = 482 + mainDx(2.4, amp: 6.0);
    final bC3y = 100 + backDy(3.5, amp: 5.5);
    final bC4x = 560 + mainDx(3.1, amp: 6.0);
    final bC4y = 56 + backDy(4.2, amp: 6.0);
    final bP2y = 72 + backDy(4.9, amp: 5.0);

    final bC5x = 708 + mainDx(4.0, amp: 4.5);
    final bC5y = 80 + backDy(5.4, amp: 4.8);
    final bC6x = 735 + mainDx(4.8, amp: 3.5);
    final bC6y = 28 + backDy(5.9, amp: 4.0);
    final bEndY = (6 + backDy(0.2, amp: 3.5)).clamp(2.0, _designHeight);

    final backCrest = _cache.backCrestPath
      ..reset()
      ..moveTo(0, bStartY * sy)
      ..cubicTo(
        bC1x * sx,
        bC1y * sy,
        bC2x * sx,
        bC2y * sy,
        368 * sx,
        bP1y * sy,
      )
      ..cubicTo(
        bC3x * sx,
        bC3y * sy,
        bC4x * sx,
        bC4y * sy,
        658 * sx,
        bP2y * sy,
      )
      ..cubicTo(
        bC5x * sx,
        bC5y * sy,
        bC6x * sx,
        bC6y * sy,
        size.width,
        bEndY * sy,
      );

    final backFillPath = _cache.backFillPath
      ..reset()
      ..addPath(backCrest, Offset.zero)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    const double dyMain = 30.0;
    final backRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final mainRect = Rect.fromLTWH(
      0,
      dyMain * sy,
      size.width,
      size.height - (dyMain * sy),
    );

    if (isMorphSettled) {
      _cache.ensureStaticShaders(
        size: size,
        fromStyle: fromStyle,
        toStyle: toStyle,
        backRect: backRect,
        mainRect: mainRect,
      );
      _cache.backFillPaint.shader = _cache.backWaveShader;
      _cache.mainFillPaint.shader = _cache.mainWaveShader;
    } else {
      _cache.backFillPaint.shader = style.backWaveFill.createShader(backRect);
      _cache.mainFillPaint.shader = style.waveFill.createShader(mainRect);
    }

    _cache.backStrokePaint.color = style.backWaveBorder;
    canvas.drawPath(backFillPath, _cache.backFillPaint);
    canvas.drawPath(backCrest, _cache.backStrokePaint);

    //? Wave/JadeMain (onda principal viajando suavemente da esquerda à direita)
    final mStartY = 92 + dyMain + mainDy(0.0, amp: 5.5);
    final mC1x = 92 + mainDx(0.4, amp: 8.0);
    final mC1y = 52 + dyMain + mainDy(-0.8, amp: 6.5);
    final mC2x = 224 + mainDx(1.1, amp: 8.0);
    final mC2y = 88 + dyMain + mainDy(-1.6, amp: 6.0);
    final mP1y = 90 + dyMain + mainDy(-2.3, amp: 5.5);

    final mC3x = 446 + mainDx(1.9, amp: 8.0);
    final mC3y = 92 + dyMain + mainDy(-3.1, amp: 6.0);
    final mC4x = 524 + mainDx(2.7, amp: 8.0);
    final mC4y = 46 + dyMain + mainDy(-3.9, amp: 6.5);
    final mP2y = 62 + dyMain + mainDy(-4.6, amp: 5.5);

    final mC5x = 694 + mainDx(3.5, amp: 5.5);
    final mC5y = 70 + dyMain + mainDy(-5.2, amp: 5.0);
    final mC6x = 722 + mainDx(4.3, amp: 4.0);
    final mC6y = 24 + dyMain + mainDy(-5.8, amp: 4.5);
    final mEndY = 4 + dyMain + mainDy(-6.1, amp: 4.0);

    final mainCrest = _cache.mainCrestPath
      ..reset()
      ..moveTo(0, mStartY * sy)
      ..cubicTo(
        mC1x * sx,
        mC1y * sy,
        mC2x * sx,
        mC2y * sy,
        352 * sx,
        mP1y * sy,
      )
      ..cubicTo(
        mC3x * sx,
        mC3y * sy,
        mC4x * sx,
        mC4y * sy,
        636 * sx,
        mP2y * sy,
      )
      ..cubicTo(
        mC5x * sx,
        mC5y * sy,
        mC6x * sx,
        mC6y * sy,
        size.width,
        mEndY * sy,
      );

    final mainFillPath = _cache.mainFillPath
      ..reset()
      ..addPath(mainCrest, Offset.zero)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    _cache.mainStrokePaint.color = style.waveBorder;
    canvas.drawPath(mainFillPath, _cache.mainFillPaint);
    canvas.drawPath(mainCrest, _cache.mainStrokePaint);

    //? Pinceladas Van Gogh pré-calculadas por Size e apenas transladadas por frame
    _cache.ensureBrushes(size, sx, sy);
    _cache.brushPaint.color = style.brushStrokeColor;

    final b1ShiftY = mainDy(-0.8, amp: 5.0);
    final b1ShiftX = mainDx(0.5, amp: 4.5);
    canvas.save();
    canvas.translate(b1ShiftX * sx, b1ShiftY * sy);
    canvas.drawPath(_cache.brush1Dashed!, _cache.brushPaint);
    canvas.restore();

    final b2ShiftY = mainDy(-3.9, amp: 5.0);
    final b2ShiftX = mainDx(2.5, amp: 4.5);
    canvas.save();
    canvas.translate(b2ShiftX * sx, b2ShiftY * sy);
    canvas.drawPath(_cache.brush2Dashed!, _cache.brushPaint);
    canvas.restore();

    final b3ShiftY = mainDy(-5.4, amp: 4.0);
    final b3ShiftX = mainDx(4.0, amp: 3.5);
    canvas.save();
    canvas.translate(b3ShiftX * sx, b3ShiftY * sy);
    canvas.drawPath(_cache.brush3Dashed!, _cache.goldBrushPaint);
    canvas.restore();

    if (showDebug) {
      for (final point in [
        Offset(0, mStartY * sy),
        Offset(352 * sx, mP1y * sy),
        Offset(636 * sx, mP2y * sy),
        Offset(size.width, mEndY * sy),
      ]) {
        canvas.drawCircle(point, 4, _cache.debugPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant WavePartial oldDelegate) {
    return oldDelegate.fromStyle != fromStyle ||
        oldDelegate.toStyle != toStyle ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.morphProgress != morphProgress ||
        oldDelegate.showDebug != showDebug;
  }
}
