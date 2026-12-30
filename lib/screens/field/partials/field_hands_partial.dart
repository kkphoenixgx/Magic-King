import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_card_tile.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';

/// Camada 5 do Campo de Batalha: mãos retráteis em peek do Oponente (topo) e do
/// Jogador (base) com zero bloqueio de toques na região central da arena
/// (`RF-UI-06`).
class FieldHandsPartial extends StatefulWidget {
  final IFieldBattleService service;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const FieldHandsPartial({
    super.key,
    required this.service,
    required this.onInspectCard,
  });

  @override
  State<FieldHandsPartial> createState() => _FieldHandsPartialState();
}

class _FieldHandsPartialState extends State<FieldHandsPartial> {
  bool _opponentHintDismissed = false;
  bool _playerHintDismissed = false;

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_handleServiceChange);
  }

  @override
  void didUpdateWidget(covariant FieldHandsPartial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_handleServiceChange);
      widget.service.addListener(_handleServiceChange);
    }
  }

  void _handleServiceChange() {
    var changed = false;
    if (!_opponentHintDismissed &&
        widget.service.opponentHandState == BattleHandState.expanded) {
      _opponentHintDismissed = true;
      changed = true;
    }
    if (!_playerHintDismissed &&
        widget.service.playerHandState == BattleHandState.expanded) {
      _playerHintDismissed = true;
      changed = true;
    }
    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_handleServiceChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPortrait = metrics.isPortrait;

    // Em Landscape, usa toda a largura disponível entre o bloco esquerdo e a
    // alça do Ciclo; em Portrait, utiliza a largura total com margem lateral.
    final leftInset = isPortrait ? metrics.w(8.0) : metrics.w(190.0);
    final rightInset = isPortrait ? metrics.w(8.0) : metrics.w(48.0);

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final opponentExpanded =
            widget.service.opponentHandState == BattleHandState.expanded;
        final playerExpanded =
            widget.service.playerHandState == BattleHandState.expanded;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (widget.service.opponentHand.isNotEmpty)
              Positioned(
                top: 0,
                left: leftInset,
                right: rightInset,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _OpponentHandTray(
                    service: widget.service,
                    cards: widget.service.opponentHand,
                    isExpanded: opponentExpanded,
                    onInspectCard: widget.onInspectCard,
                  ),
                ),
              ),
            if (widget.service.opponentHand.isNotEmpty &&
                !opponentExpanded &&
                !_opponentHintDismissed)
              Positioned(
                top: metrics.r(isPortrait ? 34.0 : 4.0),
                right: metrics.w(isPortrait ? 10.0 : 52.0),
                child: _HandTogglePill(
                  label: 'v toque / slide p/ ver',
                  textColor: FieldColors.goldHighlight,
                  onTap: () {
                    setState(() => _opponentHintDismissed = true);
                    widget.service.setOpponentHandState(
                      BattleHandState.expanded,
                    );
                  },
                ),
              ),
            if (widget.service.playerHand.isNotEmpty)
              Positioned(
                bottom: 0,
                left: leftInset,
                right: rightInset,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _PlayerHandTray(
                    service: widget.service,
                    cards: widget.service.playerHand,
                    isExpanded: playerExpanded,
                    onInspectCard: widget.onInspectCard,
                  ),
                ),
              ),
            if (widget.service.playerHand.isNotEmpty &&
                !playerExpanded &&
                !_playerHintDismissed)
              Positioned(
                bottom: metrics.r(isPortrait ? 46.0 : 4.0),
                right: metrics.w(isPortrait ? 10.0 : 52.0),
                child: _HandTogglePill(
                  label: '^ toque / slide p/ subir',
                  textColor: FieldColors.playerAccent,
                  onTap: () {
                    setState(() => _playerHintDismissed = true);
                    widget.service.setPlayerHandState(BattleHandState.expanded);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Mão retrátil do Oponente (ancorada no topo):
/// - Recolhida: exibe recorte superior do verso (`~27.5%`) + pílula sólida
///   `v toque / slide p/ ver`.
/// - Expandida: revela o verso completo (`backAssetPath`) em faixa scrollável
///   horizontal com animação `220ms easeOutCubic`.
class _OpponentHandTray extends StatefulWidget {
  final IFieldBattleService service;
  final List<FieldCardInstance> cards;
  final bool isExpanded;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _OpponentHandTray({
    required this.service,
    required this.cards,
    required this.isExpanded,
    required this.onInspectCard,
  });

  @override
  State<_OpponentHandTray> createState() => _OpponentHandTrayState();
}

class _OpponentHandTrayState extends State<_OpponentHandTray> {
  static const double _landscapeCollapsedCropFraction = 0.22;
  static const double _portraitCollapsedCropFraction = 0.25;
  static const double _dragThresholdDy = 18.0;

  final ScrollController _scrollController = ScrollController();
  double _dragDeltaY = 0.0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleVerticalDragStart(DragStartDetails _) {
    _dragDeltaY = 0.0;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    _dragDeltaY += details.delta.dy;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    if (_dragDeltaY > _dragThresholdDy || velocity > 180.0) {
      widget.service.setOpponentHandState(BattleHandState.expanded);
    } else if (_dragDeltaY < -_dragThresholdDy || velocity < -180.0) {
      widget.service.setOpponentHandState(BattleHandState.collapsed);
    }
    _dragDeltaY = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPortrait = metrics.isPortrait;
    final expanded = widget.isExpanded;

    final cardWidth = expanded
        ? metrics.r(isPortrait ? 82.0 : 72.0)
        : metrics.r(isPortrait ? 74.0 : 68.0);
    final cardHeight = expanded
        ? metrics.r(isPortrait ? 128.0 : 110.0)
        : metrics.r(isPortrait ? 114.0 : 92.0);
    final cropFraction = expanded
        ? 1.0
        : (isPortrait
            ? _portraitCollapsedCropFraction
            : _landscapeCollapsedCropFraction);
    final cardGap = metrics.r(isPortrait ? 6.0 : 6.0);
    final sidePadding = metrics.r(isPortrait ? 10.0 : 6.0);
    final scrollStep = cardWidth + cardGap;

    final cardsStrip = SingleChildScrollView(
      key: const ValueKey('opponent_hand_scroll_view'),
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      clipBehavior: isPortrait ? Clip.hardEdge : Clip.none,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(
        left: sidePadding,
        right: sidePadding,
        top: expanded ? metrics.r(2.0) : 0.0,
        bottom: expanded ? metrics.r(2.0) : 0.0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.cards.length; i++) ...[
            _buildOpponentCard(
              card: widget.cards[i],
              width: cardWidth,
              height: cardHeight,
              cropFraction: cropFraction,
            ),
            if (i < widget.cards.length - 1) SizedBox(width: cardGap),
          ],
        ],
      ),
    );

    final Widget stripSection = isPortrait
        ? SizedBox(
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final totalCardsWidth = widget.cards.length * cardWidth +
                    math.max(0, widget.cards.length - 1) * cardGap +
                    (sidePadding * 2);
                final showArrows = totalCardsWidth > constraints.maxWidth + 1.0;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showArrows)
                      _HandScrollArrowButton(
                        key: const ValueKey('opponent_hand_scroll_left'),
                        isLeft: true,
                        accentColor: FieldColors.opponentAccent,
                        onTap: () => _scrollBy(-scrollStep),
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: cardsStrip,
                      ),
                    ),
                    if (showArrows)
                      _HandScrollArrowButton(
                        key: const ValueKey('opponent_hand_scroll_right'),
                        isLeft: false,
                        accentColor: FieldColors.opponentAccent,
                        onTap: () => _scrollBy(scrollStep),
                      ),
                  ],
                );
              },
            ),
          )
        : cardsStrip;

    final Widget trayBody;
    if (expanded) {
      trayBody = FieldSolidPanel(
        color: FieldColors.panelSurface,
        borderWidth: 2.0,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(metrics.r(14.0)),
        ),
        padding: EdgeInsets.fromLTRB(
          metrics.r(isPortrait ? 6.0 : 10.0),
          metrics.r(6.0),
          metrics.r(isPortrait ? 6.0 : 10.0),
          metrics.r(6.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            stripSection,
            SizedBox(height: metrics.r(6.0)),
            _HandTogglePill(
              label: '^ recolher',
              textColor: FieldColors.creamText,
              onTap: widget.service.toggleOpponentHand,
            ),
          ],
        ),
      );
    } else {
      // Recolhida: 100% do espaço dedicado às cartas coladas na borda superior.
      trayBody = stripSection;
    }

    return GestureDetector(
      key: const ValueKey('opponent_hand_tray'),
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _handleVerticalDragStart,
      onVerticalDragUpdate: _handleVerticalDragUpdate,
      onVerticalDragEnd: _handleVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.zero,
        child: trayBody,
      ),
    );
  }

  Widget _buildOpponentCard({
    required FieldCardInstance card,
    required double width,
    required double height,
    required double cropFraction,
  }) {
    final metadata = widget.service.metadataCache.getMetadata(card.cardId);
    final expanded = widget.isExpanded;

    return FieldCardTile(
      key: ValueKey('opponent_hand_card_${card.instanceId}'),
      assetPath: metadata.backAssetPath,
      width: width,
      height: height,
      highlight: expanded ? FieldCardHighlight.opponent : FieldCardHighlight.none,
      topCropFraction: cropFraction,
      edgeFlush: expanded ? FieldCardEdgeFlush.none : FieldCardEdgeFlush.top,
      onTap: () {
        if (expanded) {
          widget.onInspectCard(card);
        } else {
          widget.service.setOpponentHandState(BattleHandState.expanded);
        }
      },
    );
  }
}

