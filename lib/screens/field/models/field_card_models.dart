import 'package:flutter/foundation.dart';
import 'package:magic_king/screens/field/models/field_lane_zone_effect.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';

/// Proprietário de uma carta, slot ou evento no campo de batalha.
enum CardOwner {
  /// Pertence ao adversário.
  opponent,

  /// Pertence ao jogador local.
  player,
}

/// Estado visual de moldura/destaque ao redor de uma carta real no tabuleiro.
enum FieldCardHighlight {
  /// Sem moldura especial além da borda neutra.
  none,

  /// Destaque do oponente (rosa-carmesim `#FF6B81`).
  opponent,

  /// Destaque do jogador (verde-jade `#33E8B2`).
  player,

  /// Destaque de efeito ativo ou fila arcana (`#9B72FF`).
  effectQueue,

  /// Destaque de carta selecionada ou alvo (`#FFE169`).
  selected,
}

/// Metadados imutáveis de catálogo de uma carta carregados do backend e mantidos
/// em cache local para inspeção instantânea durante o duelo (`RF-UI-05`).
@immutable
class FieldCardMetadata {
  final String cardId;
  final String name;
  final String frontAssetPath;
  final String backAssetPath;
  final String typeLabel;
  final String elementName;
  final String elementAssetPath;
  final int manaCost;
  final String damageText;
  final String lifeText;
  final String effectTitle;
  final String effectDescription;
  final List<String> synergyTags;
  final int cycleTurns;
  final bool isOnePerBattle;
  final String rankLabel;
  final FieldLaneZoneEffect? appliesZoneEffect;

  const FieldCardMetadata({
    required this.cardId,
    required this.name,
    required this.frontAssetPath,
    required this.backAssetPath,
    required this.typeLabel,
    required this.elementName,
    required this.elementAssetPath,
    required this.manaCost,
    required this.damageText,
    required this.lifeText,
    required this.effectTitle,
    required this.effectDescription,
    this.synergyTags = const [],
    this.cycleTurns = 2,
    this.isOnePerBattle = false,
    this.rankLabel = 'Comum',
    this.appliesZoneEffect,
  });

  /// Converte estes metadados para [BattleCardPeekData], mantendo compatibilidade
  /// direta com o overlay de inspeção rápida em batalha.
  BattleCardPeekData toPeekData() {
    final normalizedType = typeLabel.trim().toUpperCase();
    final normalizedRank = rankLabel.trim().toUpperCase();
    final categoryBadge = normalizedRank.isEmpty
        ? normalizedType
        : '$normalizedType · $normalizedRank';

    final trimmedTitle = effectTitle.trim();
    final trimmedDescription = effectDescription.trim();
    final combinedDescription = trimmedTitle.isEmpty
        ? trimmedDescription
        : '$trimmedTitle: $trimmedDescription';

    return BattleCardPeekData(
      name: name,
      categoryBadge: categoryBadge,
      manaCost: manaCost,
      damageLabel: damageText,
      timeLabel: '$cycleTurns',
      description: combinedDescription,
      elementNames: [elementName],
      elementAssetPaths: [elementAssetPath],
      specialBadge: isOnePerBattle ? '1VB Ativo' : null,
      artAssetPath: frontAssetPath,
    );
  }

