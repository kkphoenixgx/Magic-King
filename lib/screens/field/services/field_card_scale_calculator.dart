import 'dart:math' as math;

import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';

/// Contrato explícito da calculadora pura de agrupamento (`×N`) e escala
/// global das cartas nas 5 faixas (`RF-UI-04`).
abstract interface class IFieldCardScaleCalculator {
  /// Agrupa cópias idênticas (`cardId` + `owner`) em montinhos `×N`,
  /// preservando a ordem de primeira aparição na faixa.
  List<FieldCardStack> groupLaneIntoStacks(List<FieldCardInstance> cards);

  /// Calcula a dimensão global uniforme das cartas a partir da faixa mais
  /// cheia (`maxSlots`), reservando espaço para `••• +N` somente quando a
  /// escala mínima legível não comportar todos os montinhos.
  FieldBoardLayoutResult computeGlobalLayout({
    required List<FieldLaneState> lanes,
    required double availableLaneWidth,
    required double availableLaneHeight,
    required bool isPortrait,
  });
}

/// Implementação determinística e sem efeitos colaterais de
/// [IFieldCardScaleCalculator].
class FieldCardScaleCalculator implements IFieldCardScaleCalculator {
  /// Proporção largura/altura padrão das cartas no campo (`~0.66`).
  final double cardAspectRatio;

  /// Teto generoso de largura em Landscape (ex.: até `56×88` proporcional).
  final double landscapeMaxCardWidth;

  /// Teto generoso de altura em Landscape.
  final double landscapeMaxCardHeight;

  /// Piso mínimo legível de largura em Landscape.
  final double landscapeMinCardWidth;

  /// Teto generoso de largura em Portrait (ex.: até `84×132` proporcional).
  final double portraitMaxCardWidth;

  /// Teto generoso de altura em Portrait.
  final double portraitMaxCardHeight;

  /// Piso mínimo legível de largura em Portrait.
  final double portraitMinCardWidth;

  /// Espaçamento preferencial entre slots em Landscape.
  final double landscapePreferredGap;

  /// Espaçamento mínimo entre slots em Landscape.
  final double landscapeMinGap;

  /// Espaçamento preferencial entre slots em Portrait.
  final double portraitPreferredGap;

  /// Espaçamento mínimo entre slots em Portrait.
  final double portraitMinGap;

  /// Largura reservada para a pílula de overflow `••• +N` em Landscape.
  final double landscapeOverflowIndicatorWidth;

  /// Largura reservada para a pílula de overflow `••• +N` em Portrait.
  final double portraitOverflowIndicatorWidth;

  const FieldCardScaleCalculator({
    this.cardAspectRatio = 0.70,
    this.landscapeMaxCardWidth = 68.0,
    this.landscapeMaxCardHeight = 98.0,
    this.landscapeMinCardWidth = 24.0,
    this.portraitMaxCardWidth = 92.0,
    this.portraitMaxCardHeight = 140.0,
    this.portraitMinCardWidth = 34.0,
    this.landscapePreferredGap = 6.0,
    this.landscapeMinGap = 3.0,
    this.portraitPreferredGap = 8.0,
    this.portraitMinGap = 4.0,
    this.landscapeOverflowIndicatorWidth = 36.0,
    this.portraitOverflowIndicatorWidth = 44.0,
  });

  @override
  List<FieldCardStack> groupLaneIntoStacks(List<FieldCardInstance> cards) {
    if (cards.isEmpty) return const [];

    final buckets = <(String, CardOwner), List<FieldCardInstance>>{};
    final order = <(String, CardOwner)>[];

    for (final card in cards) {
      final key = (card.cardId, card.owner);
      final bucket = buckets[key];
      if (bucket == null) {
        buckets[key] = <FieldCardInstance>[card];
        order.add(key);
      } else {
        bucket.add(card);
      }
    }

    final stacks = <FieldCardStack>[];
    for (final key in order) {
      final instances = List<FieldCardInstance>.unmodifiable(buckets[key]!);
      stacks.add(
        FieldCardStack(
          cardId: key.$1,
          owner: key.$2,
          highlight: _resolveStackHighlight(instances),
          instances: instances,
        ),
      );
    }

    return List<FieldCardStack>.unmodifiable(stacks);
  }

