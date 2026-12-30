import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_deck_pile_widget.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';

/// Camada 5 da `FieldScreen`: Gaveta sólida do Ciclo Temporal (Cemitério) com
/// 6 colunas romanas (`I`–`VI`), slot auxiliar `T>6 · +N` e ações `DUB` /
/// `dub all` (`RF-UI-10`).
///
/// Desliza suavemente da direita (`240ms easeOutCubic`), sem glassmorphism,
/// com scrim clicável para fechar, aba acoplada `> FECHAR` e suporte a arrasto
/// para a direita.
class FieldCycleDrawerPartial extends StatefulWidget {
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const FieldCycleDrawerPartial({
    super.key,
    required this.service,
    required this.onInspectCard,
  });

  @override
  State<FieldCycleDrawerPartial> createState() =>
      _FieldCycleDrawerPartialState();
}

class _FieldCycleDrawerPartialState extends State<FieldCycleDrawerPartial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideCurve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: widget.service.isCycleDrawerOpen ? 1.0 : 0.0,
    );
    _slideCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    widget.service.addListener(_syncDrawerAnimation);
  }

  @override
  void didUpdateWidget(covariant FieldCycleDrawerPartial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_syncDrawerAnimation);
      widget.service.addListener(_syncDrawerAnimation);
      _syncDrawerAnimation();
    }
  }

  void _syncDrawerAnimation() {
    if (!mounted) return;
    if (widget.service.isCycleDrawerOpen) {
      if (_controller.status != AnimationStatus.forward &&
          _controller.value < 1.0) {
        _controller.forward();
      }
    } else {
      if (_controller.status != AnimationStatus.reverse &&
          _controller.value > 0.0) {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_syncDrawerAnimation);
    _controller.dispose();
    super.dispose();
  }

  void _closeDrawer() {
    widget.service.setCycleDrawerOpen(false);
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if ((details.primaryVelocity ?? 0.0) > 220) {
      _closeDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final drawerWidth =
        m.viewportSize.width * (m.isPortrait ? 0.88 : 0.52);
    final closeTabWidth = m.r(m.isPortrait ? 30 : 34);

    return AnimatedBuilder(
      animation: Listenable.merge([_controller, widget.service]),
      builder: (context, _) {
        if (_controller.isDismissed && !widget.service.isCycleDrawerOpen) {
          return const SizedBox.shrink();
        }

        final t = _slideCurve.value;
        final isInteractive = widget.service.isCycleDrawerOpen;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Scrim escurecido clicável para fechar
            IgnorePointer(
              ignoring: !isInteractive,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeDrawer,
                child: ColoredBox(
                  color: Color.fromRGBO(6, 3, 14, 0.58 * t),
                ),
              ),
            ),

            // Gaveta sólida + aba > FECHAR acoplada deslizando da direita
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: math.min(
                m.viewportSize.width,
                drawerWidth + closeTabWidth,
              ),
              child: FractionalTranslation(
                translation: Offset(1.0 - t, 0.0),
                child: RepaintBoundary(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragEnd: _handleHorizontalDragEnd,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Aba lateral esquerda > FECHAR
                        Center(
                          child: _CycleCloseTab(
                            width: closeTabWidth,
                            onTap: _closeDrawer,
                          ),
                        ),
                        // Painel principal sólido do Ciclo Temporal
                        Expanded(
                          child: _CycleDrawerPanel(
                            service: widget.service,
                            onInspectCard: widget.onInspectCard,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CycleCloseTab extends StatelessWidget {
  final double width;
  final VoidCallback onTap;

  const _CycleCloseTab({
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Tooltip(
      message: 'Fechar Ciclo Temporal',
      child: Semantics(
        button: true,
        label: 'Fechar Ciclo Temporal',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: width,
              height: m.r(m.isPortrait ? 90 : 94),
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.3,
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(m.r(10)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: m.r(3),
                vertical: m.r(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: m.r(12),
                    height: m.r(12),
                    child: CustomPaint(
                      painter: _ChevronRightPainter(
                        color: Colors.white,
                        strokeWidth: (2.2 * m.scaleMin).clamp(1.6, 3.0),
                      ),
                    ),
                  ),
                  SizedBox(height: m.r(8)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'FECHAR',
                      style: FieldTypography.ui(
                        m,
                        size: 7.4,
                        fontWeight: FontWeight.w700,
                        color: FieldColors.goldHighlight,
                      ),
                    ),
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

class _CycleDrawerPanel extends StatelessWidget {
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _CycleDrawerPanel({
    required this.service,
    required this.onInspectCard,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return FieldSolidPanel(
      color: FieldColors.panelSurface,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.4,
      borderRadius: BorderRadius.horizontal(
        left: Radius.circular(m.r(14)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Cabeçalho sólido
          _CycleHeader(
            opponentCount: service.opponentCycleCount,
            playerCount: service.playerCycleCount,
          ),
          Container(
            height: (2.0 * m.scaleMin).clamp(1.5, 2.6),
            color: FieldColors.inkOutline,
          ),
          // Corpo: 6 colunas romanas I..VI (Oponente cima / Você baixo)
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                m.r(m.isPortrait ? 8 : 12),
                m.r(m.isPortrait ? 10 : 12),
                m.r(m.isPortrait ? 8 : 12),
                m.r(6),
              ),
              child: _CycleRomanGrid(
                service: service,
                onInspectCard: onInspectCard,
              ),
            ),
          ),
          // Rodapé: instrução + CTA dub all + slot T>6 · +N
          _CycleFooter(
            service: service,
            onInspectCard: onInspectCard,
          ),
        ],
      ),
    );
  }
}

class _CycleHeader extends StatelessWidget {
  final int opponentCount;
  final int playerCount;

  const _CycleHeader({
    required this.opponentCount,
    required this.playerCount,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return ColoredBox(
      color: FieldColors.panelSurfaceDeep,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: m.r(m.isPortrait ? 12 : 16),
          vertical: m.r(m.isPortrait ? 10 : 11),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'CICLO TEMPORAL (CEMITÉRIO)',
                      maxLines: 1,
                      style: FieldTypography.title(
                        m,
                        size: m.isPortrait ? 14.5 : 16.5,
                        color: FieldColors.creamText,
                      ),
                    ),
                  ),
                  SizedBox(height: m.r(2.5)),
                  Text(
                    'Oponente (cima) · Você (baixo)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FieldTypography.ui(
                      m,
                      size: m.isPortrait ? 9.2 : 9.8,
                      fontWeight: FontWeight.w500,
                      color: FieldColors.mutedLavender,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: m.r(8)),
            _HeaderCountPill(
              value: opponentCount,
              fillColor: FieldColors.opponentFill,
              accentColor: FieldColors.opponentAccent,
            ),
            SizedBox(width: m.r(6)),
            _HeaderCountPill(
              value: playerCount,
              fillColor: FieldColors.playerFill,
              accentColor: FieldColors.playerAccent,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCountPill extends StatelessWidget {
  final int value;
  final Color fillColor;
  final Color accentColor;

  const _HeaderCountPill({
    required this.value,
    required this.fillColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return FieldSolidPanel(
      width: m.r(m.isPortrait ? 30 : 34),
      height: m.r(m.isPortrait ? 24 : 26),
      color: fillColor,
      borderColor: FieldColors.inkOutline,
      borderWidth: 1.8,
      innerAccentBorder: accentColor.withValues(alpha: 0.45),
      innerAccentWidth: 0.9,
      borderRadius: BorderRadius.circular(m.r(6.5)),
      boxShadow: const [],
      alignment: Alignment.center,
      child: Text(
        '$value',
        style: FieldTypography.ui(
          m,
          size: m.isPortrait ? 11.5 : 12.2,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _CycleRomanGrid extends StatelessWidget {
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _CycleRomanGrid({
    required this.service,
    required this.onInspectCard,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final columns = service.cycleColumns;

    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = constraints.maxWidth / math.max(1, columns.length);
        final dividerBand = m.r(m.isPortrait ? 44 : 42);
        final halfCardSpace =
            math.max(36.0, (constraints.maxHeight - dividerBand) * 0.5);
        final cardHeight = math.min(halfCardSpace * 0.90, colWidth * 1.32);
        final cardWidth = math.min(colWidth * 0.78, cardHeight * 0.68);

        return Column(
          children: [
            // Metade superior: cartas do Oponente
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final col in columns)
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: _CycleCardPile(
                          cards: col.opponentCards,
                          owner: CardOwner.opponent,
                          width: cardWidth,
                          height: cardHeight,
                          service: service,
                          onTapCard: onInspectCard,
                          onLongPressCard: onInspectCard,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Rótulos romanos Oponente (cima) + linha divisória + rótulos Jogador (baixo)
            Padding(
              padding: EdgeInsets.symmetric(vertical: m.r(4)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      for (final col in columns)
                        Expanded(
                          child: Text(
                            col.romanLabel,
                            textAlign: TextAlign.center,
                            style: FieldTypography.title(
                              m,
                              size: m.isPortrait ? 13 : 14.5,
                              color: FieldColors.opponentAccent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: m.r(3)),
                  Row(
                    children: [
                      Text(
                        '=',
                        style: FieldTypography.ui(
                          m,
                          size: 11,
                          fontWeight: FontWeight.w700,
                          color: FieldColors.creamText,
                        ),
                      ),
                      SizedBox(width: m.r(5)),
                      Expanded(
                        child: Container(
                          height: (1.6 * m.scaleMin).clamp(1.2, 2.2),
                          color: FieldColors.mutedLavender.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: m.r(3)),
                  Row(
                    children: [
                      for (final col in columns)
                        Expanded(
                          child: Text(
                            col.romanLabel,
                            textAlign: TextAlign.center,
                            style: FieldTypography.title(
                              m,
                              size: m.isPortrait ? 13 : 14.5,
                              color: FieldColors.playerAccent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Metade inferior: cartas do Jogador (toque = DUB individual, long press = inspecionar)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final col in columns)
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _CycleCardPile(
                          cards: col.playerCards,
                          owner: CardOwner.player,
                          width: cardWidth,
                          height: cardHeight,
                          service: service,
                          onTapCard: (card) =>
                              service.dubCycleCard(card.instanceId),
                          onLongPressCard: onInspectCard,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CycleCardPile extends StatelessWidget {
  final List<FieldCardInstance> cards;
  final CardOwner owner;
  final double width;
  final double height;
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onTapCard;
  final ValueChanged<FieldCardInstance> onLongPressCard;

  const _CycleCardPile({
    required this.cards,
    required this.owner,
    required this.width,
    required this.height,
    required this.service,
    required this.onTapCard,
    required this.onLongPressCard,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    if (cards.isEmpty) {
      return SizedBox(width: width, height: height);
    }

    final accentColor = owner == CardOwner.opponent
        ? FieldColors.opponentAccent
        : FieldColors.playerAccent;
    final topCard = cards.first;
    final metadata = service.metadataCache.getMetadata(topCard.cardId);
    final assetPath =
        topCard.isFaceDown ? metadata.backAssetPath : metadata.frontAssetPath;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round().clamp(48, 220);

    final radius = BorderRadius.circular(m.r(5.5));
    final offsetStep = (2.8 * m.scaleMin).clamp(1.8, 4.0);
    final extraLayers = math.min(2, cards.length - 1);

    return Tooltip(
      message: owner == CardOwner.player
          ? '${metadata.name} · Toque para DUB, segure para inspecionar'
          : '${metadata.name} · Toque para inspecionar',
      child: Semantics(
        button: true,
        label: owner == CardOwner.player
            ? 'Carta ${metadata.name} no ciclo. Toque para DUB.'
            : 'Carta do oponente ${metadata.name} no ciclo.',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTapCard(topCard),
            onLongPress: () => onLongPressCard(topCard),
            child: SizedBox(
              width: width,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var layer = extraLayers; layer >= 1; layer--)
                    Positioned(
                      left: -offsetStep * layer,
                      top: -offsetStep * layer,
                      right: offsetStep * layer,
                      bottom: offsetStep * layer,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: FieldColors.panelSurfaceDeep,
                          borderRadius: radius,
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.72),
                            width: (1.4 * m.scaleMin).clamp(1.0, 2.0),
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: FieldColors.panelSurfaceDeep,
                        borderRadius: radius,
                        border: Border.all(
                          color: FieldColors.inkOutline,
                          width: (1.6 * m.scaleMin).clamp(1.2, 2.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: FieldColors.contactShadow,
                            offset: Offset(0, 2.0 * m.scaleMin),
                            blurRadius: 4.0 * m.scaleMin,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(m.r(1.2)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            (m.r(5.5) - 1.2).clamp(2.5, 10.0),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                assetPath,
                                fit: BoxFit.cover,
                                cacheWidth: cacheWidth,
                                filterQuality: FilterQuality.medium,
                                errorBuilder: (_, _, _) => Image.asset(
                                  kFieldCardBackAsset,
                                  fit: BoxFit.cover,
                                  cacheWidth: cacheWidth,
                                ),
                              ),
                              IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      (m.r(5.5) - 1.2).clamp(2.5, 10.0),
                                    ),
                                    border: Border.all(
                                      color: accentColor,
                                      width: (1.6 * m.scaleMin).clamp(1.1, 2.3),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (cards.length > 1)
                    Positioned(
                      right: -m.r(3),
                      bottom: -m.r(3),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: m.r(4),
                          vertical: m.r(1.2),
                        ),
                        decoration: BoxDecoration(
                          color: FieldColors.inkOutline,
                          borderRadius: BorderRadius.circular(m.r(5)),
                          border: Border.all(
                            color: accentColor,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          '×${cards.length}',
                          style: FieldTypography.ui(
                            m,
                            size: 7.4,
                            fontWeight: FontWeight.w700,
                            color: FieldColors.goldHighlight,
                          ),
                        ),
                      ),
                    ),
                  if (topCard.dubBonus > 0)
                    Positioned(
                      right: -m.r(3),
                      top: -m.r(3),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: m.r(3.5),
                          vertical: m.r(1),
                        ),
                        decoration: BoxDecoration(
                          color: FieldColors.dubMagenta,
                          borderRadius: BorderRadius.circular(m.r(5)),
                          border: Border.all(
                            color: FieldColors.inkOutline,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          '+${topCard.dubBonus}',
                          style: FieldTypography.ui(
                            m,
                            size: 7.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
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

class _CycleFooter extends StatelessWidget {
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _CycleFooter({
    required this.service,
    required this.onInspectCard,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final overflowCards = service.overflowCycleCards;
    final hasOverflow = overflowCards.isNotEmpty;
    final dubAllEnabled =
        !service.dubAllUsedThisTurn && service.playerCycleCount > 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        m.r(m.isPortrait ? 10 : 14),
        m.r(4),
        m.r(m.isPortrait ? 10 : 14),
        m.r(m.isPortrait ? 10 : 12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: m.r(6)),
              child: Text(
                'Toque numa carta para DUB individual ou use dub all (1× por turno)',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: FieldTypography.ui(
                  m,
                  size: m.isPortrait ? 8.8 : 9.4,
                  fontWeight: FontWeight.w500,
                  color: FieldColors.mutedLavender,
                ),
              ),
            ),
          ),
          SizedBox(width: m.r(10)),
          FieldDubBubbleButton(
            label: 'dub all',
            enabled: dubAllEnabled,
            onTap: service.dubAllPlayerCycle,
            width: m.r(m.isPortrait ? 108 : 132),
            height: m.r(m.isPortrait ? 42 : 44),
            fontSize: m.isPortrait ? 15 : 16.5,
            borderRadius: BorderRadius.circular(m.r(11)),
          ),
          if (hasOverflow) ...[
            SizedBox(width: m.r(10)),
            _OverflowCycleSlot(
              cards: overflowCards,
              service: service,
              onInspectCard: onInspectCard,
            ),
          ],
        ],
      ),
    );
  }
}

class _OverflowCycleSlot extends StatelessWidget {
  final List<FieldCardInstance> cards;
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _OverflowCycleSlot({
    required this.cards,
    required this.service,
    required this.onInspectCard,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final topCard = cards.first;
    final slotW = m.r(m.isPortrait ? 46 : 52);
    final slotH = m.r(m.isPortrait ? 60 : 66);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (slotW * dpr).round().clamp(48, 200);
    final radius = BorderRadius.circular(m.r(5.5));

    void handleTap() {
      if (topCard.owner == CardOwner.player) {
        service.dubCycleCard(topCard.instanceId);
      } else {
        onInspectCard(topCard);
      }
    }

    return Tooltip(
      message: 'Cartas acima de 6 turnos (T>6)',
      child: Semantics(
        button: true,
        label: 'Ciclo além de 6 turnos com mais ${cards.length} cartas',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: handleTap,
            onLongPress: () => onInspectCard(topCard),
            child: SizedBox(
              width: slotW,
              height: slotH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (cards.length > 1)
                    Positioned(
                      left: -m.r(4),
                      top: -m.r(4),
                      right: m.r(4),
                      bottom: m.r(4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: FieldColors.panelSurfaceDeep,
                          borderRadius: radius,
                          border: Border.all(
                            color: FieldColors.goldHighlight,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: FieldColors.panelSurfaceDeep,
                        borderRadius: radius,
                        border: Border.all(
                          color: FieldColors.goldHighlight,
                          width: 1.8,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          (m.r(5.5) - 1.5).clamp(2.5, 10.0),
                        ),
                        child: Image.asset(
                          kFieldCardBackAsset,
                          fit: BoxFit.cover,
                          cacheWidth: cacheWidth,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -m.r(4),
                    right: -m.r(4),
                    bottom: -m.r(2),
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: m.r(5),
                          vertical: m.r(2),
                        ),
                        decoration: BoxDecoration(
                          color: FieldColors.inkOutline,
                          borderRadius: BorderRadius.circular(m.r(5.5)),
                          border: Border.all(
                            color: FieldColors.goldHighlight
                                .withValues(alpha: 0.65),
                            width: 1.0,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'T>6 · +${cards.length}',
                            maxLines: 1,
                            style: FieldTypography.ui(
                              m,
                              size: 7.4,
                              fontWeight: FontWeight.w700,
                              color: FieldColors.goldHighlight,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _ChevronRightPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _ChevronRightPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.30, size.height * 0.14)
      ..lineTo(size.width * 0.70, size.height * 0.50)
      ..lineTo(size.width * 0.30, size.height * 0.86);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronRightPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
