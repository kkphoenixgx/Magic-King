import 'package:flutter/material.dart';
import 'package:magic_king/core/performance/image_cache_policy.dart';
import 'package:magic_king/screens/field/components/field_arena_background.dart';
import 'package:magic_king/screens/field/components/field_arena_vfx_layer.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/partials/field_board_lanes_partial.dart';
import 'package:magic_king/screens/field/partials/field_cycle_drawer_partial.dart';
import 'package:magic_king/screens/field/partials/field_hands_partial.dart';
import 'package:magic_king/screens/field/partials/field_hud_partial.dart';
import 'package:magic_king/screens/field/partials/field_one_vb_drawer_partial.dart';
import 'package:magic_king/screens/field/partials/field_overlays_partial.dart';
import 'package:magic_king/screens/field/services/arena_interaction_service.dart';
import 'package:magic_king/screens/field/services/arena_vfx_asset_resolver.dart';
import 'package:magic_king/screens/field/services/card_metadata_cache_service.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/screens/field/services/field_card_scale_calculator.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';

/// Orquestrador rigoroso das 6 Camadas Z-Order do Campo de Batalha (`FieldScreen`).
///
/// Camada 1: Fundo pintado da arena edge-to-edge ([FieldArenaBackground]).
/// Camada 2: Interatividade de cenário + pool `<= 28` partículas ([FieldArenaVfxLayer]).
/// Camada 3: Tabuleiro das 5 faixas `D1..D5` ([FieldBoardLanesPartial]).
/// Camada 4: HUD sólida sem glassmorphism ([FieldHudPartial]).
/// Camada 5: Mãos retráteis em peek + gavetas deslizantes ([FieldHandsPartial],
///           [FieldCycleDrawerPartial], [FieldOneVsBDrawerPartial]).
/// Camada 6: Overlays & modais condicionais ([InfiniteStatusPopover],
///           [BattleChatModal], [LaneOverflowInspectorModal], [MatchMenuModal],
///           [BattleCardPeekOverlay]).
class FieldArenaStagePartial extends StatefulWidget {
  final IFieldBattleService battleService;
  final IArenaInteractionService arenaService;
  final IArenaVfxAssetResolver vfxResolver;
  final IFieldCardScaleCalculator scaleCalculator;
  final IImageCachePolicy imageCachePolicy;
  final VoidCallback onOpenReport;
  final VoidCallback onFinishVictory;
  final VoidCallback onFinishDefeat;
  final VoidCallback onExitToHome;

  const FieldArenaStagePartial({
    super.key,
    required this.battleService,
    required this.arenaService,
    required this.vfxResolver,
    required this.scaleCalculator,
    required this.imageCachePolicy,
    required this.onOpenReport,
    required this.onFinishVictory,
    required this.onFinishDefeat,
    required this.onExitToHome,
  });

  @override
  State<FieldArenaStagePartial> createState() => _FieldArenaStagePartialState();
}

class _FieldArenaStagePartialState extends State<FieldArenaStagePartial> {
  bool _showStatuses = false;
  bool _showChat = false;
  bool _showMatchMenu = false;
  int? _overflowLaneIndex;
  BattleCardPeekData? _inspectedCard;

  void _openStatuses() {
    setState(() {
      _showStatuses = true;
      _showChat = false;
      _showMatchMenu = false;
      _overflowLaneIndex = null;
    });
  }

  void _openChat() {
    widget.battleService.markChatRead();
    setState(() {
      _showChat = true;
      _showStatuses = false;
      _showMatchMenu = false;
      _overflowLaneIndex = null;
    });
  }

  void _openMatchMenu() {
    setState(() {
      _showMatchMenu = true;
      _showStatuses = false;
      _showChat = false;
      _overflowLaneIndex = null;
    });
  }

  void _openLaneOverflow(int laneIndex) {
    if (laneIndex < 0 || laneIndex >= widget.battleService.lanes.length) return;
    setState(() {
      _overflowLaneIndex = laneIndex;
      _showStatuses = false;
      _showChat = false;
      _showMatchMenu = false;
    });
  }

  void _inspectCard(FieldCardInstance card) {
    final BattleCardPeekData peekData;
    if (card.isFaceDown && card.owner == CardOwner.opponent) {
      final metadata = widget.battleService.metadataCache.getMetadata(
        card.cardId,
      );
      peekData = BattleCardPeekData(
        name: 'Carta Oculta do Oponente',
        categoryBadge: 'OCULTA · VERSO',
        manaCost: 0,
        damageLabel: '?',
        timeLabel: '?',
        description:
            'Esta carta permanece virada para baixo até ser revelada ou ativada em combate.',
        elementNames: const ['Desconhecido'],
        elementAssetPaths: const [],
        artAssetPath: metadata.backAssetPath.isNotEmpty
            ? metadata.backAssetPath
            : ICardMetadataCacheService.fallbackBackAsset,
      );
    } else {
      peekData = widget.battleService.metadataCache
          .getMetadata(card.cardId)
          .toPeekData();
    }

    setState(() => _inspectedCard = peekData);
  }

