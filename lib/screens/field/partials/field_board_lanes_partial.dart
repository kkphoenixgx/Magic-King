import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_card_tile.dart';
import 'package:magic_king/screens/field/components/field_d3_magic_lane_backdrop.dart';
import 'package:magic_king/screens/field/components/field_die_widget.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/screens/field/services/field_card_scale_calculator.dart';

/// Camada 3 do Campo de Batalha: renderiza exatamente 5 faixas horizontais de
/// altura rigorosamente idêntica (`D1`–`D5`), com escala global sincronizada
/// pela faixa mais cheia, montinhos físicos `×N`, pílula de overflow `••• +N`,
/// `DragTarget<FieldCardInstance>` por faixa, `FieldD3MagicLaneBackdrop` na
/// faixa central `D3` (sem texto) e `FieldDieWidget` uniforme à direita.
///
/// Cartas e dados são centralizados em formação sincronizada no eixo horizontal
/// do tabuleiro: todos os 5 dados permanecem alinhados numa coluna limpa e
/// deslizam suavemente junto com as cartas sempre que novas cartas entram ou
/// saem de qualquer faixa.
class FieldBoardLanesPartial extends StatelessWidget {
  final IFieldBattleService service;
  final IFieldCardScaleCalculator scaleCalculator;
  final ValueChanged<FieldCardInstance> onInspectCard;
  final ValueChanged<int> onOpenLaneOverflow;

  const FieldBoardLanesPartial({
    super.key,
    required this.service,
    required this.scaleCalculator,
    required this.onInspectCard,
    required this.onOpenLaneOverflow,
  });