  @override
  FieldBoardLayoutResult computeGlobalLayout({
    required List<FieldLaneState> lanes,
    required double availableLaneWidth,
    required double availableLaneHeight,
    required bool isPortrait,
  }) {
    final groupedByLane = List<List<FieldCardStack>>.generate(
      lanes.length,
      (index) => groupLaneIntoStacks(lanes[index].cards),
      growable: false,
    );

    var maxSlots = 0;
    for (final stacks in groupedByLane) {
      if (stacks.length > maxSlots) {
        maxSlots = stacks.length;
      }
    }

    final safeWidth = math.max(0.0, availableLaneWidth);
    final safeHeight = math.max(0.0, availableLaneHeight);

    final maxCardWidth =
        isPortrait ? portraitMaxCardWidth : landscapeMaxCardWidth;
    final maxCardHeight =
        isPortrait ? portraitMaxCardHeight : landscapeMaxCardHeight;
    final minCardWidth =
        isPortrait ? portraitMinCardWidth : landscapeMinCardWidth;
    final preferredGap =
        isPortrait ? portraitPreferredGap : landscapePreferredGap;
    final minGap = isPortrait ? portraitMinGap : landscapeMinGap;
    final overflowWidth = isPortrait
        ? portraitOverflowIndicatorWidth
        : landscapeOverflowIndicatorWidth;

    final maxHeightAllowed = math.min(maxCardHeight, safeHeight);
    final heightConstrainedMaxWidth =
        math.min(maxCardWidth, maxHeightAllowed * cardAspectRatio);
    final effectiveMinWidth =
        math.min(minCardWidth, heightConstrainedMaxWidth);

    double cardWidth;
    double cardGap;
    var needsOverflowCheck = false;

    if (maxSlots <= 0) {
      cardWidth = heightConstrainedMaxWidth;
      cardGap = preferredGap;
    } else {
      final totalAtMax =
          maxSlots * heightConstrainedMaxWidth + (maxSlots - 1) * preferredGap;
      if (totalAtMax <= safeWidth) {
        cardWidth = heightConstrainedMaxWidth;
        cardGap = preferredGap;
      } else {
        final fitWidthAtMinGap =
            (safeWidth - (maxSlots - 1) * minGap) / maxSlots;
        if (fitWidthAtMinGap >= effectiveMinWidth) {
          cardWidth =
              fitWidthAtMinGap.clamp(effectiveMinWidth, heightConstrainedMaxWidth);
          if (maxSlots > 1) {
            final slackGap = (safeWidth - maxSlots * cardWidth) / (maxSlots - 1);
            cardGap = slackGap.clamp(minGap, preferredGap);
          } else {
            cardGap = preferredGap;
          }
        } else {
          cardWidth = effectiveMinWidth;
          cardGap = minGap;
          needsOverflowCheck = true;
        }
      }
    }

    final cardHeight = cardWidth <= 0.0
        ? 0.0
        : math.min(maxHeightAllowed, cardWidth / cardAspectRatio);

    final visibleStacksByLane = <List<FieldCardStack>>[];
    final overflowCountByLane = <int>[];

    for (final stacks in groupedByLane) {
      if (!needsOverflowCheck || stacks.isEmpty) {
        visibleStacksByLane.add(stacks);
        overflowCountByLane.add(0);
        continue;
      }

      final requiredLaneWidth =
          stacks.length * cardWidth + (stacks.length - 1) * cardGap;
      if (requiredLaneWidth <= safeWidth) {
        visibleStacksByLane.add(stacks);
        overflowCountByLane.add(0);
        continue;
      }

      final slotStride = cardWidth + cardGap;
      final usableForVisible = math.max(0.0, safeWidth - overflowWidth);
      final rawVisibleCount =
          slotStride > 0.0 ? (usableForVisible / slotStride).floor() : 0;
      final visibleCount = rawVisibleCount.clamp(0, stacks.length - 1);

      visibleStacksByLane.add(
        List<FieldCardStack>.unmodifiable(stacks.take(visibleCount)),
      );
      overflowCountByLane.add(stacks.length - visibleCount);
    }

    return FieldBoardLayoutResult(
      cardWidth: cardWidth,
      cardHeight: cardHeight,
      cardGap: cardGap,
      visibleStacksByLane: List<List<FieldCardStack>>.unmodifiable(
        visibleStacksByLane,
      ),
      overflowCountByLane: List<int>.unmodifiable(overflowCountByLane),
      maxSlotsInAnyLane: maxSlots,
    );
  }

  FieldCardHighlight _resolveStackHighlight(List<FieldCardInstance> instances) {
    FieldCardHighlight best = instances.first.highlight;
    for (final instance in instances) {
      if (_highlightPriority(instance.highlight) > _highlightPriority(best)) {
        best = instance.highlight;
      }
    }
    return best;
  }

  int _highlightPriority(FieldCardHighlight highlight) {
    return switch (highlight) {
      FieldCardHighlight.selected => 4,
      FieldCardHighlight.effectQueue => 3,
      FieldCardHighlight.player => 2,
      FieldCardHighlight.opponent => 2,
      FieldCardHighlight.none => 1,
    };
  }
}
