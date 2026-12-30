import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_cycle_chat_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/services/card_metadata_cache_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Estado visual das mãos retráteis em peek (`RF-UI-06`).
enum BattleHandState {
  /// Exibição compacta ancorada na borda (recorte superior da carta).
  collapsed,

  /// Exibição expandida com cartas inteiras prontas para leitura ou arraste.
  expanded,
}

/// Contrato explícito do service de estado interativo do Campo de Batalha
/// (`RF-UI-02` a `RF-UI-11`).
abstract interface class IFieldBattleService implements Listenable {
  GameMode get mode;
  String get opponentName;
  String get opponentSubtitle;
  String get playerName;
  String get playerSubtitle;
  int get opponentLife;
  int get playerLife;
  int get opponentDeckCount;
  int get playerDeckCount;
  int get opponentReserveCount;
  int get playerReserveCount;
  List<FieldLaneState> get lanes;
  List<FieldCardInstance> get opponentHand;
  List<FieldCardInstance> get playerHand;
  List<PlayerStatusCounter> get opponentStatuses;
  List<PlayerStatusCounter> get playerStatuses;
  List<OneVsBEntry> get oneVsBEntries;
  List<TemporalCycleColumn> get cycleColumns;
  List<FieldCardInstance> get overflowCycleCards;
  int get opponentCycleCount;
  int get playerCycleCount;
  bool get dubAllUsedThisTurn;
  List<DuelChatMessage> get chatMessages;
  int get unreadChatCount;
  DuelChatMessage? get latestChatMessage;
  BattleHandState get opponentHandState;
  BattleHandState get playerHandState;
  bool get isDraggingPlayerCard;
  bool get isCycleDrawerOpen;
  bool get isOneVsBDrawerOpen;
  ICardMetadataCacheService get metadataCache;

  void setOpponentHandState(BattleHandState state);
  void toggleOpponentHand();
  void setPlayerHandState(BattleHandState state);
  void togglePlayerHand();
  void collapseBothHands();
  void setDraggingPlayerCard(bool dragging);
  bool playCardFromHandToLane({
    required String instanceId,
    required int laneIndex,
  });
  void adjustLaneDieB(int laneIndex, int delta);
  void setLaneZoneEffect(int laneIndex, FieldLaneZoneEffect effect);
  bool dubCycleCard(String instanceId);
  bool dubAllPlayerCycle();
  void setCycleDrawerOpen(bool open);
  void toggleCycleDrawer();
  void setOneVsBDrawerOpen(bool open);
  void toggleOneVsBDrawer();
  void markChatRead();
  void sendChatMessage(String text);
  void dispose();
}

/// Implementação padrão da Fase 1 de [IFieldBattleService], inicializada com
/// estado fiel às pranchas leves (`B = 1` em todas as 5 faixas) e com factory
/// auxiliar para cenários cheios de montinhos `×N` e overflow `••• +N`.
class FieldBattleService extends ChangeNotifier implements IFieldBattleService {
  static const int _laneCount = 5;
  static const int _minDieValueB = 1;
  static const int _maxDieValueB = 99;

  @override
  final GameMode mode;

  @override
  final String opponentName;

  @override
  final String opponentSubtitle;

  @override
  final String playerName;

  @override
  final String playerSubtitle;

  @override
  final ICardMetadataCacheService metadataCache;

  final int _opponentLife;
  final int _playerLife;
  final int _opponentDeckCount;
  final int _playerDeckCount;
  final int _opponentReserveCount;
  final int _playerReserveCount;

  final List<FieldLaneState> _lanes;
  final List<FieldCardInstance> _opponentHand;
  final List<FieldCardInstance> _playerHand;
  final List<PlayerStatusCounter> _opponentStatuses;
  final List<PlayerStatusCounter> _playerStatuses;
  final List<OneVsBEntry> _oneVsBEntries;
  final List<TemporalCycleColumn> _cycleColumns;
  final List<FieldCardInstance> _overflowCycleCards;
  final List<DuelChatMessage> _chatMessages;

  bool _dubAllUsedThisTurn = false;
  int _unreadChatCount;
  BattleHandState _opponentHandState = BattleHandState.collapsed;
  BattleHandState _playerHandState = BattleHandState.collapsed;
  bool _isDraggingPlayerCard = false;
  bool _isCycleDrawerOpen = false;
  bool _isOneVsBDrawerOpen = false;
  bool _isDisposed = false;
  int _chatIdSequence = 100;

