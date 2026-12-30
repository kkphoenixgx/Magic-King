import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Paginador mágico estilo Grimório com virada de página 3D (`rotateY`),
/// setas laterais ornamentadas, swipe horizontal e explosão de estrelas
/// mágicas sem alocações por frame.
class MagicBookPageTurner extends StatefulWidget {
  final int currentPage;
  final int totalPages;
  final int pageTurnDirection;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final Widget child;

  const MagicBookPageTurner({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.pageTurnDirection,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.child,
  });

  @override
  State<MagicBookPageTurner> createState() => _MagicBookPageTurnerState();
}

class _MagicBookPageTurnerState extends State<MagicBookPageTurner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleBurstController;
  int _lastBurstDirection = 1;

  @override
  void initState() {
    super.initState();
    _sparkleBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant MagicBookPageTurner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPage != widget.currentPage) {
      if (widget.pageTurnDirection == 0) {
        // Alteração de filtro: fade suave sem explosão de faíscas
        _sparkleBurstController.stop();
        _sparkleBurstController.value = 0.0;
      } else {
        _lastBurstDirection = widget.pageTurnDirection;
        _sparkleBurstController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _sparkleBurstController.dispose();
    super.dispose();
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    if (velocity < -180.0) {
      widget.onNextPage?.call();
    } else if (velocity > 180.0) {
      widget.onPreviousPage?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canGoPrev = widget.onPreviousPage != null && widget.currentPage > 0;
    final canGoNext = widget.onNextPage != null &&
        widget.currentPage < math.max(1, widget.totalPages) - 1;
    final safeTotal = math.max(1, widget.totalPages);
    final safeCurrent = widget.currentPage.clamp(0, safeTotal - 1);

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _GrimoirePageArrowButton(
                tooltip: 'Página anterior',
                icon: LucideIcons.chevronLeft,
                enabled: canGoPrev,
                onTap: canGoPrev ? widget.onPreviousPage : null,
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: _handleHorizontalDragEnd,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      //? Animação 3D de virada de página do Grimório
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 360),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          if (widget.pageTurnDirection == 0) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          }
                          return _BookPageFlipTransition(
                            animation: animation,
                            isIncoming:
                                child.key == ValueKey<int>(safeCurrent),
                            direction: widget.pageTurnDirection,
                            child: child,
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey<int>(safeCurrent),
                          child: widget.child,
                        ),
                      ),

                      //? Explosão de estrelas e poeira mágica na dobra da página
                      Positioned.fill(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _MagicPageSparklesPainter(
                                progress: _sparkleBurstController,
                                direction: _lastBurstDirection,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 5.w),
              _GrimoirePageArrowButton(
                tooltip: 'Próxima página',
                icon: AppIcons.chevronRight,
                enabled: canGoNext,
                onTap: canGoNext ? widget.onNextPage : null,
              ),
            ],
          ),
        ),
        SizedBox(height: 4.r),

        //? Indicador ornamentado do Grimório: Pág. 1 / 2
        _GrimoirePageIndicator(
          currentPage: safeCurrent,
          totalPages: safeTotal,
        ),
      ],
    );
  }
}

class _BookPageFlipTransition extends StatelessWidget {
  final Animation<double> animation;
  final bool isIncoming;
  final int direction;
  final Widget child;

