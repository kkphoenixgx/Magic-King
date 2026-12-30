import 'package:flutter/foundation.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';

/// Coluna do Ciclo Temporal (posições romanas `I..VI`) separada entre cartas do
/// oponente e cartas do jogador (`RF-UI-10`).
@immutable
class TemporalCycleColumn {
  final int position;
  final String romanLabel;
  final List<FieldCardInstance> opponentCards;
  final List<FieldCardInstance> playerCards;

  const TemporalCycleColumn({
    required this.position,
    required this.romanLabel,
    this.opponentCards = const [],
    this.playerCards = const [],
  }) : assert(
          position >= 1 && position <= 6,
          'position da coluna do Ciclo deve estar entre 1 e 6.',
        );

  /// Total combinado de cartas do oponente e do jogador nesta posição.
  int get totalCount => opponentCards.length + playerCards.length;

  /// Retorna `true` quando nenhum jogador possui cartas nesta posição.
  bool get isEmpty => opponentCards.isEmpty && playerCards.isEmpty;

  /// Retorna o algarismo romano canônico (`I`..`VI`) para uma posição `1..6`.
  static String romanForPosition(int position) {
    return switch (position) {
      1 => 'I',
      2 => 'II',
      3 => 'III',
      4 => 'IV',
      5 => 'V',
      6 => 'VI',
      _ => 'T>6',
    };
  }

  /// Cria uma cópia imutável alterando apenas os campos informados.
  TemporalCycleColumn copyWith({
    int? position,
    String? romanLabel,
    List<FieldCardInstance>? opponentCards,
    List<FieldCardInstance>? playerCards,
  }) {
    return TemporalCycleColumn(
      position: position ?? this.position,
      romanLabel: romanLabel ?? this.romanLabel,
      opponentCards: opponentCards ?? this.opponentCards,
      playerCards: playerCards ?? this.playerCards,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TemporalCycleColumn &&
            runtimeType == other.runtimeType &&
            position == other.position &&
            romanLabel == other.romanLabel &&
            listEquals(opponentCards, other.opponentCards) &&
            listEquals(playerCards, other.playerCards);
  }

  @override
  int get hashCode => Object.hash(
        position,
        romanLabel,
        Object.hashAll(opponentCards),
        Object.hashAll(playerCards),
      );
}

/// Mensagem imutável exibida no preview e no modal `BattleChat` (`RF-UI-11`).
@immutable
class DuelChatMessage {
  final String id;
  final String senderName;
  final bool isFromPlayer;
  final String text;
  final DateTime timestamp;
  final bool isSystemEvent;

  const DuelChatMessage({
    required this.id,
    required this.senderName,
    required this.isFromPlayer,
    required this.text,
    required this.timestamp,
    this.isSystemEvent = false,
  });

  /// Cria uma cópia imutável alterando apenas os campos informados.
  DuelChatMessage copyWith({
    String? id,
    String? senderName,
    bool? isFromPlayer,
    String? text,
    DateTime? timestamp,
    bool? isSystemEvent,
  }) {
    return DuelChatMessage(
      id: id ?? this.id,
      senderName: senderName ?? this.senderName,
      isFromPlayer: isFromPlayer ?? this.isFromPlayer,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isSystemEvent: isSystemEvent ?? this.isSystemEvent,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DuelChatMessage &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            senderName == other.senderName &&
            isFromPlayer == other.isFromPlayer &&
            text == other.text &&
            timestamp == other.timestamp &&
            isSystemEvent == other.isSystemEvent;
  }

  @override
  int get hashCode => Object.hash(
        id,
        senderName,
        isFromPlayer,
        text,
        timestamp,
        isSystemEvent,
      );
}