  FieldBattleService({
    required this.mode,
    this.opponentName = 'Kaelen',
    String? opponentSubtitle,
    this.playerName = 'VOCÊ',
    this.playerSubtitle = 'Mago Real',
    MatchFormat? matchFormat,
    ICardMetadataCacheService? metadataCache,
  })  : opponentSubtitle = opponentSubtitle ?? _defaultOpponentSubtitle(mode),
        metadataCache = metadataCache ?? CardMetadataCacheService(),
        _opponentLife = matchFormat?.playerHp ?? 20,
        _playerLife = matchFormat?.playerHp ?? 20,
        _opponentDeckCount = 14,
        _playerDeckCount = 9,
        _opponentReserveCount = 2,
        _playerReserveCount = 2,
        _lanes = _buildLightLanes(),
        _opponentHand = _buildInitialOpponentHand(),
        _playerHand = _buildInitialPlayerHand(),
        _opponentStatuses = _buildOpponentStatuses(),
        _playerStatuses = _buildPlayerStatuses(),
        _oneVsBEntries = _buildInitialOneVsBEntries(),
        _cycleColumns = _buildInitialCycleColumns(),
        _overflowCycleCards = _buildInitialOverflowCycleCards(),
        _chatMessages = _buildInitialChatMessages(opponentName),
        _unreadChatCount = 1;

  /// Construtor auxiliar exibindo simultaneamente zonas coloridas por efeito
  /// de carta (`sombras`, `iluminado`, `azul mágico`, `molhado`, `pegando fogo`).
  FieldBattleService.elementalZonesSample({
    required this.mode,
    this.opponentName = 'Kaelen',
    String? opponentSubtitle,
    this.playerName = 'VOCÊ',
    this.playerSubtitle = 'Mago Real',
    MatchFormat? matchFormat,
    ICardMetadataCacheService? metadataCache,
  })  : opponentSubtitle = opponentSubtitle ?? _defaultOpponentSubtitle(mode),
        metadataCache = metadataCache ?? CardMetadataCacheService(),
        _opponentLife = matchFormat?.playerHp ?? 20,
        _playerLife = matchFormat?.playerHp ?? 20,
        _opponentDeckCount = 14,
        _playerDeckCount = 9,
        _opponentReserveCount = 2,
        _playerReserveCount = 2,
        _lanes = _buildElementalZoneLanes(),
        _opponentHand = _buildInitialOpponentHand(),
        _playerHand = _buildInitialPlayerHand(),
        _opponentStatuses = _buildOpponentStatuses(),
        _playerStatuses = _buildPlayerStatuses(),
        _oneVsBEntries = _buildInitialOneVsBEntries(),
        _cycleColumns = _buildInitialCycleColumns(),
        _overflowCycleCards = _buildInitialOverflowCycleCards(),
        _chatMessages = _buildInitialChatMessages(opponentName),
        _unreadChatCount = 1;

  /// Construtor auxiliar para testes de estresse visual com montinhos `×N` e
  /// overflow `••• +N`, mantendo todas as 5 faixas iniciando com `B = 1`.
  FieldBattleService.crowdedSample({
    required this.mode,
    this.opponentName = 'Kaelen',
    String? opponentSubtitle,
    this.playerName = 'VOCÊ',
    this.playerSubtitle = 'Mago Real',
    MatchFormat? matchFormat,
    ICardMetadataCacheService? metadataCache,
  })  : opponentSubtitle = opponentSubtitle ?? _defaultOpponentSubtitle(mode),
        metadataCache = metadataCache ?? CardMetadataCacheService(),
        _opponentLife = matchFormat?.playerHp ?? 20,
        _playerLife = matchFormat?.playerHp ?? 20,
        _opponentDeckCount = 14,
        _playerDeckCount = 9,
        _opponentReserveCount = 3,
        _playerReserveCount = 3,
        _lanes = _buildCrowdedLanes(),
        _opponentHand = _buildInitialOpponentHand(),
        _playerHand = _buildInitialPlayerHand(),
        _opponentStatuses = _buildOpponentStatuses(),
        _playerStatuses = _buildPlayerStatuses(),
        _oneVsBEntries = _buildInitialOneVsBEntries(),
        _cycleColumns = _buildInitialCycleColumns(),
        _overflowCycleCards = _buildInitialOverflowCycleCards(),
        _chatMessages = _buildInitialChatMessages(opponentName),
        _unreadChatCount = 1;

  @override
  int get opponentLife => _opponentLife;

  @override
  int get playerLife => _playerLife;

  @override
  int get opponentDeckCount => _opponentDeckCount;

  @override
  int get playerDeckCount => _playerDeckCount;

  @override
  int get opponentReserveCount => _opponentReserveCount;

  @override
  int get playerReserveCount => _playerReserveCount;

  @override
  List<FieldLaneState> get lanes => List<FieldLaneState>.unmodifiable(_lanes);