  const _BookPageFlipTransition({
    required this.animation,
    required this.isIncoming,
    required this.direction,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, builtChild) {
        final t = animation.value;
        final foldProgress = 1.0 - t;
        final sign = direction >= 0 ? 1.0 : -1.0;

        final angle = isIncoming
            ? sign * (math.pi * 0.34) * foldProgress
            : -sign * (math.pi * 0.38) * foldProgress;

        final alignment = isIncoming
            ? (direction >= 0 ? Alignment.centerRight : Alignment.centerLeft)
            : (direction >= 0 ? Alignment.centerLeft : Alignment.centerRight);

        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(angle);

        final shadowAlpha = (foldProgress * 0.36).clamp(0.0, 0.36);

        return FadeTransition(
          opacity: animation,
          child: Transform(
            alignment: alignment,
            transform: matrix,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ?builtChild,
                if (shadowAlpha > 0.01)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        gradient: LinearGradient(
                          begin: direction >= 0
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          end: direction >= 0
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          colors: [
                            const Color(0xFF090514)
                                .withValues(alpha: shadowAlpha),
                            const Color(0xFFFFE169)
                                .withValues(alpha: shadowAlpha * 0.25),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.28, 1.0],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GrimoirePageArrowButton extends StatefulWidget {
  final String tooltip;
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;

  const _GrimoirePageArrowButton({
    required this.tooltip,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_GrimoirePageArrowButton> createState() =>
      _GrimoirePageArrowButtonState();
}

class _GrimoirePageArrowButtonState extends State<_GrimoirePageArrowButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: enabled
              ? (_) {
                  setState(() => _isPressed = false);
                  widget.onTap?.call();
                }
              : null,
          onTapCancel:
              enabled ? () => setState(() => _isPressed = false) : null,
          child: AnimatedScale(
            scale: _isPressed ? 0.92 : (_isHovered && enabled ? 1.06 : 1.0),
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22.w,
              height: 68.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: enabled
                      ? (_isHovered
                          ? const [Color(0xE63D2775), Color(0xEB22144A)]
                          : const [Color(0xCC2C1D59), Color(0xDD1A1038)])
                      : const [Color(0x551A1133), Color(0x66120B24)],
                ),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: enabled
                      ? (_isHovered
                          ? const Color(0xEEFFE169)
                          : const Color(0x88DF9EFF))
                      : Colors.white.withValues(alpha: 0.14),
                  width: enabled ? 1.15 : AppStroke.hairline,
                ),
                boxShadow: enabled && _isHovered
                    ? const [
                        BoxShadow(
                          color: Color(0x55FFE169),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.sparkles,
                    size: 7.r,
                    color: enabled
                        ? const Color(0xCCFFE169)
                        : Colors.white.withValues(alpha: 0.18),
                  ),
                  SizedBox(height: 3.r),
                  Icon(
                    widget.icon,
                    size: 14.r,
                    color: enabled
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.28),
                  ),
                  SizedBox(height: 3.r),
                  Icon(
                    AppIcons.sparkles,
                    size: 7.r,
                    color: enabled
                        ? const Color(0xAA33E8B2)
                        : Colors.white.withValues(alpha: 0.18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GrimoirePageIndicator extends StatelessWidget {
  final int currentPage;
  final int totalPages;

  const _GrimoirePageIndicator({
    required this.currentPage,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    const maxVisibleDots = 6;
    final visibleDots = math.min(totalPages, maxVisibleDots);
    final windowStart = totalPages <= maxVisibleDots
        ? 0
        : (currentPage - (maxVisibleDots ~/ 2))
            .clamp(0, totalPages - maxVisibleDots);

    return Container(
      height: 18.r,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: const Color(0xB8191036),
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(
          color: const Color(0x44DF9EFF),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.story,
            size: 10.r,
            color: const Color(0xFFFFE169),
          ),
          SizedBox(width: 5.w),
          Text(
            'Pág. ${currentPage + 1} / $totalPages',
            style: AppTypography.uiBold(
              size: 9,
              color: const Color(0xFFF3ECFF),
            ),
          ),
          SizedBox(width: 6.w),
          for (var pageIndex = windowStart;
              pageIndex < windowStart + visibleDots;
              pageIndex++) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: pageIndex == currentPage ? 10.w : 4.r,
              height: 4.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3.r),
                color: pageIndex == currentPage
                    ? const Color(0xFFFFE169)
                    : Colors.white.withValues(alpha: 0.28),
              ),
            ),
            if (pageIndex < windowStart + visibleDots - 1) SizedBox(width: 3.w),
          ],
          SizedBox(width: 4.w),
          Icon(
            AppIcons.sparkles,
            size: 9.r,
            color: const Color(0xFF33E8B2),
          ),
        ],
      ),
    );
  }
}

/// Semente imutável de partícula mágica disparada ao virar a página do Grimório.
class _SparkleParticleSeed {
  final double yFraction;
  final double driftX;
  final double driftY;
  final double maxRadius;
  final double delay;
  final Color color;
  final bool isStar;

  const _SparkleParticleSeed({
    required this.yFraction,
    required this.driftX,
    required this.driftY,
    required this.maxRadius,
    required this.delay,
    required this.color,
    required this.isStar,
  });
}

/// Painter dedicado à explosão de estrelas de 4 pontas e poeira mágica na dobra
/// da página, reutilizando [Paint] e [Path] para zero alocações por frame.
class _MagicPageSparklesPainter extends CustomPainter {
  final Animation<double> progress;
  final int direction;

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _haloPaint = Paint()..style = PaintingStyle.fill;
  final Path _starPath = Path();

  static const List<_SparkleParticleSeed> _seeds = [
    _SparkleParticleSeed(
      yFraction: 0.14,
      driftX: 52,
      driftY: -22,
      maxRadius: 6.2,
      delay: 0.0,
      color: Color(0xFFFFE169),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.24,
      driftX: -38,
      driftY: -18,
      maxRadius: 4.8,
      delay: 0.04,
      color: Color(0xFF33E8B2),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.34,
      driftX: 68,
      driftY: -8,
      maxRadius: 5.4,
      delay: 0.06,
      color: Color(0xFFDF9EFF),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.44,
      driftX: -48,
      driftY: 12,
      maxRadius: 6.5,
      delay: 0.02,
      color: Color(0xFFFFE169),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.54,
      driftX: 64,
      driftY: 14,
      maxRadius: 5.0,
      delay: 0.08,
      color: Color(0xFF33E8B2),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.66,
      driftX: -54,
      driftY: 20,
      maxRadius: 5.6,
      delay: 0.05,
      color: Color(0xFFDF9EFF),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.78,
      driftX: 46,
      driftY: 24,
      maxRadius: 6.0,
      delay: 0.03,
      color: Color(0xFFFFE169),
      isStar: true,
    ),
    _SparkleParticleSeed(
      yFraction: 0.88,
      driftX: -34,
      driftY: 18,
      maxRadius: 4.5,
      delay: 0.09,
      color: Color(0xFF33E8B2),
      isStar: true,
    ),
    //? Poeira luminosa complementar
    _SparkleParticleSeed(
      yFraction: 0.19,
      driftX: 28,
      driftY: -30,
      maxRadius: 2.3,
      delay: 0.05,
      color: Color(0xFFFFFFFF),
      isStar: false,
    ),
    _SparkleParticleSeed(
      yFraction: 0.39,
      driftX: 44,
      driftY: 6,
      maxRadius: 2.6,
      delay: 0.10,
      color: Color(0xFFFFE169),
      isStar: false,
    ),
    _SparkleParticleSeed(
      yFraction: 0.50,
      driftX: -32,
      driftY: -10,
      maxRadius: 2.2,
      delay: 0.07,
      color: Color(0xFF33E8B2),
      isStar: false,
    ),
    _SparkleParticleSeed(
      yFraction: 0.62,
      driftX: 36,
      driftY: 22,
      maxRadius: 2.5,
      delay: 0.11,
      color: Color(0xFFDF9EFF),
      isStar: false,
    ),
    _SparkleParticleSeed(
      yFraction: 0.74,
      driftX: -26,
      driftY: -14,
      maxRadius: 2.1,
      delay: 0.08,
      color: Color(0xFFFFFFFF),
      isStar: false,
    ),
    _SparkleParticleSeed(
      yFraction: 0.84,
      driftX: 50,
      driftY: -6,
      maxRadius: 2.4,
      delay: 0.12,
      color: Color(0xFFFFE169),
      isStar: false,
    ),
  ];

  _MagicPageSparklesPainter({
    required this.progress,
    required this.direction,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0.001 || t >= 0.999 || size.width <= 0 || size.height <= 0) {
      return;
    }

    //? Linha de dobra percorre a largura da página na direção da virada
    final foldX = direction >= 0
        ? size.width * (1.0 - t)
        : size.width * t;

    for (var i = 0; i < _seeds.length; i++) {
      final seed = _seeds[i];
      final localT = ((t - seed.delay) / (1.0 - seed.delay)).clamp(0.0, 1.0);
      if (localT <= 0.0) continue;

      final eased = Curves.easeOutCubic.transform(localT);
      final alpha = math.sin(localT * math.pi).clamp(0.0, 1.0);
      if (alpha <= 0.01) continue;

      final cx = foldX + (seed.driftX * (direction >= 0 ? 1.0 : -1.0) * eased);
      final cy = (size.height * seed.yFraction) + (seed.driftY * eased);
      final radius = seed.maxRadius * (0.45 + 0.65 * math.sin(localT * math.pi));

      if (seed.isStar) {
        _haloPaint.color = seed.color.withValues(alpha: alpha * 0.28);
        canvas.drawCircle(Offset(cx, cy), radius * 1.45, _haloPaint);

        _fillPaint.color = seed.color.withValues(alpha: alpha * 0.92);
        _drawFourPointStar(
          canvas: canvas,
          cx: cx,
          cy: cy,
          radius: radius,
          rotation: localT * math.pi * 0.6,
        );
      } else {
        _fillPaint.color = seed.color.withValues(alpha: alpha * 0.85);
        canvas.drawCircle(Offset(cx, cy), radius, _fillPaint);
      }
    }
  }

  void _drawFourPointStar({
    required Canvas canvas,
    required double cx,
    required double cy,
    required double radius,
    required double rotation,
  }) {
    final inner = radius * 0.34;
    _starPath.reset();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : inner;
      final angle = rotation + (i * math.pi / 4) - (math.pi / 2);
      final px = cx + math.cos(angle) * r;
      final py = cy + math.sin(angle) * r;
      if (i == 0) {
        _starPath.moveTo(px, py);
      } else {
        _starPath.lineTo(px, py);
      }
    }
    _starPath.close();
    canvas.drawPath(_starPath, _fillPaint);
  }

  @override
  bool shouldRepaint(covariant _MagicPageSparklesPainter oldDelegate) {
    return oldDelegate.direction != direction ||
        oldDelegate.progress != progress;
  }
}
