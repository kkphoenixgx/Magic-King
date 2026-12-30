import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_lane_zone_effect.dart';

export 'package:magic_king/screens/field/models/field_lane_zone_effect.dart';

/// Estado imutável de uma das 5 faixas horizontais (`D1..D5`) do tabuleiro.
@immutable
class FieldLaneState {
  final int laneIndex;
  final int diceValueB;
  final List<FieldCardInstance> cards;
  final FieldLaneZoneEffect? zoneEffect;

  const FieldLaneState({
    required this.laneIndex,
    this.diceValueB = 1,
    this.cards = const [],
    this.zoneEffect,
  })  : assert(laneIndex >= 0 && laneIndex <= 4, 'laneIndex deve ser 0..4.'),
        assert(diceValueB >= 1 && diceValueB <= 99, 'diceValueB deve ser 1..99.');

  /// Indica se esta faixa corresponde à linha central mágica (`D3`).
  bool get isMagicCenterLane => laneIndex == 2;

  /// Efeito visual de zona efetivo nesta faixa (em `D3`, o padrão sem override
  /// é [FieldLaneZoneEffect.magicBlue]; nas demais, [FieldLaneZoneEffect.none]).
  FieldLaneZoneEffect get effectiveZoneEffect =>
      zoneEffect ??
      (isMagicCenterLane
          ? FieldLaneZoneEffect.magicBlue
          : FieldLaneZoneEffect.none);

  /// Rótulo canônico da faixa (`D1`..`D5`).
  String get laneLabel => 'D${laneIndex + 1}';

  /// Cria uma cópia imutável alterando apenas os campos informados.
  FieldLaneState copyWith({
    int? laneIndex,
    int? diceValueB,
    List<FieldCardInstance>? cards,
    FieldLaneZoneEffect? zoneEffect,
  }) {
    return FieldLaneState(
      laneIndex: laneIndex ?? this.laneIndex,
      diceValueB: diceValueB ?? this.diceValueB,
      cards: cards ?? this.cards,
      zoneEffect: zoneEffect ?? this.zoneEffect,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FieldLaneState &&
            runtimeType == other.runtimeType &&
            laneIndex == other.laneIndex &&
            diceValueB == other.diceValueB &&
            zoneEffect == other.zoneEffect &&
            listEquals(cards, other.cards);
  }

  @override
  int get hashCode => Object.hash(
        laneIndex,
        diceValueB,
        zoneEffect,
        Object.hashAll(cards),
      );
}

/// Tipos de ícones semânticos disponíveis para contadores de status infinitos.
enum StatusCounterIconKind {
  /// Engrenagens / recursos mecânicos.
  gears,

  /// Moedas / tesouro em partida.
  coins,

  /// Modificador global de dano.
  globalDamage,

  /// Modificador global de defesa.
  globalDefense,

  /// Contadores de corrupção / abismo.
  corruption,

  /// Atraso imposto ao Ciclo Temporal.
  cycleDelay,

  /// Cargas arcanas acumuladas.
  arcaneCharges,

  /// Regeneração contínua de vida.
  regeneration,

  /// Contador customizado enviado dinamicamente pelo backend.
  custom,
}

/// Contador individual de status do jogador ou oponente exibido na placa MK e
/// expandido sem limite no `InfiniteStatusPopover` (`RF-UI-07`).
@immutable
class PlayerStatusCounter {
  final String id;
  final String label;
  final String displayValue;
  final StatusCounterIconKind iconKind;
  final Color accentColor;
  final int priority;
  final String? elementAssetPath;

  const PlayerStatusCounter({
    required this.id,
    required this.label,
    required this.displayValue,
    required this.iconKind,
    required this.accentColor,
    required this.priority,
    this.elementAssetPath,
  });