  @override
  List<FieldCardInstance> get opponentHand =>
      List<FieldCardInstance>.unmodifiable(_opponentHand);

  @override
  List<FieldCardInstance> get playerHand =>
      List<FieldCardInstance>.unmodifiable(_playerHand);

  @override
  List<PlayerStatusCounter> get opponentStatuses =>
      List<PlayerStatusCounter>.unmodifiable(_opponentStatuses);

  @override
  List<PlayerStatusCounter> get playerStatuses =>
      List<PlayerStatusCounter>.unmodifiable(_playerStatuses);

  @override
  List<OneVsBEntry> get oneVsBEntries =>
      List<OneVsBEntry>.unmodifiable(_oneVsBEntries);

  @override
  List<TemporalCycleColumn> get cycleColumns =>
      List<TemporalCycleColumn>.unmodifiable(_cycleColumns);

  @override
  List<FieldCardInstance> get overflowCycleCards =>
      List<FieldCardInstance>.unmodifiable(_overflowCycleCards);

  @override
  int get opponentCycleCount {
    var total = 0;
    for (final column in _cycleColumns) {
      total += column.opponentCards.length;
    }
    for (final card in _overflowCycleCards) {
      if (card.owner == CardOwner.opponent) total++;
    }
    return total;
  }

  @override
  int get playerCycleCount {
    var total = 0;
    for (final column in _cycleColumns) {
      total += column.playerCards.length;
    }
    for (final card in _overflowCycleCards) {
      if (card.owner == CardOwner.player) total++;
    }
    return total;
  }

  @override
  bool get dubAllUsedThisTurn => _dubAllUsedThisTurn;

  @override
  List<DuelChatMessage> get chatMessages =>
      List<DuelChatMessage>.unmodifiable(_chatMessages);

  @override
  int get unreadChatCount => _unreadChatCount;

  @override
  DuelChatMessage? get latestChatMessage =>
      _chatMessages.isEmpty ? null : _chatMessages.last;

  @override
  BattleHandState get opponentHandState => _opponentHandState;

  @override
  BattleHandState get playerHandState => _playerHandState;

  @override
  bool get isDraggingPlayerCard => _isDraggingPlayerCard;

  @override
  bool get isCycleDrawerOpen => _isCycleDrawerOpen;

  @override
  bool get isOneVsBDrawerOpen => _isOneVsBDrawerOpen;

  @override
  void setOpponentHandState(BattleHandState state) {
    if (_opponentHandState == state) return;
    _opponentHandState = state;
    _notifySafe();
  }

  @override
  void toggleOpponentHand() {
    setOpponentHandState(
      _opponentHandState == BattleHandState.collapsed
          ? BattleHandState.expanded
          : BattleHandState.collapsed,
    );
  }

  @override
  void setPlayerHandState(BattleHandState state) {
    if (_playerHandState == state) return;
    _playerHandState = state;
    _notifySafe();
  }

  @override
  void togglePlayerHand() {
    setPlayerHandState(
      _playerHandState == BattleHandState.collapsed
          ? BattleHandState.expanded
          : BattleHandState.collapsed,
    );
  }

  @override
  void collapseBothHands() {
    if (_opponentHandState == BattleHandState.collapsed &&
        _playerHandState == BattleHandState.collapsed) {
      return;
    }
    _opponentHandState = BattleHandState.collapsed;
    _playerHandState = BattleHandState.collapsed;
    _notifySafe();
  }

  @override
  void setDraggingPlayerCard(bool dragging) {
    var changed = _isDraggingPlayerCard != dragging;
    _isDraggingPlayerCard = dragging;

    // RF-UI-06: ao iniciar arrasto com a mão aberta, retrai a mão para liberar o campo.
    if (dragging && _playerHandState == BattleHandState.expanded) {
      _playerHandState = BattleHandState.collapsed;
      changed = true;
    }

    if (changed) {
      _notifySafe();
    }
  }

  @override
  bool playCardFromHandToLane({
    required String instanceId,
    required int laneIndex,
  }) {
    if (laneIndex < 0 || laneIndex >= _laneCount) return false;
    final handIndex =
        _playerHand.indexWhere((card) => card.instanceId == instanceId);
    if (handIndex < 0) return false;

    final playedCard = _playerHand.removeAt(handIndex).copyWith(
          isFaceDown: false,
          isInCycle: false,
          highlight: FieldCardHighlight.player,
        );

    final targetLane = _lanes[laneIndex];
    final cardZoneEffect = metadataCache.getMetadata(playedCard.cardId).appliesZoneEffect;
    _lanes[laneIndex] = targetLane.copyWith(
      cards: List<FieldCardInstance>.unmodifiable([
        ...targetLane.cards,
        playedCard,
      ]),
      zoneEffect: cardZoneEffect ?? targetLane.zoneEffect,
    );
    _isDraggingPlayerCard = false;
    _notifySafe();
    return true;
  }