/// Mão retrátil do Jogador (ancorada na base):
/// - Recolhida: exibe parte superior da frente (`~38%`) + pílula sólida
///   `^ toque / slide p/ subir`.
/// - Expandida: ergue as cartas inteiras (`frontAssetPath`) em faixa ergonômica.
/// - Cada carta usa `LongPressDraggable<FieldCardInstance>` (`140ms`) dentro da
///   mesma árvore de widget nos dois estados: deslizar o dedo para os lados rola
///   a mão com 100% de fluidez, enquanto segurar por 140ms levanta a carta para
///   arrastar até qualquer faixa `D1–D5` sem cancelar durante a retração.
class _PlayerHandTray extends StatefulWidget {
  final IFieldBattleService service;
  final List<FieldCardInstance> cards;
  final bool isExpanded;
  final ValueChanged<FieldCardInstance> onInspectCard;

  const _PlayerHandTray({
    required this.service,
    required this.cards,
    required this.isExpanded,
    required this.onInspectCard,
  });

  @override
  State<_PlayerHandTray> createState() => _PlayerHandTrayState();
}

class _PlayerHandTrayState extends State<_PlayerHandTray> {
  static const double _landscapeCollapsedCropFraction = 0.29;
  static const double _portraitCollapsedCropFraction = 0.34;
  static const double _dragThresholdDy = 18.0;
  static const double _feedbackTiltRadians = -4.0 * math.pi / 180.0;