  void _inspectOneVsB(OneVsBEntry entry) {
    final metadata = widget.battleService.metadataCache.getMetadata(
      entry.cardId,
    );
    final peekData = metadata.toPeekData();
    setState(() => _inspectedCard = peekData);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FieldMetrics.fromConstraints(
          constraints: constraints,
          child: Builder(
            builder: (context) {
              final metrics = FieldMetrics.of(context);
              final isPortrait = metrics.isPortrait;
              final viewport = metrics.viewportSize;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // CAMADA 1: Fundo pintado da arena (edge-to-edge, fora do SafeArea).
                  Positioned.fill(
                    child: FieldArenaBackground(
                      theme: widget.arenaService.theme,
                      imageCachePolicy: widget.imageCachePolicy,
                      isPortrait: isPortrait,
                    ),
                  ),

                  // CAMADA 2: Interatividade de cenário + pool <= 28 partículas.
                  Positioned.fill(
                    child: ListenableBuilder(
                      listenable: widget.battleService,
                      builder: (context, _) {
                        final topExcludedHeight =
                            widget.battleService.opponentHandState ==
                                    BattleHandState.expanded
                                ? metrics.h(isPortrait ? 132 : 112)
                                : metrics.h(isPortrait ? 60 : 24);
                        final bottomExcludedHeight =
                            widget.battleService.playerHandState ==
                                    BattleHandState.expanded
                                ? metrics.h(isPortrait ? 148 : 122)
                                : metrics.h(isPortrait ? 66 : 26);

                        return FieldArenaVfxLayer(
                          service: widget.arenaService,
                          assetResolver: widget.vfxResolver,
                          isPortrait: isPortrait,
                          excludedTopBand: Rect.fromLTWH(
                            0,
                            0,
                            viewport.width,
                            topExcludedHeight,
                          ),
                          excludedBottomBand: Rect.fromLTWH(
                            0,
                            viewport.height - bottomExcludedHeight,
                            viewport.width,
                            bottomExcludedHeight,
                          ),
                        );
                      },
                    ),
                  ),

                  // CAMADA 3: Tabuleiro das 5 faixas (D1..D5) dentro do SafeArea.
                  Positioned.fill(
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: metrics.w(isPortrait ? 158 : 190),
                          right: metrics.w(isPortrait ? 52 : 48),
                          top: metrics.h(isPortrait ? 50 : 16),
                          bottom: metrics.h(isPortrait ? 50 : 26),
                        ),
                        child: FieldBoardLanesPartial(
                          service: widget.battleService,
                          scaleCalculator: widget.scaleCalculator,
                          onInspectCard: _inspectCard,
                          onOpenLaneOverflow: _openLaneOverflow,
                        ),
                      ),
                    ),
                  ),

                  // CAMADA 4: HUD Sólida (Placa MK, Decks, 1vB, Preview Chat, Alça CICLO, Menu).
                  Positioned.fill(
                    child: SafeArea(
                      child: FieldHudPartial(
                        service: widget.battleService,
                        onOpenStatuses: _openStatuses,
                        onOpenChat: _openChat,
                        onOpenMatchMenu: _openMatchMenu,
                        onInspectOneVsB: _inspectOneVsB,
                      ),
                    ),
                  ),

                  // CAMADA 5: Mãos retráteis em peek + gavetas deslizantes.
                  Positioned.fill(
                    child: FieldHandsPartial(
                      service: widget.battleService,
                      onInspectCard: _inspectCard,
                    ),
                  ),
                  Positioned.fill(
                    child: FieldCycleDrawerPartial(
                      service: widget.battleService,
                      onInspectCard: _inspectCard,
                    ),
                  ),
                  Positioned.fill(
                    child: FieldOneVsBDrawerPartial(
                      service: widget.battleService,
                      onInspectOneVsB: _inspectOneVsB,
                    ),
                  ),

                  // CAMADA 6: Overlays & modais sólidos condicionais.
                  if (_showStatuses)
                    Positioned.fill(
                      child: ListenableBuilder(
                        listenable: widget.battleService,
                        builder: (context, _) {
                          return InfiniteStatusPopover(
                            opponentName: widget.battleService.opponentName,
                            opponentLife: widget.battleService.opponentLife,
                            opponentStatuses:
                                widget.battleService.opponentStatuses,
                            playerName: widget.battleService.playerName,
                            playerLife: widget.battleService.playerLife,
                            playerStatuses: widget.battleService.playerStatuses,
                            onClose: () =>
                                setState(() => _showStatuses = false),
                          );
                        },
                      ),
                    ),

                  if (_showChat)
                    Positioned.fill(
                      child: BattleChatModal(
                        service: widget.battleService,
                        onReportTap: widget.onOpenReport,
                        onClose: () => setState(() => _showChat = false),
                      ),
                    ),

                  if (_overflowLaneIndex != null)
                    Positioned.fill(
                      child: ListenableBuilder(
                        listenable: widget.battleService,
                        builder: (context, _) {
                          final lanes = widget.battleService.lanes;
                          final index = _overflowLaneIndex!;
                          if (index < 0 || index >= lanes.length) {
                            return const SizedBox.shrink();
                          }
                          final lane = lanes[index];
                          final stacks = widget.scaleCalculator
                              .groupLaneIntoStacks(lane.cards);
                          return LaneOverflowInspectorModal(
                            lane: lane,
                            stacks: stacks,
                            metadataCache: widget.battleService.metadataCache,
                            onInspectCard: _inspectCard,
                            onClose: () =>
                                setState(() => _overflowLaneIndex = null),
                          );
                        },
                      ),
                    ),

                  if (_showMatchMenu)
                    Positioned.fill(
                      child: MatchMenuModal(
                        mode: widget.battleService.mode,
                        opponentName: widget.battleService.opponentName,
                        onResume: () => setState(() => _showMatchMenu = false),
                        onFinishVictory: () {
                          setState(() => _showMatchMenu = false);
                          widget.onFinishVictory();
                        },
                        onFinishDefeat: () {
                          setState(() => _showMatchMenu = false);
                          widget.onFinishDefeat();
                        },
                        onExitToHome: () {
                          setState(() => _showMatchMenu = false);
                          widget.onExitToHome();
                        },
                      ),
                    ),

                  if (_inspectedCard != null)
                    Positioned.fill(
                      child: BattleCardPeekOverlay(
                        card: _inspectedCard!,
                        onDismiss: () => setState(() => _inspectedCard = null),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
