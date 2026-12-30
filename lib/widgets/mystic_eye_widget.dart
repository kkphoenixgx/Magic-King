import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/widgets/mystic_pointer_scope.dart';

/// Olho místico artesanal (`assets/images/image.png`, estilo Excalidraw) com
/// pupila preta interativa que acompanha suavemente o toque/ponteiro capturado
/// por [MysticPointerScope] (ou por [overrideTarget] em testes determinísticos).
///
/// Projetado para altíssima eficiência:
/// - `Image.asset` com `cacheWidth` limitado e isolado em [RepaintBoundary];
/// - Pupila desenhada em [CustomPaint] + [RepaintBoundary] próprios, escutando
///   apenas o ponteiro e rodando animação curta somente enquanto se move (0 FPS
///   em repouso);
/// - Sem `saveLayer` para opacidade.
class MysticEyeWidget extends StatefulWidget {
  /// Proporção nativa do asset `assets/images/image.png` (`518×349`).
  static const double imageAspectRatio = 518.0 / 349.0;

  /// Centro normalizado da íris turquesa no asset `assets/images/image.png`.
  static const Offset irisCenterNormalized = Offset(0.450, 0.598);

  /// Inclinação do eixo longitudinal do olho em radianos (~ `-28.5°`).
  static const double eyeAxisAngleRad = -28.5 * math.pi / 180.0;

  /// Raio da pupila em fração da largura do widget.
  static const double pupilRadiusFactor = 0.049;

  /// Semieixo máximo de deslocamento ao longo do eixo principal do olho
  /// (fração da largura).
  static const double maxTravelMajorFactor = 0.084;

  /// Semieixo máximo de deslocamento perpendicular às pálpebras
  /// (fração da altura).
  static const double maxTravelMinorFactor = 0.056;

  final double width;
  final double opacity;
  final bool subtleGlow;
  final Offset? overrideTarget;

  const MysticEyeWidget({
    super.key,
    this.width = 120.0,
    this.opacity = 0.92,
    this.subtleGlow = true,
    this.overrideTarget,
  });

  /// Calcula o deslocamento local `(dx, dy)` da pupila a partir do vetor
  /// `(pointerGlobal - eyeCenterGlobal)` aplicando clamping elíptico inclinado
  /// ao eixo do olho para que a pupila nunca escape da área da íris/esclera.
  static Offset computeClampedPupilOffset({
    required Offset delta,
    required double width,
    required double height,
  }) {
    if (!delta.dx.isFinite ||
        !delta.dy.isFinite ||
        !width.isFinite ||
        !height.isFinite ||
        width <= 0 ||
        height <= 0) {
      return Offset.zero;
    }

    final dist = delta.distance;
    if (!dist.isFinite || dist < 0.001) {
      return Offset.zero;
    }

    final cosA = math.cos(eyeAxisAngleRad);
    final sinA = math.sin(eyeAxisAngleRad);

    // Projeta o vetor global para o referencial inclinado do olho (u = eixo
    // longo, v = perpendicular entre pálpebras).
    final u = delta.dx * cosA + delta.dy * sinA;
    final v = -delta.dx * sinA + delta.dy * cosA;

    final dirU = u / dist;
    final dirV = v / dist;

    final maxU = width * maxTravelMajorFactor;
    final maxV = height * maxTravelMinorFactor;

    final invLenSq =
        (dirU / maxU) * (dirU / maxU) + (dirV / maxV) * (dirV / maxV);
    final boundaryDist = invLenSq > 0 ? 1.0 / math.sqrt(invLenSq) : 0.0;

    final sensitivity = math.max(width * 1.5, 160.0);
    final rawT = (dist / sensitivity).clamp(0.0, 1.0);
    final magnitude = Curves.easeOutCubic.transform(rawT);

    final localU = dirU * boundaryDist * magnitude;
    final localV = dirV * boundaryDist * magnitude;

    // Rotaciona de volta para o espaço de coordenadas da tela/canvas.
    return Offset(
      localU * cosA - localV * sinA,
      localU * sinA + localV * cosA,
    );
  }

  @override
  State<MysticEyeWidget> createState() => _MysticEyeWidgetState();
}