  @override
  void setLaneZoneEffect(int laneIndex, FieldLaneZoneEffect effect) {
    if (laneIndex < 0 || laneIndex >= _laneCount) return;
    final lane = _lanes[laneIndex];
    if (lane.effectiveZoneEffect == effect && lane.zoneEffect == effect) {
      return;
    }
    _lanes[laneIndex] = lane.copyWith(zoneEffect: effect);
    _notifySafe();
  }

  @override
  void adjustLaneDieB(int laneIndex, int delta) {
    if (laneIndex < 0 || laneIndex >= _laneCount || delta == 0) return;
    final lane = _lanes[laneIndex];
    final nextValue = (lane.diceValueB + delta).clamp(
      _minDieValueB,
      _maxDieValueB,
    );
    if (nextValue == lane.diceValueB) return;

    _lanes[laneIndex] = lane.copyWith(diceValueB: nextValue);
    _notifySafe();
  }

  @override
  bool dubCycleCard(String instanceId) {
    // 1. Procura nas colunas I..VI (apenas cartas do jogador).
    for (var colIndex = 0; colIndex < _cycleColumns.length; colIndex++) {
      final column = _cycleColumns[colIndex];
      final cardIndex = column.playerCards.indexWhere(
        (card) => card.instanceId == instanceId,
      );
      if (cardIndex < 0) continue;

      final updatedSource = List<FieldCardInstance>.of(column.playerCards);
      final targetCard = updatedSource.removeAt(cardIndex);
      _cycleColumns[colIndex] = column.copyWith(
        playerCards: List<FieldCardInstance>.unmodifiable(updatedSource),
      );

      if (column.position <= 1) {
        _returnCycleCardToPlayerHand(targetCard);
      } else {
        final nextPos = column.position - 1;
        final destIndex = nextPos - 1;
        final destColumn = _cycleColumns[destIndex];
        _cycleColumns[destIndex] = destColumn.copyWith(
          playerCards: List<FieldCardInstance>.unmodifiable([
            ...destColumn.playerCards,
            targetCard.copyWith(
              isInCycle: true,
              cyclePosition: nextPos,
              dubBonus: targetCard.dubBonus + 1,
            ),
          ]),
        );
      }

      _notifySafe();
      return true;
    }

    // 2. Procura nas cartas de overflow T>6 (move para coluna VI).
    final overflowIndex = _overflowCycleCards.indexWhere(
      (card) =>
          card.instanceId == instanceId && card.owner == CardOwner.player,
    );
    if (overflowIndex < 0) return false;

    final targetCard = _overflowCycleCards.removeAt(overflowIndex);
    final lastColumn = _cycleColumns.last;
    _cycleColumns[_cycleColumns.length - 1] = lastColumn.copyWith(
      playerCards: List<FieldCardInstance>.unmodifiable([
        ...lastColumn.playerCards,
        targetCard.copyWith(
          isInCycle: true,
          cyclePosition: 6,
          dubBonus: targetCard.dubBonus + 1,
        ),
      ]),
    );
    _notifySafe();
    return true;
  }

  @override
  bool dubAllPlayerCycle() {
    if (_dubAllUsedThisTurn || playerCycleCount == 0) return false;

    final nextByPosition = <int, List<FieldCardInstance>>{
      for (var pos = 1; pos <= 6; pos++) pos: <FieldCardInstance>[],
    };

    for (final column in _cycleColumns) {
      for (final card in column.playerCards) {
        if (column.position <= 1) {
          _returnCycleCardToPlayerHand(card);
        } else {
          final nextPos = column.position - 1;
          nextByPosition[nextPos]!.add(
            card.copyWith(
              isInCycle: true,
              cyclePosition: nextPos,
              dubBonus: card.dubBonus + 1,
            ),
          );
        }
      }
    }

    final remainingOverflow = <FieldCardInstance>[];
    for (final card in _overflowCycleCards) {
      if (card.owner == CardOwner.player) {
        nextByPosition[6]!.add(
          card.copyWith(
            isInCycle: true,
            cyclePosition: 6,
            dubBonus: card.dubBonus + 1,
          ),
        );
      } else {
        remainingOverflow.add(card);
      }
    }

    for (var colIndex = 0; colIndex < _cycleColumns.length; colIndex++) {
      final pos = colIndex + 1;
      _cycleColumns[colIndex] = _cycleColumns[colIndex].copyWith(
        playerCards: List<FieldCardInstance>.unmodifiable(nextByPosition[pos]!),
      );
    }

    _overflowCycleCards
      ..clear()
      ..addAll(remainingOverflow);

    _dubAllUsedThisTurn = true;
    _notifySafe();
    return true;
  }