  /// Cria uma cópia imutável alterando apenas os campos informados.
  FieldCardMetadata copyWith({
    String? cardId,
    String? name,
    String? frontAssetPath,
    String? backAssetPath,
    String? typeLabel,
    String? elementName,
    String? elementAssetPath,
    int? manaCost,
    String? damageText,
    String? lifeText,
    String? effectTitle,
    String? effectDescription,
    List<String>? synergyTags,
    int? cycleTurns,
    bool? isOnePerBattle,
    String? rankLabel,
    FieldLaneZoneEffect? appliesZoneEffect,
  }) {
    return FieldCardMetadata(
      cardId: cardId ?? this.cardId,
      name: name ?? this.name,
      frontAssetPath: frontAssetPath ?? this.frontAssetPath,
      backAssetPath: backAssetPath ?? this.backAssetPath,
      typeLabel: typeLabel ?? this.typeLabel,
      elementName: elementName ?? this.elementName,
      elementAssetPath: elementAssetPath ?? this.elementAssetPath,
      manaCost: manaCost ?? this.manaCost,
      damageText: damageText ?? this.damageText,
      lifeText: lifeText ?? this.lifeText,
      effectTitle: effectTitle ?? this.effectTitle,
      effectDescription: effectDescription ?? this.effectDescription,
      synergyTags: synergyTags ?? this.synergyTags,
      cycleTurns: cycleTurns ?? this.cycleTurns,
      isOnePerBattle: isOnePerBattle ?? this.isOnePerBattle,
      rankLabel: rankLabel ?? this.rankLabel,
      appliesZoneEffect: appliesZoneEffect ?? this.appliesZoneEffect,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FieldCardMetadata &&
            runtimeType == other.runtimeType &&
            cardId == other.cardId &&
            name == other.name &&
            frontAssetPath == other.frontAssetPath &&
            backAssetPath == other.backAssetPath &&
            typeLabel == other.typeLabel &&
            elementName == other.elementName &&
            elementAssetPath == other.elementAssetPath &&
            manaCost == other.manaCost &&
            damageText == other.damageText &&
            lifeText == other.lifeText &&
            effectTitle == other.effectTitle &&
            effectDescription == other.effectDescription &&
            listEquals(synergyTags, other.synergyTags) &&
            cycleTurns == other.cycleTurns &&
            isOnePerBattle == other.isOnePerBattle &&
            rankLabel == other.rankLabel;
  }

  @override
  int get hashCode => Object.hash(
        cardId,
        name,
        frontAssetPath,
        backAssetPath,
        typeLabel,
        elementName,
        elementAssetPath,
        manaCost,
        damageText,
        lifeText,
        effectTitle,
        effectDescription,
        Object.hashAll(synergyTags),
        cycleTurns,
        isOnePerBattle,
        rankLabel,
      );
}

/// Instância individual de uma carta em jogo (na mão, numa faixa `D1..D5` ou no
/// Ciclo Temporal).
@immutable
class FieldCardInstance {
  final String instanceId;
  final String cardId;
  final CardOwner owner;
  final FieldCardHighlight highlight;
  final bool isFaceDown;
  final bool isInCycle;
  final int cyclePosition;
  final int dubBonus;

  const FieldCardInstance({
    required this.instanceId,
    required this.cardId,
    required this.owner,
    this.highlight = FieldCardHighlight.none,
    this.isFaceDown = false,
    this.isInCycle = false,
    this.cyclePosition = 1,
    this.dubBonus = 0,
  }) : assert(
          cyclePosition >= 1 && cyclePosition <= 7,
          'cyclePosition deve estar entre 1 e 7 (7 representa T>6).',
        );

  /// Indica se a carta está posicionada no slot auxiliar de ciclo `T>6`.
  bool get isOverflowCycle => isInCycle && cyclePosition >= 7;

  /// Cria uma cópia imutável alterando apenas os campos informados.
  FieldCardInstance copyWith({
    String? instanceId,
    String? cardId,
    CardOwner? owner,
    FieldCardHighlight? highlight,
    bool? isFaceDown,
    bool? isInCycle,
    int? cyclePosition,
    int? dubBonus,
  }) {
    return FieldCardInstance(
      instanceId: instanceId ?? this.instanceId,
      cardId: cardId ?? this.cardId,
      owner: owner ?? this.owner,
      highlight: highlight ?? this.highlight,
      isFaceDown: isFaceDown ?? this.isFaceDown,
      isInCycle: isInCycle ?? this.isInCycle,
      cyclePosition: cyclePosition ?? this.cyclePosition,
      dubBonus: dubBonus ?? this.dubBonus,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FieldCardInstance &&
            runtimeType == other.runtimeType &&
            instanceId == other.instanceId &&
            cardId == other.cardId &&
            owner == other.owner &&
            highlight == other.highlight &&
            isFaceDown == other.isFaceDown &&
            isInCycle == other.isInCycle &&
            cyclePosition == other.cyclePosition &&
            dubBonus == other.dubBonus;
  }

  @override
  int get hashCode => Object.hash(
        instanceId,
        cardId,
        owner,
        highlight,
        isFaceDown,
        isInCycle,
        cyclePosition,
        dubBonus,
      );
}

/// Slot visual na faixa do tabuleiro representando uma carta única ou um
/// montinho empilhado `×N` de cópias idênticas (`cardId` + `owner`).
@immutable
class FieldCardStack {
  final String cardId;
  final CardOwner owner;
  final FieldCardHighlight highlight;
  final List<FieldCardInstance> instances;

  const FieldCardStack({
    required this.cardId,
    required this.owner,
    required this.highlight,
    required this.instances,
  }) : assert(
          instances.length > 0,
          'FieldCardStack exige pelo menos uma FieldCardInstance.',
        );

  /// Quantidade de cópias empilhadas neste slot.
  int get count => instances.length;

  /// Retorna `true` quando há 2 ou mais cópias idênticas empilhadas (`×N`).
  bool get isStack => count > 1;

  /// Carta exibida no topo do montinho.
  FieldCardInstance get topCard => instances.first;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FieldCardStack &&
            runtimeType == other.runtimeType &&
            cardId == other.cardId &&
            owner == other.owner &&
            highlight == other.highlight &&
            listEquals(instances, other.instances);
  }

  @override
  int get hashCode => Object.hash(
        cardId,
        owner,
        highlight,
        Object.hashAll(instances),
      );
}