  final GlobalKey _cardsStripKey = GlobalKey(debugLabel: 'player_hand_scroll');
  final ScrollController _scrollController = ScrollController();
  double _dragDeltaY = 0.0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleVerticalDragStart(DragStartDetails _) {
    _dragDeltaY = 0.0;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    _dragDeltaY += details.delta.dy;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    if (_dragDeltaY < -_dragThresholdDy || velocity < -180.0) {
      widget.service.setPlayerHandState(BattleHandState.expanded);
    } else if (_dragDeltaY > _dragThresholdDy || velocity > 180.0) {
      widget.service.setPlayerHandState(BattleHandState.collapsed);
    }
    _dragDeltaY = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPortrait = metrics.isPortrait;
    final expanded = widget.isExpanded;

    final cardWidth = expanded
        ? metrics.r(isPortrait ? 88.0 : 78.0)
        : metrics.r(isPortrait ? 80.0 : 74.0);
    final cardHeight = expanded
        ? metrics.r(isPortrait ? 138.0 : 120.0)
        : metrics.r(isPortrait ? 124.0 : 108.0);
    final cropFraction = expanded
        ? 1.0
        : (isPortrait
            ? _portraitCollapsedCropFraction
            : _landscapeCollapsedCropFraction);
    final cardGap = metrics.r(isPortrait ? 6.0 : 6.0);
    final sidePadding = metrics.r(isPortrait ? 10.0 : 6.0);
    final scrollStep = cardWidth + cardGap;

    final feedbackWidth = metrics.r(isPortrait ? 76.0 : 64.0);
    final feedbackHeight = metrics.r(isPortrait ? 118.0 : 100.0);

    // Mantém uma única identidade de árvore via GlobalKey para o strip de
    // LongPressDraggables entre os estados expandido e recolhido, garantindo que
    // a retração automática em onDragStarted reparente sem cancelar o arraste.
    final cardsStrip = SingleChildScrollView(
      key: _cardsStripKey,
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      clipBehavior: isPortrait ? Clip.hardEdge : Clip.none,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(
        left: sidePadding,
        right: sidePadding,
        top: expanded ? metrics.r(2.0) : 0.0,
        bottom: expanded ? metrics.r(2.0) : 0.0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < widget.cards.length; i++) ...[
            _buildPlayerDraggableCard(
              card: widget.cards[i],
              width: cardWidth,
              height: cardHeight,
              cropFraction: cropFraction,
              feedbackWidth: feedbackWidth,
              feedbackHeight: feedbackHeight,
            ),
            if (i < widget.cards.length - 1) SizedBox(width: cardGap),
          ],
        ],
      ),
    );

    final Widget stripSection = isPortrait
        ? SizedBox(
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final totalCardsWidth = widget.cards.length * cardWidth +
                    math.max(0, widget.cards.length - 1) * cardGap +
                    (sidePadding * 2);
                final showArrows = totalCardsWidth > constraints.maxWidth + 1.0;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (showArrows)
                      _HandScrollArrowButton(
                        key: const ValueKey('player_hand_scroll_left'),
                        isLeft: true,
                        accentColor: FieldColors.playerAccent,
                        onTap: () => _scrollBy(-scrollStep),
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: cardsStrip,
                      ),
                    ),
                    if (showArrows)
                      _HandScrollArrowButton(
                        key: const ValueKey('player_hand_scroll_right'),
                        isLeft: false,
                        accentColor: FieldColors.playerAccent,
                        onTap: () => _scrollBy(scrollStep),
                      ),
                  ],
                );
              },
            ),
          )
        : cardsStrip;

    return GestureDetector(
      key: const ValueKey('player_hand_tray'),
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: _handleVerticalDragStart,
      onVerticalDragUpdate: _handleVerticalDragUpdate,
      onVerticalDragEnd: _handleVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: expanded
            ? EdgeInsets.fromLTRB(
                metrics.r(isPortrait ? 6.0 : 10.0),
                metrics.r(6.0),
                metrics.r(isPortrait ? 6.0 : 10.0),
                metrics.r(6.0),
              )
            : EdgeInsets.zero,
        decoration: expanded
            ? BoxDecoration(
                color: FieldColors.panelSurface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(metrics.r(14.0)),
                ),
                border: Border.all(
                  color: FieldColors.inkOutline,
                  width: metrics.r(2.0).clamp(1.4, 3.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: FieldColors.contactShadow,
                    offset: Offset(0, -metrics.r(3.0)),
                    blurRadius: metrics.r(8.0),
                  ),
                ],
              )
            : const BoxDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (expanded) ...[
              _HandTogglePill(
                label: 'v recolher',
                textColor: FieldColors.creamText,
                onTap: widget.service.togglePlayerHand,
              ),
              SizedBox(height: metrics.r(6.0)),
            ],
            stripSection,
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerDraggableCard({
    required FieldCardInstance card,
    required double width,
    required double height,
    required double cropFraction,
    required double feedbackWidth,
    required double feedbackHeight,
  }) {
    final metadata = widget.service.metadataCache.getMetadata(card.cardId);
    final expanded = widget.isExpanded;
    final visibleHeight = height * cropFraction;
    final highlight = card.highlight == FieldCardHighlight.none && expanded
        ? FieldCardHighlight.player
        : card.highlight;

    final cardTile = FieldCardTile(
      key: ValueKey('player_hand_card_${card.instanceId}'),
      assetPath: metadata.frontAssetPath,
      width: width,
      height: height,
      highlight: highlight,
      topCropFraction: cropFraction,
      edgeFlush: expanded ? FieldCardEdgeFlush.none : FieldCardEdgeFlush.bottom,
      onTap: () {
        if (expanded) {
          widget.onInspectCard(card);
        } else {
          widget.service.setPlayerHandState(BattleHandState.expanded);
        }
      },
    );

    final feedbackWidget = IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Transform.translate(
          offset: Offset(-feedbackWidth * 0.5, -feedbackHeight * 0.5),
          child: Transform.rotate(
            angle: _feedbackTiltRadians,
            child: FieldCardTile(
              assetPath: metadata.frontAssetPath,
              width: feedbackWidth,
              height: feedbackHeight,
              highlight: FieldCardHighlight.selected,
            ),
          ),
        ),
      ),
    );

    final ghostPlaceholder = Container(
      width: width,
      height: visibleHeight,
      decoration: BoxDecoration(
        color: FieldColors.panelSurfaceDeep.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular((width * 0.11).clamp(4.0, 8.5)),
        border: Border.all(
          color: FieldColors.playerAccent.withValues(alpha: 0.55),
          width: 1.4,
        ),
      ),
    );

    return LongPressDraggable<FieldCardInstance>(
      key: ValueKey('player_hand_draggable_${card.instanceId}'),
      delay: const Duration(milliseconds: 140),
      hapticFeedbackOnStart: true,
      data: card,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: feedbackWidget,
      childWhenDragging: ghostPlaceholder,
      onDragStarted: () => widget.service.setDraggingPlayerCard(true),
      onDragCompleted: () => widget.service.setDraggingPlayerCard(false),
      onDraggableCanceled: (_, _) =>
          widget.service.setDraggingPlayerCard(false),
      onDragEnd: (_) => widget.service.setDraggingPlayerCard(false),
      child: cardTile,
    );
  }
}