  @override
  void setCycleDrawerOpen(bool open) {
    if (_isCycleDrawerOpen == open) return;
    _isCycleDrawerOpen = open;
    _notifySafe();
  }

  @override
  void toggleCycleDrawer() {
    setCycleDrawerOpen(!_isCycleDrawerOpen);
  }

  @override
  void setOneVsBDrawerOpen(bool open) {
    if (_isOneVsBDrawerOpen == open) return;
    _isOneVsBDrawerOpen = open;
    _notifySafe();
  }

  @override
  void toggleOneVsBDrawer() {
    setOneVsBDrawerOpen(!_isOneVsBDrawerOpen);
  }

  @override
  void markChatRead() {
    if (_unreadChatCount == 0) return;
    _unreadChatCount = 0;
    _notifySafe();
  }

  @override
  void sendChatMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _chatMessages.add(
      DuelChatMessage(
        id: 'chat_${++_chatIdSequence}',
        senderName: playerName,
        isFromPlayer: true,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    );
    _unreadChatCount = 0;
    _notifySafe();
  }

  void _returnCycleCardToPlayerHand(FieldCardInstance card) {
    _playerHand.add(
      card.copyWith(
        isFaceDown: false,
        isInCycle: false,
        cyclePosition: 1,
        highlight: FieldCardHighlight.player,
        dubBonus: card.dubBonus + 1,
      ),
    );
  }

  void _notifySafe() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  static String _defaultOpponentSubtitle(GameMode mode) {
    return switch (mode) {
      GameMode.classic => 'Observatório · Prata I',
      GameMode.story => 'Guardião da Torre',
      GameMode.ranked => 'Ouro II · 1.480 LP',
      GameMode.custom => 'Sala Privada',
    };
  }

  /// Faixas leves fiéis às pranchas `field_landscape_light` / `field_portrait_light`.
  static List<FieldLaneState> _buildElementalZoneLanes() {
    final base = _buildLightLanes();
    const effects = <FieldLaneZoneEffect>[
      FieldLaneZoneEffect.shadow,
      FieldLaneZoneEffect.illuminated,
      FieldLaneZoneEffect.magicBlue,
      FieldLaneZoneEffect.wet,
      FieldLaneZoneEffect.burning,
    ];
    return List<FieldLaneState>.generate(
      _laneCount,
      (index) => base[index].copyWith(zoneEffect: effects[index]),
    );
  }

