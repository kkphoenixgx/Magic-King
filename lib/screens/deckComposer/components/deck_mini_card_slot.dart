import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';

/// Slot individual da grade visual 6×N de miniaturas do deck (preenchido com
/// miniatura clicável para remover, ou vazio com borda tracejada sutil).
class DeckMiniCardSlot extends StatefulWidget {
  final DeckCatalogCard? card;
  final int slotIndex;
  final bool isOverLimit;
  final VoidCallback? onRemove;

  const DeckMiniCardSlot({
    super.key,
    required this.card,
    required this.slotIndex,
    this.isOverLimit = false,
    this.onRemove,
  });

  @override
  State<DeckMiniCardSlot> createState() => _DeckMiniCardSlotState();
}

class _DeckMiniCardSlotState extends State<DeckMiniCardSlot> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    if (card == null) {
      return CustomPaint(
        painter: _DashedSlotBorderPainter(
          radius: 4.r,
          color: Colors.white.withValues(alpha: 0.22),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0x77120B24),
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
      );
    }

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final thumbCacheWidth = (42.w * dpr).round().clamp(48, 128);

    return Tooltip(
      message: '${card.name} (M${card.manaCost}) · Toque para remover',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onRemove,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<String>('${widget.slotIndex}_${card.id}'),
            tween: Tween<double>(begin: 0.76, end: 1.0),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutBack,
            builder: (context, popScale, child) {
              return Transform.scale(
                scale: popScale,
                child: child,
              );
            },
            child: AnimatedScale(
              scale: _isHovered ? 1.07 : 1.0,
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOutBack,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4.r),
                  border: Border.all(
                    color: widget.isOverLimit
                        ? const Color(0xFFFF6B81)
                        : (_isHovered
                            ? const Color(0xFFFF8599)
                            : const Color(0xBBFFFFFF)),
                    width: widget.isOverLimit || _isHovered ? 1.2 : 0.9,
                  ),
                  boxShadow: _isHovered
                      ? const [
                          BoxShadow(
                            color: Color(0x55FF6B81),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3.2.r),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/welcome_card.png',
                        fit: BoxFit.cover,
                        cacheWidth: thumbCacheWidth,
                        filterQuality: FilterQuality.medium,
                      ),
                      //? Barra sutil na base indicando a cor da carta/chip
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: 3.r,
                          color: card.statChipColor.withValues(alpha: 0.85),
                        ),
                      ),
                      if (_isHovered)
                        Container(
                          color: const Color(0x66D93B58),
                          alignment: Alignment.center,
                          child: Text(
                            '×',
                            style: AppTypography.uiBold(
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter de borda tracejada com cache estático de [Path] (P2.1), evitando
/// recomputar métricas a cada slot vazio na grade 6×N.
class _DashedSlotBorderPainter extends CustomPainter {
  static const int _maxCachedPaths = 64;
  static final Map<(int, int, int), Path> _dashedPathCache = {};
  static final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  final double radius;
  final Color color;

  const _DashedSlotBorderPainter({
    required this.radius,
    required this.color,
  });

  static Path _resolveDashedPath(Size size, double radius) {
    final key = (
      (size.width * 2).round(),
      (size.height * 2).round(),
      (radius * 10).round(),
    );
    final cached = _dashedPathCache[key];
    if (cached != null) return cached;

    if (_dashedPathCache.length >= _maxCachedPaths) {
      _dashedPathCache.clear();
    }

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Radius.circular(radius),
    );
    final source = Path()..addRRect(rrect);
    final dashed = Path();

    const dash = 3.0;
    const gap = 3.0;
    for (final PathMetric metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += dash + gap;
      }
    }

    _dashedPathCache[key] = dashed;
    return dashed;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    _strokePaint.color = color;
    canvas.drawPath(_resolveDashedPath(size, radius), _strokePaint);
  }

  @override
  bool shouldRepaint(covariant _DashedSlotBorderPainter oldDelegate) {
    return oldDelegate.radius != radius || oldDelegate.color != color;
  }
}