/// Setinha lateral sutil e clicável (`<` / `>`) exibida nas extremidades da mão
/// em Portrait quando há cartas excedendo a largura visível da tela.
class _HandScrollArrowButton extends StatelessWidget {
  final bool isLeft;
  final Color accentColor;
  final VoidCallback onTap;

  const _HandScrollArrowButton({
    super.key,
    required this.isLeft,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final label = isLeft
        ? 'Rolar cartas para a esquerda'
        : 'Rolar cartas para a direita';

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.r(2.0)),
              child: FieldSolidPanel(
                width: metrics.r(22.0),
                height: metrics.r(34.0),
                color: FieldColors.panelSurfaceElevated,
                borderColor: FieldColors.inkOutline,
                borderWidth: 1.5,
                innerAccentBorder: accentColor.withValues(alpha: 0.45),
                innerAccentWidth: 0.9,
                borderRadius: BorderRadius.circular(metrics.r(8.0)),
                alignment: Alignment.center,
                child: Icon(
                  isLeft
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: metrics.r(16.0),
                  color: FieldColors.creamText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Micro-pílula sólida escura (`v toque / slide p/ ver` / `^ toque / slide p/ subir`)
/// em `ExcalidrawFont`, sem glassmorphism.
class _HandTogglePill extends StatelessWidget {
  final String label;
  final Color textColor;
  final VoidCallback onTap;

  const _HandTogglePill({
    required this.label,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);

    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: FieldSolidPanel(
            color: FieldColors.panelSurface,
            borderWidth: 1.6,
            borderRadius: BorderRadius.circular(metrics.r(10.0)),
            padding: EdgeInsets.symmetric(
              horizontal: metrics.r(10.0),
              vertical: metrics.r(3.2),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: FieldTypography.handwritten(
                metrics,
                size: 9.5,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
