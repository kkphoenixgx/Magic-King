import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';

/// Temas oficiais das arenas pintadas à mão do Magic King.
enum ArenaTheme {
  /// Arena do Modo Clássico / História / Custom: Mesa do Observatório (`O1`–`O17`).
  observatory,

  /// Arena do Modo Rankeado: Pergaminho Limpo (`P1`–`P18`).
  parchment;

  /// Resolve o tema de arena correspondente ao [GameMode] da partida.
  static ArenaTheme fromGameMode(GameMode mode) =>
      mode == GameMode.ranked ? ArenaTheme.parchment : ArenaTheme.observatory;

  /// Caminho do asset de fundo limpo da arena em alta resolução (`1344×756`),
  /// sem objetos chumbados (os 35 props são renderizados e animados como PNGs reais).
  String get assetPath => switch (this) {
        ArenaTheme.observatory =>
          'assets/images/battlefield_arena_observatory_clean.jpg',
        ArenaTheme.parchment => 'assets/images/battlefield_arena_bg_clean.jpg',
      };
}

/// Tiers de produção visual dos 35 objetos interativos das arenas.
enum ArenaVfxTier {
  /// Tier 1: 0 texturas novas — VFX desenhado inteiramente via Canvas procedural.
  procedural,

  /// Tier 2: sprite isolado transparente (`64–128px`) sobreposto durante o clique.
  spriteOverlay,

  /// Tier 3: mini-spritesheet horizontal de 2 a 3 quadros para objetos "hero".
  miniSpritesheet,
}

/// Estados cíclicos da Vela interativa (`O17`) na Mesa do Observatório.
enum CandleState {
  /// Vela acesa em repouso (estado inicial).
  lit,

  /// Chama intensificada com onda de calor e fagulhas (1º toque).
  flared,

  /// Chama apagada com fio de fumaça e leve sombra fria no canto (2º toque).
  extinguished;

  /// Próximo estado no ciclo interativo (`lit -> flared -> extinguished -> lit`).
  CandleState get next => switch (this) {
        CandleState.lit => CandleState.flared,
        CandleState.flared => CandleState.extinguished,
        CandleState.extinguished => CandleState.lit,
      };
}

/// Combos secretos cosméticos descobertos ao interagir com objetos específicos.
enum ArenaSecretComboKind {
  /// Observatório: `O1` (Astrolábio) + `O6` (Ampulheta) + `O16` (Bússola) em ≤ 3s.
  cosmicAlignment,

  /// Pergaminho: `P8` (Mágico) + `P9` (Tempo) + `P10` (Vento) em ≤ 3.5s.
  runicTriad,
}

/// Especificação imutável de um objeto interativo (`O1`..`O17` ou `P1`..`P18`).
@immutable
class ArenaHotspotSpec {
  final String id;
  final String label;
  final ArenaTheme theme;
  final Rect normalizedRect;
  final ArenaVfxTier tier;
  final String? assetKey;

  /// Caminho obrigatório do PNG transparente real do objeto recortado.
  final String propAssetPath;

  /// Caminho opcional do frame PNG animado/ativo (ex.: livro aberto, chama alta, runa acesa).
  final String? activeAssetPath;

  /// Caminho opcional do frame PNG secundário (ex.: vela apagada fumegante, selo de cera MK).
  final String? secondaryAssetPath;

  final int durationMs;
  final int cooldownMs;
  final String sfxHint;
  final bool fixedPitch;
  final Color primaryColor;
  final Color secondaryColor;

  const ArenaHotspotSpec({
    required this.id,
    required this.label,
    required this.theme,
    required this.normalizedRect,
    required this.tier,
    this.assetKey,
    required this.propAssetPath,
    this.activeAssetPath,
    this.secondaryAssetPath,
    required this.durationMs,
    required this.cooldownMs,
    required this.sfxHint,
    this.fixedPitch = false,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArenaHotspotSpec &&
        other.id == id &&
        other.label == label &&
        other.theme == theme &&
        other.normalizedRect == normalizedRect &&
        other.tier == tier &&
        other.assetKey == assetKey &&
        other.propAssetPath == propAssetPath &&
        other.activeAssetPath == activeAssetPath &&
        other.secondaryAssetPath == secondaryAssetPath &&
        other.durationMs == durationMs &&
        other.cooldownMs == cooldownMs &&
        other.sfxHint == sfxHint &&
        other.fixedPitch == fixedPitch &&
        other.primaryColor == primaryColor &&
        other.secondaryColor == secondaryColor;
  }

  @override
  int get hashCode => Object.hash(
        id,
        label,
        theme,
        normalizedRect,
        tier,
        assetKey,
        propAssetPath,
        activeAssetPath,
        secondaryAssetPath,
        durationMs,
        cooldownMs,
        sfxHint,
        fixedPitch,
        primaryColor,
        secondaryColor,
      );

  @override
  String toString() =>
      'ArenaHotspotSpec(id: $id, label: $label, theme: ${theme.name})';
}

/// Evento imutável disparado quando um hotspot de arena é acionado com sucesso.
@immutable
class ArenaVfxTriggerEvent {
  final ArenaHotspotSpec hotspot;
  final int triggeredAtMs;
  final CandleState? candleStateAfter;
  final ArenaSecretComboKind? secretCombo;

  const ArenaVfxTriggerEvent({
    required this.hotspot,
    required this.triggeredAtMs,
    this.candleStateAfter,
    this.secretCombo,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArenaVfxTriggerEvent &&
        other.hotspot == hotspot &&
        other.triggeredAtMs == triggeredAtMs &&
        other.candleStateAfter == candleStateAfter &&
        other.secretCombo == secretCombo;
  }

  @override
  int get hashCode => Object.hash(
        hotspot,
        triggeredAtMs,
        candleStateAfter,
        secretCombo,
      );

  @override
  String toString() =>
      'ArenaVfxTriggerEvent(id: ${hotspot.id}, at: $triggeredAtMs, '
      'candle: ${candleStateAfter?.name}, combo: ${secretCombo?.name})';
}