  /// Cria uma cópia imutável alterando apenas os campos informados.
  PlayerStatusCounter copyWith({
    String? id,
    String? label,
    String? displayValue,
    StatusCounterIconKind? iconKind,
    Color? accentColor,
    int? priority,
    String? elementAssetPath,
  }) {
    return PlayerStatusCounter(
      id: id ?? this.id,
      label: label ?? this.label,
      displayValue: displayValue ?? this.displayValue,
      iconKind: iconKind ?? this.iconKind,
      accentColor: accentColor ?? this.accentColor,
      priority: priority ?? this.priority,
      elementAssetPath: elementAssetPath ?? this.elementAssetPath,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PlayerStatusCounter &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            label == other.label &&
            displayValue == other.displayValue &&
            iconKind == other.iconKind &&
            accentColor == other.accentColor &&
            priority == other.priority &&
            elementAssetPath == other.elementAssetPath;
  }

  @override
  int get hashCode => Object.hash(
        id,
        label,
        displayValue,
        iconKind,
        accentColor,
        priority,
        elementAssetPath,
      );
}

/// Entrada individual da fila de efeitos especiais `1vB` (`RF-UI-09`).
@immutable
class OneVsBEntry {
  final String id;
  final String cardId;
  final String title;
  final CardOwner owner;
  final String elementAssetPath;
  final String summary;
  final bool isActive;

  const OneVsBEntry({
    required this.id,
    required this.cardId,
    required this.title,
    required this.owner,
    required this.elementAssetPath,
    required this.summary,
    this.isActive = true,
  });

  /// Cria uma cópia imutável alterando apenas os campos informados.
  OneVsBEntry copyWith({
    String? id,
    String? cardId,
    String? title,
    CardOwner? owner,
    String? elementAssetPath,
    String? summary,
    bool? isActive,
  }) {
    return OneVsBEntry(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      title: title ?? this.title,
      owner: owner ?? this.owner,
      elementAssetPath: elementAssetPath ?? this.elementAssetPath,
      summary: summary ?? this.summary,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OneVsBEntry &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            cardId == other.cardId &&
            title == other.title &&
            owner == other.owner &&
            elementAssetPath == other.elementAssetPath &&
            summary == other.summary &&
            isActive == other.isActive;
  }

  @override
  int get hashCode => Object.hash(
        id,
        cardId,
        title,
        owner,
        elementAssetPath,
        summary,
        isActive,
      );
}

/// Resultado determinístico da calculadora de escala global das 5 faixas
/// (`RF-UI-04`), contendo dimensões uniformes, montinhos visíveis e contagem de
/// overflow por faixa.
@immutable
class FieldBoardLayoutResult {
  final double cardWidth;
  final double cardHeight;
  final double cardGap;
  final List<List<FieldCardStack>> visibleStacksByLane;
  final List<int> overflowCountByLane;
  final int maxSlotsInAnyLane;

  const FieldBoardLayoutResult({
    required this.cardWidth,
    required this.cardHeight,
    required this.cardGap,
    required this.visibleStacksByLane,
    required this.overflowCountByLane,
    required this.maxSlotsInAnyLane,
  });

  /// Retorna `true` se qualquer uma das 5 faixas necessitou do indicador
  /// `••• +N` por exceder a largura útil na escala mínima legível.
  bool get hasAnyOverflow => overflowCountByLane.any((count) => count > 0);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FieldBoardLayoutResult || runtimeType != other.runtimeType) {
      return false;
    }
    if (cardWidth != other.cardWidth ||
        cardHeight != other.cardHeight ||
        cardGap != other.cardGap ||
        maxSlotsInAnyLane != other.maxSlotsInAnyLane ||
        !listEquals(overflowCountByLane, other.overflowCountByLane) ||
        visibleStacksByLane.length != other.visibleStacksByLane.length) {
      return false;
    }
    for (var i = 0; i < visibleStacksByLane.length; i++) {
      if (!listEquals(visibleStacksByLane[i], other.visibleStacksByLane[i])) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        cardWidth,
        cardHeight,
        cardGap,
        Object.hashAll(visibleStacksByLane.map(Object.hashAll)),
        Object.hashAll(overflowCountByLane),
        maxSlotsInAnyLane,
      );
}
