import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Carta individual do catálogo central 2×4 do Deck Composer (Regra A4).
///
/// - Toque simples (`onTap`): abre o modal de inspeção ampliada (`CardZoomModal`).
/// - Arrasto (`LongPressDraggable`, 180ms): arrasta miniatura estilizada até a
///   zona do deck (`DragTarget<DeckCatalogCard>`) para adicionar 1 cópia.
/// - Botão auxiliar no rodapé (`Selecionar carta`): seleciona a carta para o
///   botão `Vender carta` sem conflitar com o zoom nem com o drag.
class CatalogCardTile extends StatefulWidget {
  final DeckCatalogCard card;
  final bool isSelected;
  final int copiesInDeck;
  final VoidCallback onTap;
  final VoidCallback onSelect;

  const CatalogCardTile({
    super.key,
    required this.card,
    required this.isSelected,
    required this.copiesInDeck,
    required this.onTap,
    required this.onSelect,
  });

  @override
  State<CatalogCardTile> createState() => _CatalogCardTileState();
}

class _CatalogCardTileState extends State<CatalogCardTile> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final maxForDeck = widget.card.isOnePerBattle ? 1 : 3;
    final capped = widget.copiesInDeck >= widget.card.ownedCopies ||
        widget.copiesInDeck >= maxForDeck;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final artCacheWidth = (110.w * dpr).round().clamp(120, 360);

    return Column(
      children: [
        Expanded(
          child: LongPressDraggable<DeckCatalogCard>(
            delay: const Duration(milliseconds: 180),
            data: widget.card,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedbackOffset: Offset(-34.w, -48.r),
            feedback: _DraggedCardMiniature(
              card: widget.card,
              cacheWidth: (80.w * dpr).round().clamp(96, 256),
            ),
            childWhenDragging: _DraggingCardPlaceholder(
              card: widget.card,
              cacheWidth: artCacheWidth,
            ),
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: GestureDetector(
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) {
                  setState(() => _isPressed = false);
                  widget.onTap();
                },
                onTapCancel: () => setState(() => _isPressed = false),
                child: AnimatedScale(
                  scale: _isPressed ? 0.95 : (_isHovered ? 1.03 : 1.0),
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6D4B8C),
                      borderRadius: BorderRadius.circular(7.r),
                      border: Border.all(
                        color: widget.isSelected
                            ? const Color(0xFF4DFFBE)
                            : (_isHovered
                                ? Colors.white
                                : const Color(0xCCFFFFFF)),
                        width: widget.isSelected ? 1.6 : 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.isSelected
                              ? const Color(0x5533E8B2)
                              : const Color(0x88090514),
                          blurRadius: widget.isSelected ? 14 : 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/welcome_card.png',
                            fit: BoxFit.cover,
                            cacheWidth: artCacheWidth,
                            filterQuality: FilterQuality.medium,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.45, 1.0],
                                colors: [
                                  const Color(0x99160E2E),
                                  Color(capped ? 0x55160E2E : 0x22160E2E),
                                  const Color(0xCC160E2E),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(5.r),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 17.r,
                                      height: 17.r,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xE6160E2E),
                                        borderRadius:
                                            BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: const Color(0xCC54C2FF),
                                          width: AppStroke.hairline,
                                        ),
                                      ),
                                      child: Text(
                                        '${widget.card.manaCost}',
                                        style: AppTypography.stat(
                                          size: 9,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: Container(
                                        height: 15.r,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 4.w,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: const Color(0xE6160E2E),
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                          border: Border.all(
                                            color: widget.card.statChipColor
                                                .withValues(alpha: 0.80),
                                            width: AppStroke.hairline,
                                          ),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            widget.card.statChipText,
                                            maxLines: 1,
                                            style: AppTypography.uiBold(
                                              size: 7.5,
                                              color: widget.card.statChipColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElementMedallionRow(
                                      assetPaths: widget.card.elementAssetPaths,
                                      size: 14,
                                      gap: 2.5,
                                      showGlow: true,
                                      glowColor: widget.card.statChipColor
                                          .withValues(alpha: 0.40),
                                    ),
                                    SizedBox(height: 3.r),
                                    Text(
                                      widget.card.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: AppTypography.uiBold(
                                        size: 8.5,
                                        color: Colors.white,
                                      ).copyWith(
                                        shadows: const [
                                          Shadow(
                                            color: Color(0xCC000000),
                                            blurRadius: 3,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
        ),
        SizedBox(height: 2.r),

        //? Rodapé: quantidade possuída + chip discreto de seleção para venda
        SizedBox(
          height: 17.r,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '×${widget.card.ownedCopies}',
                style: AppTypography.bubbleButton(
                  size: 10,
                  color: capped ? const Color(0xCCFFE169) : Colors.white,
                ).copyWith(
                  shadows: const [
                    Shadow(
                      color: Color(0xCC090514),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 5.w),
              _SelectForSaleChip(
                isSelected: widget.isSelected,
                onTap: widget.onSelect,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectForSaleChip extends StatefulWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectForSaleChip({
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SelectForSaleChip> createState() => _SelectForSaleChipState();
}

class _SelectForSaleChipState extends State<_SelectForSaleChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.isSelected;

    return Tooltip(
      message: 'Selecionar carta',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 17.r,
            height: 16.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0x4433E8B2)
                  : Color(_isHovered ? 0x99352463 : 0x801A1038),
              borderRadius: BorderRadius.circular(4.5.r),
              border: Border.all(
                color: selected
                    ? const Color(0xEEFFE169)
                    : Colors.white.withValues(alpha: _isHovered ? 0.55 : 0.28),
                width: selected ? 1.15 : AppStroke.hairline,
              ),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x5533E8B2),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              selected ? AppIcons.check : AppIcons.coins,
              size: 9.5.r,
              color: selected
                  ? const Color(0xFFFFE169)
                  : const Color(0xFFD8D0EC),
            ),
          ),
        ),
      ),
    );
  }
}

/// Miniatura mágica flutuante exibida sob o ponteiro durante o Drag & Drop.
class _DraggedCardMiniature extends StatelessWidget {
  final DeckCatalogCard card;
  final int cacheWidth;

  const _DraggedCardMiniature({
    required this.card,
    required this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    final statSummary = card.damageText != '—' && card.damageText.isNotEmpty
        ? '${card.damageText} · ${card.lifeText}'
        : card.statChipText;

    return Material(
      color: Colors.transparent,
      child: Transform.rotate(
        angle: -5.0 * math.pi / 180.0,
        child: Container(
          width: 68.w,
          height: 96.r,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: const Color(0xFFFFE169),
              width: 1.8,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x88E35BC0),
                blurRadius: 16,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Color(0x66FFE169),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6.5.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/welcome_card.png',
                  fit: BoxFit.cover,
                  cacheWidth: cacheWidth,
                  filterQuality: FilterQuality.medium,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x99160E2E),
                        Color(0x33160E2E),
                        Color(0xDD160E2E),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(4.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 15.r,
                            height: 15.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xEE160E2E),
                              borderRadius: BorderRadius.circular(4.r),
                              border: Border.all(
                                color: const Color(0xFF54C2FF),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Text(
                              '${card.manaCost}',
                              style: AppTypography.stat(
                                size: 8,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (card.elementAssetPaths.isNotEmpty)
                            ElementMedallionBadge(
                              assetPath: card.elementAssetPaths.first,
                              size: 13.5,
                              borderWidth: 1.0,
                              glowColor: const Color(0x88FFE169),
                            ),
                        ],
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            card.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTypography.uiBold(
                              size: 7.5,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 2.r),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.r,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xDD160E2E),
                              borderRadius: BorderRadius.circular(3.5.r),
                              border: Border.all(
                                color: card.statChipColor.withValues(
                                  alpha: 0.85,
                                ),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                statSummary,
                                maxLines: 1,
                                style: AppTypography.uiBold(
                                  size: 6.5,
                                  color: card.statChipColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fantasma translúcido com borda tracejada exibido na posição original
/// enquanto a carta está sendo arrastada.
class _DraggingCardPlaceholder extends StatelessWidget {
  final DeckCatalogCard card;
  final int cacheWidth;

  const _DraggingCardPlaceholder({
    required this.card,
    required this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedDragGhostPainter(
        radius: 7.r,
        color: const Color(0xCCFFE169),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                const Color(0xBB140C29),
                BlendMode.srcATop,
              ),
              child: Image.asset(
                'assets/images/welcome_card.png',
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                filterQuality: FilterQuality.low,
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.sparkles,
                    size: 16.r,
                    color: const Color(0xCCFFE169),
                  ),
                  SizedBox(height: 3.r),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.uiBold(
                        size: 7.5,
                        color: Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedDragGhostPainter extends CustomPainter {
  final double radius;
  final Color color;

  const _DashedDragGhostPainter({
    required this.radius,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      Radius.circular(radius),
    );
    final source = Path()..addRRect(rrect);
    final dashed = Path();
    const dash = 5.0;
    const gap = 3.5;

    for (final PathMetric metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += dash + gap;
      }
    }

    canvas.drawPath(
      dashed,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _DashedDragGhostPainter oldDelegate) {
    return oldDelegate.radius != radius || oldDelegate.color != color;
  }
}