  static const int _laneCount = 5;

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPortrait = metrics.isPortrait;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }

        final rawLaneHeight = constraints.maxHeight / _laneCount;
        final laneHorizontalPadding = metrics.r(8.0);
        final laneVerticalInset = metrics.r(isPortrait ? 3.0 : 0.5);
        final cardsToDieGap = metrics.r(10.0);
        final overflowPillWidth = metrics.r(isPortrait ? 42.0 : 34.0);
        final overflowSlack = metrics.r(isPortrait ? 10.0 : 8.0);

        final rawDieSize = isPortrait ? metrics.r(40.0) : metrics.r(38.0);
        final maxSafeDieSize = math.max(
          18.0,
          rawLaneHeight - (laneVerticalInset * 2),
        );
        final dieSize = rawDieSize.clamp(18.0, maxSafeDieSize);

        final innerLaneWidth = math.max(
          0.0,
          constraints.maxWidth - (laneHorizontalPadding * 2),
        );
        final availableLaneHeight = math.max(
          16.0,
          rawLaneHeight - (laneVerticalInset * 2),
        );
        final availableLaneWidth = math.max(
          0.0,
          innerLaneWidth - dieSize - cardsToDieGap - overflowSlack,
        );

        return ListenableBuilder(
          listenable: service,
          builder: (context, _) {
            final lanes = service.lanes;
            final layout = scaleCalculator.computeGlobalLayout(
              lanes: lanes,
              availableLaneWidth: availableLaneWidth,
              availableLaneHeight: availableLaneHeight,
              isPortrait: isPortrait,
            );

            // Calcula a largura máxima ocupada pelas cartas entre D1..D5 para
            // centralizar a formação inteira (cartas + coluna dos 5 dados) no
            // meio do tabuleiro, preservando os 5 dados alinhados verticalmente.
            var maxGroupCardsWidth = 0.0;
            for (var i = 0; i < _laneCount; i++) {
              final stacks = i < layout.visibleStacksByLane.length
                  ? layout.visibleStacksByLane[i]
                  : const <FieldCardStack>[];
              final overflow = i < layout.overflowCountByLane.length
                  ? layout.overflowCountByLane[i]
                  : 0;
              final trackWidth = _computeTrackWidth(
                stackCount: stacks.length,
                overflowCount: overflow,
                cardWidth: layout.cardWidth,
                cardGap: layout.cardGap,
                overflowPillWidth: overflowPillWidth,
              );
              if (trackWidth > maxGroupCardsWidth) {
                maxGroupCardsWidth = trackWidth;
              }
            }

            final maxAllowedCardsWidth = math.max(
              0.0,
              innerLaneWidth - dieSize - cardsToDieGap,
            );
            final clampedGroupCardsWidth =
                math.min(maxGroupCardsWidth, maxAllowedCardsWidth);
            final hasAnyCards = clampedGroupCardsWidth > 0.0;
            final formationWidth = hasAnyCards
                ? clampedGroupCardsWidth + cardsToDieGap + dieSize
                : dieSize;
            final formationLeft = math.max(
              0.0,
              (innerLaneWidth - formationWidth) * 0.5,
            );
            final dieLeft = hasAnyCards
                ? formationLeft + clampedGroupCardsWidth + cardsToDieGap
                : formationLeft;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(_laneCount, (laneIndex) {
                final lane = laneIndex < lanes.length
                    ? lanes[laneIndex]
                    : FieldLaneState(laneIndex: laneIndex);
                final visibleStacks =
                    laneIndex < layout.visibleStacksByLane.length
                        ? layout.visibleStacksByLane[laneIndex]
                        : const <FieldCardStack>[];
                final overflowCount =
                    laneIndex < layout.overflowCountByLane.length
                        ? layout.overflowCountByLane[laneIndex]
                        : 0;

                return Expanded(
                  child: _FieldBoardLaneRow(
                    key: ValueKey('field_lane_$laneIndex'),
                    lane: lane,
                    service: service,
                    visibleStacks: visibleStacks,
                    overflowCount: overflowCount,
                    cardWidth: layout.cardWidth,
                    cardHeight: layout.cardHeight,
                    cardGap: layout.cardGap,
                    dieSize: dieSize,
                    dieLeft: dieLeft,
                    innerLaneHeight: availableLaneHeight,
                    overflowPillWidth: overflowPillWidth,
                    horizontalPadding: laneHorizontalPadding,
                    verticalInset: laneVerticalInset,
                    cardsToDieGap: cardsToDieGap,
                    onInspectCard: onInspectCard,
                    onOpenLaneOverflow: () => onOpenLaneOverflow(laneIndex),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }

  static double _computeTrackWidth({
    required int stackCount,
    required int overflowCount,
    required double cardWidth,
    required double cardGap,
    required double overflowPillWidth,
  }) {
    if (stackCount <= 0 && overflowCount <= 0) return 0.0;
    var width = 0.0;
    if (stackCount > 0) {
      width += stackCount * cardWidth + math.max(0, stackCount - 1) * cardGap;
    }
    if (overflowCount > 0) {
      width += overflowPillWidth + (stackCount > 0 ? cardGap : 0.0);
    }
    return width;
  }
}

class _FieldBoardLaneRow extends StatelessWidget {
  final FieldLaneState lane;
  final IFieldBattleService service;
  final List<FieldCardStack> visibleStacks;
  final int overflowCount;
  final double cardWidth;
  final double cardHeight;
  final double cardGap;
  final double dieSize;
  final double dieLeft;
  final double innerLaneHeight;
  final double overflowPillWidth;
  final double horizontalPadding;
  final double verticalInset;
  final double cardsToDieGap;
  final ValueChanged<FieldCardInstance> onInspectCard;
  final VoidCallback onOpenLaneOverflow;

  const _FieldBoardLaneRow({
    super.key,
    required this.lane,
    required this.service,
    required this.visibleStacks,
    required this.overflowCount,
    required this.cardWidth,
    required this.cardHeight,
    required this.cardGap,
    required this.dieSize,
    required this.dieLeft,
    required this.innerLaneHeight,
    required this.overflowPillWidth,
    required this.horizontalPadding,
    required this.verticalInset,
    required this.cardsToDieGap,
    required this.onInspectCard,
    required this.onOpenLaneOverflow,
  });

  static const Duration _slideDuration = Duration(milliseconds: 340);
  static const Curve _slideCurve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isCenterMagicLane = lane.laneIndex == 2;
    final zoneEffect = lane.effectiveZoneEffect;
    final hasZoneOverlay = zoneEffect != FieldLaneZoneEffect.none;
    // Divisória sutil apenas entre faixas adjacentes que não sejam D3 e não
    // possuam zona colorida ativa:
    final showBottomDivider = lane.laneIndex == 0 && !hasZoneOverlay;
    final showTopDivider = lane.laneIndex == 4 && !hasZoneOverlay;
    final dividerColor = Colors.white.withValues(alpha: 0.16);
    final dividerInset = horizontalPadding;

    return DragTarget<FieldCardInstance>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        service.playCardFromHandToLane(
          instanceId: details.data.instanceId,
          laneIndex: lane.laneIndex,
        );
      },
      builder: (context, candidateData, rejectedData) {
        final isDragHovering = candidateData.isNotEmpty;
        final laneRadius = BorderRadius.circular(metrics.r(12.0));

        final cardsRightEdge = math.max(0.0, dieLeft - cardsToDieGap);
        final cardTop = math.max(0.0, (innerLaneHeight - cardHeight) * 0.5);
        final dieTop = math.max(0.0, (innerLaneHeight - dieSize) * 0.5);
        final pillHeight = math.min(innerLaneHeight, metrics.r(24.0));
        final pillTop = math.max(0.0, (innerLaneHeight - pillHeight) * 0.5);

        final stackCount = visibleStacks.length;
        final cardsBlockWidth = stackCount > 0
            ? stackCount * cardWidth + math.max(0, stackCount - 1) * cardGap
            : 0.0;
        final leftmostCardLeft = math.max(0.0, cardsRightEdge - cardsBlockWidth);
        final overflowPillLeft = math.max(
          0.0,
          stackCount > 0
              ? leftmostCardLeft - cardGap - overflowPillWidth
              : cardsRightEdge - overflowPillWidth,
        );

        final laneContent = Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalInset,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (overflowCount > 0)
                AnimatedPositioned(
                  key: ValueKey('lane_overflow_${lane.laneIndex}'),
                  duration: _slideDuration,
                  curve: _slideCurve,
                  left: overflowPillLeft,
                  top: pillTop,
                  width: overflowPillWidth,
                  height: pillHeight,
                  child: _LaneOverflowPill(
                    overflowCount: overflowCount,
                    maxWidth: overflowPillWidth,
                    onTap: onOpenLaneOverflow,
                  ),
                ),
              for (var i = 0; i < stackCount; i++)
                _buildAnimatedCardSlot(
                  index: i,
                  stackCount: stackCount,
                  stack: visibleStacks[i],
                  cardsRightEdge: cardsRightEdge,
                  cardTop: cardTop,
                ),
              // Regra funcional: usuário nunca altera o dado manualmente;
              // apenas efeitos de cartas modificam `diceValueB` via serviço.
              AnimatedPositioned(
                key: ValueKey('lane_die_${lane.laneIndex}'),
                duration: _slideDuration,
                curve: _slideCurve,
                left: dieLeft,
                top: dieTop,
                width: dieSize,
                height: dieSize,
                child: _AnimatedLaneDieSlot(
                  valueB: lane.diceValueB,
                  size: dieSize,
                  isCenterLane: isCenterMagicLane,
                  laneCardCount: lane.cards.length,
                ),
              ),
            ],
          ),
        );

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // Fundo translúcido da zona posicionado atrás do conteúdo para não
            // reduzir nem 1px da altura útil das cartas em D3 ou demais faixas.
            if (hasZoneOverlay)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: metrics.r(1.0)),
                  child: isCenterMagicLane &&
                          zoneEffect == FieldLaneZoneEffect.magicBlue
                      ? const FieldD3MagicLaneBackdrop(borderRadius: 12.0)
                      : FieldLaneZoneBackdrop(
                          effect: zoneEffect,
                          borderRadius: 12.0,
                        ),
                ),
              ),
            if (showTopDivider)
              Positioned(
                top: 0,
                left: dividerInset,
                right: dividerInset,
                child: IgnorePointer(
                  child: Container(
                    height: 1.2,
                    color: dividerColor,
                  ),
                ),
              ),
            if (showBottomDivider)
              Positioned(
                bottom: 0,
                left: dividerInset,
                right: dividerInset,
                child: IgnorePointer(
                  child: Container(
                    height: 1.2,
                    color: dividerColor,
                  ),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              decoration: isDragHovering
                  ? BoxDecoration(
                      color: FieldColors.playerAccent.withValues(alpha: 0.08),
                      borderRadius: laneRadius,
                      border: Border.all(
                        color: FieldColors.playerAccent,
                        width: metrics.r(2.2).clamp(1.6, 3.0),
                      ),
                    )
                  : const BoxDecoration(),
              child: laneContent,
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedCardSlot({
    required int index,
    required int stackCount,
    required FieldCardStack stack,
    required double cardsRightEdge,
    required double cardTop,
  }) {
    final topCard = stack.topCard;
    final metadata = service.metadataCache.getMetadata(stack.cardId);
    final assetPath =
        topCard.isFaceDown ? metadata.backAssetPath : metadata.frontAssetPath;
    final slotsFromRight = stackCount - index;
    final cardLeft = math.max(
      0.0,
      cardsRightEdge -
          (slotsFromRight * cardWidth) -
          ((slotsFromRight - 1) * cardGap),
    );

    return AnimatedPositioned(
      key: ValueKey('lane_pos_${topCard.instanceId}'),
      duration: _slideDuration,
      curve: _slideCurve,
      left: cardLeft,
      top: cardTop,
      width: cardWidth,
      height: cardHeight,
      child: _AnimatedLaneCardEntry(
        key: ValueKey('lane_stack_${topCard.instanceId}'),
        assetPath: assetPath,
        width: cardWidth,
        height: cardHeight,
        highlight: stack.highlight,
        stackCount: stack.count,
        onTap: () => onInspectCard(topCard),
      ),
    );
  }
}

/// Anima suavemente a entrada de cada carta/montinho recém-posicionado na faixa
/// (drop vertical sutil + pop `easeOutBack` + fade), mantendo zero custo de CPU
/// após concluir os 260ms iniciais.
class _AnimatedLaneCardEntry extends StatelessWidget {
  final String assetPath;
  final double width;
  final double height;
  final FieldCardHighlight highlight;
  final int stackCount;
  final VoidCallback onTap;

  const _AnimatedLaneCardEntry({
    super.key,
    required this.assetPath,
    required this.width,
    required this.height,
    required this.highlight,
    required this.stackCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, progress, child) {
        final opacity = progress.clamp(0.0, 1.0);
        final scale = 0.84 + (0.16 * progress);
        final dy = (1.0 - opacity) * -8.0;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0.0, dy),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: SizedBox(
        width: width,
        height: height,
        child: FieldCardTile(
          assetPath: assetPath,
          width: width,
          height: height,
          highlight: highlight,
          stackCount: stackCount,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Envolve [FieldDieWidget] com um micro-pulso tátil (`260ms`) sempre que uma
/// carta entra ou sai da sua faixa, acompanhando o deslizamento suave da coluna
/// centralizada dos 5 dados.
class _AnimatedLaneDieSlot extends StatefulWidget {
  final int valueB;
  final double size;
  final bool isCenterLane;
  final int laneCardCount;

  const _AnimatedLaneDieSlot({
    required this.valueB,
    required this.size,
    required this.isCenterLane,
    required this.laneCardCount,
  });

  @override
  State<_AnimatedLaneDieSlot> createState() => _AnimatedLaneDieSlotState();
}

class _AnimatedLaneDieSlotState extends State<_AnimatedLaneDieSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedLaneDieSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.laneCardCount != widget.laneCardCount ||
        oldWidget.valueB != widget.valueB) {
      _pulseController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final t = _pulseController.value;
        if (t <= 0.0 || t >= 1.0) return child!;
        final bump = math.sin(t * math.pi);
        final scale = 1.0 + (0.11 * bump);
        final tilt = math.sin(t * math.pi * 2.0) * 0.05 * (1.0 - t);
        return Transform.rotate(
          angle: tilt,
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
      child: FieldDieWidget(
        valueB: widget.valueB,
        size: widget.size,
        isCenterLane: widget.isCenterLane,
      ),
    );
  }
}

/// Pílula sólida roxa `••• +N` exibida à esquerda da fila apenas quando a faixa
/// excede a capacidade visível na escala mínima legível (`overflowCount > 0`).
class _LaneOverflowPill extends StatelessWidget {
  final int overflowCount;
  final double maxWidth;
  final VoidCallback onTap;

  const _LaneOverflowPill({
    required this.overflowCount,
    required this.maxWidth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);

    return Semantics(
      button: true,
      label: 'Ver mais $overflowCount cartas na faixa',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              minHeight: metrics.r(22.0),
            ),
            child: FieldSolidPanel(
              color: FieldColors.panelSurfaceElevated,
              borderWidth: 1.8,
              borderRadius: BorderRadius.circular(metrics.r(8.0)),
              padding: EdgeInsets.symmetric(
                horizontal: metrics.r(5.0),
                vertical: metrics.r(3.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '••• +$overflowCount',
                  maxLines: 1,
                  style: FieldTypography.ui(
                    metrics,
                    size: 9.5,
                    color: FieldColors.creamText,
                    fontWeight: FontWeight.w700,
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