  static List<FieldLaneState> _buildLightLanes() {
    return <FieldLaneState>[
      const FieldLaneState(
        laneIndex: 0,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'lane_0_op_1',
            cardId: 'selo_abismo',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
          FieldCardInstance(
            instanceId: 'lane_0_pl_1',
            cardId: 'escudo_jade',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 1,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'lane_1_pl_1',
            cardId: 'engrenagem_arcana',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 2,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'lane_2_op_1',
            cardId: 'guardiao_temporal',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
          FieldCardInstance(
            instanceId: 'lane_2_pl_1',
            cardId: 'fenix_de_cura',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 3,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'lane_3_op_1',
            cardId: 'lamina_solar',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 4,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'lane_4_pl_1',
            cardId: 'sopro_vento',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
        ],
      ),
    ];
  }

  /// Faixas cheias para testes de montinhos `×N` e overflow `••• +N`.
  static List<FieldLaneState> _buildCrowdedLanes() {
    const crowdedCardIds = [
      'fenix_de_cura',
      'guardiao_temporal',
      'engrenagem_arcana',
      'escudo_jade',
      'lamina_solar',
      'selo_abismo',
      'sopro_vento',
      'coroa_real',
    ];

    final crowdedD3Cards = <FieldCardInstance>[
      // 3 cópias idênticas da Fênix de Cura -> montinho ×3
      const FieldCardInstance(
        instanceId: 'crowd_d3_fenix_1',
        cardId: 'fenix_de_cura',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'crowd_d3_fenix_2',
        cardId: 'fenix_de_cura',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'crowd_d3_fenix_3',
        cardId: 'fenix_de_cura',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      // 2 cópias idênticas de Selo do Abismo -> montinho ×2
      const FieldCardInstance(
        instanceId: 'crowd_d3_selo_1',
        cardId: 'selo_abismo',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
      ),
      const FieldCardInstance(
        instanceId: 'crowd_d3_selo_2',
        cardId: 'selo_abismo',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
      ),
      // Muitos slots distintos para disparar overflow ••• +N em 16:9 e 20:9
      for (var i = 0; i < 12; i++)
        FieldCardInstance(
          instanceId: 'crowd_d3_pl_$i',
          cardId: '${crowdedCardIds[i % crowdedCardIds.length]}_p$i',
          owner: CardOwner.player,
          highlight: FieldCardHighlight.player,
        ),
      for (var i = 0; i < 12; i++)
        FieldCardInstance(
          instanceId: 'crowd_d3_op_$i',
          cardId: '${crowdedCardIds[i % crowdedCardIds.length]}_o$i',
          owner: CardOwner.opponent,
          highlight: FieldCardHighlight.opponent,
        ),
    ];

    return <FieldLaneState>[
      const FieldLaneState(
        laneIndex: 0,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'crowd_d1_1',
            cardId: 'escudo_jade',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
          FieldCardInstance(
            instanceId: 'crowd_d1_2',
            cardId: 'escudo_jade',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
          FieldCardInstance(
            instanceId: 'crowd_d1_3',
            cardId: 'selo_abismo',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 1,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'crowd_d2_1',
            cardId: 'engrenagem_arcana',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
          FieldCardInstance(
            instanceId: 'crowd_d2_2',
            cardId: 'guardiao_temporal',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
        ],
      ),
      FieldLaneState(
        laneIndex: 2,
        diceValueB: 1,
        cards: List<FieldCardInstance>.unmodifiable(crowdedD3Cards),
      ),
      const FieldLaneState(
        laneIndex: 3,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'crowd_d4_1',
            cardId: 'lamina_solar',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
          ),
          FieldCardInstance(
            instanceId: 'crowd_d4_2',
            cardId: 'sopro_vento',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
          ),
        ],
      ),
      const FieldLaneState(
        laneIndex: 4,
        diceValueB: 1,
        cards: [
          FieldCardInstance(
            instanceId: 'crowd_d5_1',
            cardId: 'coroa_real',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.effectQueue,
          ),
        ],
      ),
    ];
  }

  static List<FieldCardInstance> _buildInitialOpponentHand() {
    return <FieldCardInstance>[
      const FieldCardInstance(
        instanceId: 'op_hand_1',
        cardId: 'selo_abismo',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
        isFaceDown: true,
      ),
      const FieldCardInstance(
        instanceId: 'op_hand_2',
        cardId: 'guardiao_temporal',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
        isFaceDown: true,
      ),
      const FieldCardInstance(
        instanceId: 'op_hand_3',
        cardId: 'lamina_solar',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
        isFaceDown: true,
      ),
      const FieldCardInstance(
        instanceId: 'op_hand_4',
        cardId: 'sopro_vento',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
        isFaceDown: true,
      ),
      const FieldCardInstance(
        instanceId: 'op_hand_5',
        cardId: 'engrenagem_arcana',
        owner: CardOwner.opponent,
        highlight: FieldCardHighlight.opponent,
        isFaceDown: true,
      ),
    ];
  }

  static List<FieldCardInstance> _buildInitialPlayerHand() {
    return <FieldCardInstance>[
      const FieldCardInstance(
        instanceId: 'pl_hand_1',
        cardId: 'fenix_de_cura',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'pl_hand_2',
        cardId: 'lamina_solar',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'pl_hand_3',
        cardId: 'escudo_jade',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'pl_hand_4',
        cardId: 'guardiao_temporal',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
      const FieldCardInstance(
        instanceId: 'pl_hand_5',
        cardId: 'sopro_vento',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
      ),
    ];
  }

  static List<PlayerStatusCounter> _buildOpponentStatuses() {
    return const <PlayerStatusCounter>[
      PlayerStatusCounter(
        id: 'op_gears',
        label: 'Engrenagens',
        displayValue: '3',
        iconKind: StatusCounterIconKind.gears,
        accentColor: Color(0xFFFFE169),
        priority: 0,
      ),
      PlayerStatusCounter(
        id: 'op_coins',
        label: 'Moedas',
        displayValue: '4',
        iconKind: StatusCounterIconKind.coins,
        accentColor: Color(0xFFFFC95C),
        priority: 1,
      ),
      PlayerStatusCounter(
        id: 'op_global_dmg',
        label: 'Dano Global',
        displayValue: '+1',
        iconKind: StatusCounterIconKind.globalDamage,
        accentColor: Color(0xFFFF6B81),
        priority: 2,
      ),
      PlayerStatusCounter(
        id: 'op_global_def',
        label: 'Defesa Global',
        displayValue: '+1',
        iconKind: StatusCounterIconKind.globalDefense,
        accentColor: Color(0xFF54C2FF),
        priority: 3,
      ),
      PlayerStatusCounter(
        id: 'op_corruption',
        label: 'Corrupção',
        displayValue: '2',
        iconKind: StatusCounterIconKind.corruption,
        accentColor: Color(0xFFC47BFF),
        priority: 4,
        elementAssetPath: ElementAssets.abismo,
      ),
      PlayerStatusCounter(
        id: 'op_cycle_delay',
        label: 'Atraso Ciclo',
        displayValue: '+1T',
        iconKind: StatusCounterIconKind.cycleDelay,
        accentColor: Color(0xFFFF9A76),
        priority: 5,
        elementAssetPath: ElementAssets.tempo,
      ),
    ];
  }

  static List<PlayerStatusCounter> _buildPlayerStatuses() {
    return const <PlayerStatusCounter>[
      PlayerStatusCounter(
        id: 'pl_gears',
        label: 'Engrenagens',
        displayValue: '4',
        iconKind: StatusCounterIconKind.gears,
        accentColor: Color(0xFFFFE169),
        priority: 0,
      ),
      PlayerStatusCounter(
        id: 'pl_coins',
        label: 'Moedas',
        displayValue: '5',
        iconKind: StatusCounterIconKind.coins,
        accentColor: Color(0xFFFFC95C),
        priority: 1,
      ),
      PlayerStatusCounter(
        id: 'pl_global_dmg',
        label: 'Dano Global',
        displayValue: '+2',
        iconKind: StatusCounterIconKind.globalDamage,
        accentColor: Color(0xFFFF6B81),
        priority: 2,
      ),
      PlayerStatusCounter(
        id: 'pl_global_def',
        label: 'Defesa Global',
        displayValue: '+1',
        iconKind: StatusCounterIconKind.globalDefense,
        accentColor: Color(0xFF33E8B2),
        priority: 3,
      ),
      PlayerStatusCounter(
        id: 'pl_arcane_charges',
        label: 'Cargas Arcanas',
        displayValue: '3',
        iconKind: StatusCounterIconKind.arcaneCharges,
        accentColor: Color(0xFF9B72FF),
        priority: 4,
        elementAssetPath: ElementAssets.arcano,
      ),
      PlayerStatusCounter(
        id: 'pl_regeneration',
        label: 'Regeneração',
        displayValue: '+1/T',
        iconKind: StatusCounterIconKind.regeneration,
        accentColor: Color(0xFF66FFCC),
        priority: 5,
        elementAssetPath: ElementAssets.cura,
      ),
    ];
  }

  static List<OneVsBEntry> _buildInitialOneVsBEntries() {
    return const <OneVsBEntry>[
      OneVsBEntry(
        id: '1vb_1',
        cardId: 'fenix_de_cura',
        title: 'Renascimento Solar',
        owner: CardOwner.player,
        elementAssetPath: ElementAssets.cura,
        summary: 'Restaura +2 de vida ao ativar DUB no Ciclo Temporal.',
      ),
      OneVsBEntry(
        id: '1vb_2',
        cardId: 'selo_abismo',
        title: 'Eco Corrompido',
        owner: CardOwner.opponent,
        elementAssetPath: ElementAssets.abismo,
        summary: 'Aplica +1 Corrupção ao início do combate em D3.',
      ),
      OneVsBEntry(
        id: '1vb_3',
        cardId: 'coroa_real',
        title: 'Decreto do Rei Mágico',
        owner: CardOwner.player,
        elementAssetPath: ElementAssets.primordial,
        summary: 'Concede +1 Dano Global e +1 Defesa Global contínuos.',
      ),
      OneVsBEntry(
        id: '1vb_4',
        cardId: 'guardiao_temporal',
        title: 'Âncora de Cronos',
        owner: CardOwner.player,
        elementAssetPath: ElementAssets.tempo,
        summary: 'Reduz em 1 o tempo da próxima carta aliada no Ciclo.',
      ),
      OneVsBEntry(
        id: '1vb_5',
        cardId: 'lamina_solar',
        title: 'Fulgor em Fila',
        owner: CardOwner.opponent,
        elementAssetPath: ElementAssets.luz,
        summary: 'Amplifica o próximo ataque solar na faixa D3.',
        isActive: false,
      ),
    ];
  }

  /// Ciclo inicial com 5 cartas do oponente e 5 cartas do jogador em `I..VI`
  /// (+ 2 cartas do jogador em `T>6`, totalizando 5 oponente e 7 jogador).
  static List<TemporalCycleColumn> _buildInitialCycleColumns() {
    return <TemporalCycleColumn>[
      const TemporalCycleColumn(
        position: 1,
        romanLabel: 'I',
        opponentCards: [
          FieldCardInstance(
            instanceId: 'cyc_op_1',
            cardId: 'sopro_vento',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
            isInCycle: true,
            cyclePosition: 1,
          ),
        ],
        playerCards: [
          FieldCardInstance(
            instanceId: 'cyc_pl_1',
            cardId: 'fenix_de_cura',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
            isInCycle: true,
            cyclePosition: 1,
          ),
        ],
      ),
      const TemporalCycleColumn(
        position: 2,
        romanLabel: 'II',
        opponentCards: [
          FieldCardInstance(
            instanceId: 'cyc_op_2',
            cardId: 'engrenagem_arcana',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
            isInCycle: true,
            cyclePosition: 2,
          ),
        ],
        playerCards: [
          FieldCardInstance(
            instanceId: 'cyc_pl_2',
            cardId: 'escudo_jade',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
            isInCycle: true,
            cyclePosition: 2,
          ),
        ],
      ),
      const TemporalCycleColumn(
        position: 3,
        romanLabel: 'III',
        opponentCards: [
          FieldCardInstance(
            instanceId: 'cyc_op_3',
            cardId: 'lamina_solar',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
            isInCycle: true,
            cyclePosition: 3,
          ),
        ],
        playerCards: [
          FieldCardInstance(
            instanceId: 'cyc_pl_3',
            cardId: 'guardiao_temporal',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
            isInCycle: true,
            cyclePosition: 3,
          ),
        ],
      ),
      const TemporalCycleColumn(
        position: 4,
        romanLabel: 'IV',
        opponentCards: [
          FieldCardInstance(
            instanceId: 'cyc_op_4',
            cardId: 'selo_abismo',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
            isInCycle: true,
            cyclePosition: 4,
          ),
        ],
        playerCards: [
          FieldCardInstance(
            instanceId: 'cyc_pl_4',
            cardId: 'lamina_solar',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
            isInCycle: true,
            cyclePosition: 4,
          ),
        ],
      ),
      const TemporalCycleColumn(
        position: 5,
        romanLabel: 'V',
        opponentCards: [],
        playerCards: [
          FieldCardInstance(
            instanceId: 'cyc_pl_5',
            cardId: 'engrenagem_arcana',
            owner: CardOwner.player,
            highlight: FieldCardHighlight.player,
            isInCycle: true,
            cyclePosition: 5,
          ),
        ],
      ),
      const TemporalCycleColumn(
        position: 6,
        romanLabel: 'VI',
        opponentCards: [
          FieldCardInstance(
            instanceId: 'cyc_op_5',
            cardId: 'coroa_real',
            owner: CardOwner.opponent,
            highlight: FieldCardHighlight.opponent,
            isInCycle: true,
            cyclePosition: 6,
          ),
        ],
        playerCards: [],
      ),
    ];
  }

  /// Cartas além da posição `VI` exibidas no slot auxiliar `T>6 · +2`.
  static List<FieldCardInstance> _buildInitialOverflowCycleCards() {
    return <FieldCardInstance>[
      const FieldCardInstance(
        instanceId: 'cyc_pl_6',
        cardId: 'coroa_real',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
        isInCycle: true,
        cyclePosition: 7,
      ),
      const FieldCardInstance(
        instanceId: 'cyc_pl_7',
        cardId: 'sopro_vento',
        owner: CardOwner.player,
        highlight: FieldCardHighlight.player,
        isInCycle: true,
        cyclePosition: 7,
      ),
    ];
  }

  static List<DuelChatMessage> _buildInitialChatMessages(String opponentName) {
    final now = DateTime.now();
    return <DuelChatMessage>[
      DuelChatMessage(
        id: 'chat_1',
        senderName: 'Sistema',
        isFromPlayer: false,
        text: 'Duelo iniciado · Todos os 5 dados iniciam em B = 1.',
        timestamp: now.subtract(const Duration(minutes: 2)),
        isSystemEvent: true,
      ),
      DuelChatMessage(
        id: 'chat_2',
        senderName: opponentName,
        isFromPlayer: false,
        text: 'Boa sorte no observatório!',
        timestamp: now.subtract(const Duration(minutes: 1, seconds: 20)),
      ),
      DuelChatMessage(
        id: 'chat_3',
        senderName: 'VOCÊ',
        isFromPlayer: true,
        text: 'Valeu! Bom duelo.',
        timestamp: now.subtract(const Duration(seconds: 48)),
      ),
      DuelChatMessage(
        id: 'chat_4',
        senderName: opponentName,
        isFromPlayer: false,
        text: 'Boa!',
        timestamp: now.subtract(const Duration(seconds: 12)),
      ),
    ];
  }
}