class _MysticEyeWidgetState extends State<MysticEyeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glideController;
  final ValueNotifier<Offset> _pupilOffset = ValueNotifier<Offset>(Offset.zero);
  ValueListenable<Offset?>? _pointerListenable;

  Offset _fromOffset = Offset.zero;
  Offset _toOffset = Offset.zero;
  bool _pendingPostFrameSync = false;
  bool _pendingPostFrameSnap = false;
  bool _ambientAnimationsEnabled = true;

  double get _eyeHeight => widget.width / MysticEyeWidget.imageAspectRatio;

  void _syncInterpolatedOffset() {
    final t = Curves.easeOutCubic.transform(_glideController.value);
    _pupilOffset.value = Offset.lerp(_fromOffset, _toOffset, t) ?? _toOffset;
  }

  @override
  void initState() {
    super.initState();
    _glideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      value: 1.0,
    )..addListener(_syncInterpolatedOffset);
    if (widget.overrideTarget != null) {
      _schedulePostFrameTargetSync(snap: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ambientAnimationsEnabled = shouldAnimateAmbient(context);
    final nextListenable = MysticPointerScope.maybeOf(context);
    if (nextListenable != _pointerListenable) {
      _pointerListenable?.removeListener(_handlePointerChanged);
      _pointerListenable = nextListenable;
      _pointerListenable?.addListener(_handlePointerChanged);
      _schedulePostFrameTargetSync(snap: false);
    }
  }

  @override
  void didUpdateWidget(covariant MysticEyeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width) {
      _schedulePostFrameTargetSync(snap: widget.overrideTarget != null);
    } else if (oldWidget.overrideTarget != widget.overrideTarget) {
      _updateTarget(snap: widget.overrideTarget != null);
    }
  }

  @override
  void dispose() {
    _pointerListenable?.removeListener(_handlePointerChanged);
    _glideController.removeListener(_syncInterpolatedOffset);
    _glideController.dispose();
    _pupilOffset.dispose();
    super.dispose();
  }

  void _schedulePostFrameTargetSync({required bool snap}) {
    _pendingPostFrameSnap = _pendingPostFrameSnap || snap;
    if (_pendingPostFrameSync) return;
    _pendingPostFrameSync = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shouldSnap = _pendingPostFrameSnap;
      _pendingPostFrameSync = false;
      _pendingPostFrameSnap = false;
      if (!mounted) return;
      _updateTarget(snap: shouldSnap);
    });
  }

  void _handlePointerChanged() {
    if (!mounted || widget.overrideTarget != null) return;
    _updateTarget(snap: false);
  }

  void _updateTarget({required bool snap}) {
    if (!mounted) return;

    final targetGlobal = widget.overrideTarget ?? _pointerListenable?.value;
    Offset desired = Offset.zero;

    if (targetGlobal != null) {
      final renderObject = context.findRenderObject();
      if (renderObject is! RenderBox ||
          !renderObject.attached ||
          !renderObject.hasSize) {
        _schedulePostFrameTargetSync(snap: snap);
        return;
      }
      final size = renderObject.size;
      final irisLocal = Offset(
        size.width * MysticEyeWidget.irisCenterNormalized.dx,
        size.height * MysticEyeWidget.irisCenterNormalized.dy,
      );
      final eyeCenterGlobal = renderObject.localToGlobal(irisLocal);
      desired = MysticEyeWidget.computeClampedPupilOffset(
        delta: targetGlobal - eyeCenterGlobal,
        width: size.width,
        height: size.height,
      );
    }

    if ((desired - _toOffset).distanceSquared < 0.04 &&
        (!snap || (desired - _pupilOffset.value).distanceSquared < 0.04)) {
      return;
    }

    final animate = !snap && _ambientAnimationsEnabled;
    if (!animate) {
      _glideController.stop();
      _fromOffset = desired;
      _toOffset = desired;
      _glideController.value = 1.0;
      _pupilOffset.value = desired;
      return;
    }

    _fromOffset = _pupilOffset.value;
    _toOffset = desired;
    _glideController.duration = targetGlobal == null
        ? const Duration(milliseconds: 380)
        : const Duration(milliseconds: 110);
    _glideController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width;
    if (!width.isFinite || width <= 0) {
      return const SizedBox.shrink();
    }

    final height = _eyeHeight;
    final clampedOpacity =
        widget.opacity.isFinite ? widget.opacity.clamp(0.0, 1.0) : 0.0;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round().clamp(128, 518);

    final scleraWidth = width * 0.84;
    final scleraHeight = height * 0.34;
    final scleraLeft = (width * 0.435) - (scleraWidth * 0.5);
    final scleraTop = (height * 0.585) - (scleraHeight * 0.5);

    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (widget.subtleGlow) ...[
              // Aura mística suave para destacar os traços azuis e escuros sobre fundos noturnos.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.10, 0.16),
                      radius: 0.68,
                      colors: [
                        const Color(0xFF9EFFEE)
                            .withValues(alpha: 0.34 * clampedOpacity),
                        const Color(0xFF56B4FF)
                            .withValues(alpha: 0.18 * clampedOpacity),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.56, 1.0],
                    ),
                  ),
                ),
              ),
              // Esclera luminosa inclinada alinhada ao eixo do olho para garantir contraste nítido.
              Positioned(
                left: scleraLeft,
                top: scleraTop,
                width: scleraWidth,
                height: scleraHeight,
                child: Transform.rotate(
                  angle: MysticEyeWidget.eyeAxisAngleRad,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.elliptical(
                          scleraWidth * 0.5,
                          scleraHeight * 0.5,
                        ),
                      ),
                      gradient: RadialGradient(
                        radius: 0.72,
                        colors: [
                          const Color(0xFFF4FFFC)
                              .withValues(alpha: 0.72 * clampedOpacity),
                          const Color(0xFFD5FAF2)
                              .withValues(alpha: 0.48 * clampedOpacity),
                          const Color(0xFF7BEBD6)
                              .withValues(alpha: 0.14 * clampedOpacity),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.52, 0.82, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            RepaintBoundary(
              child: Image.asset(
                'assets/images/image.png',
                width: width,
                height: height,
                fit: BoxFit.contain,
                cacheWidth: cacheWidth,
                filterQuality: FilterQuality.medium,
                color: clampedOpacity < 0.999
                    ? Colors.white.withValues(alpha: clampedOpacity)
                    : null,
                colorBlendMode:
                    clampedOpacity < 0.999 ? BlendMode.modulate : null,
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _MysticPupilPainter(
                    opacity: clampedOpacity,
                    pupilOffset: _pupilOffset,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MysticPupilPainter extends CustomPainter {
  final double opacity;
  final ValueListenable<Offset> pupilOffset;

  final Paint _haloPaint = Paint()..style = PaintingStyle.fill;
  final Paint _pupilPaint = Paint()..style = PaintingStyle.fill;
  final Paint _rimPaint = Paint()..style = PaintingStyle.stroke;
  final Paint _glintPaint = Paint()..style = PaintingStyle.fill;
  final Paint _subGlintPaint = Paint()..style = PaintingStyle.fill;

  _MysticPupilPainter({
    required this.opacity,
    required this.pupilOffset,
  }) : super(repaint: pupilOffset);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4 || size.height <= 4 || opacity <= 0.0) return;

    final irisCenter = Offset(
      size.width * MysticEyeWidget.irisCenterNormalized.dx,
      size.height * MysticEyeWidget.irisCenterNormalized.dy,
    );
    final pupilCenter = irisCenter + pupilOffset.value;
    final radius = (size.width * MysticEyeWidget.pupilRadiusFactor)
        .clamp(2.5, size.height * 0.22);

    // Halo escuro suave para destacar a pupila sobre a íris turquesa e esclera.
    _haloPaint.color = const Color(0xFF040912).withValues(alpha: 0.34 * opacity);
    canvas.drawCircle(pupilCenter, radius * 1.26, _haloPaint);

    // Bola preta principal da pupila.
    _pupilPaint.color = const Color(0xFF06050A).withValues(alpha: 0.98 * opacity);
    canvas.drawCircle(pupilCenter, radius, _pupilPaint);

    // Leve contorno interno turquesa para fundir organicamente na íris.
    _rimPaint
      ..color = const Color(0xFF5BF5D6).withValues(alpha: 0.28 * opacity)
      ..strokeWidth = (radius * 0.14).clamp(0.6, 1.8);
    canvas.drawCircle(pupilCenter, radius * 0.88, _rimPaint);

    // Mini brilho especular branco (catchlight) para dar vida ao olhar.
    _glintPaint.color = Colors.white.withValues(alpha: 0.94 * opacity);
    canvas.drawCircle(
      pupilCenter + Offset(-radius * 0.32, -radius * 0.34),
      (radius * 0.25).clamp(0.8, 3.6),
      _glintPaint,
    );

    // Micro-reflexo secundário turquesa claro no lado oposto.
    _subGlintPaint.color =
        const Color(0xFFA8FFEE).withValues(alpha: 0.62 * opacity);
    canvas.drawCircle(
      pupilCenter + Offset(radius * 0.26, radius * 0.28),
      (radius * 0.11).clamp(0.45, 1.8),
      _subGlintPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MysticPupilPainter oldDelegate) {
    return oldDelegate.opacity != opacity;
  }
}
