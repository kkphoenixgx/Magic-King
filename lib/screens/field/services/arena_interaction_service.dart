import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:magic_king/screens/field/models/arena_hotspot_models.dart';

/// Contrato explícito do serviço de interatividade dos 35 objetos das arenas.
abstract interface class IArenaInteractionService implements Listenable {
  /// Tema ativo da arena (Observatório ou Pergaminho).
  ArenaTheme get theme;

  /// Lista imutável de hotspots do tema ativo (17 no Observatório, 18 no Pergaminho).
  List<ArenaHotspotSpec> get hotspots;

  /// Estado atual da Vela (`O17`) na Mesa do Observatório.
  CandleState get candleState;

  /// Último evento de hotspot disparado com sucesso, ou `null` se nenhum ocorreu.
  ArenaVfxTriggerEvent? get lastEvent;

  /// Contador monotônico incrementado a cada disparo bem-sucedido.
  int get triggerSequence;

  /// Quantidade de combos secretos cosméticos ativados na partida.
  int get secretComboCount;

  /// Último combo secreto ativado na partida, ou `null`.
  ArenaSecretComboKind? get lastSecretCombo;

  /// Converte um retângulo normalizado `(nx, ny, nw, nh)` da arte base da arena
  /// para coordenadas de viewport aplicando exatamente a mesma projeção
  /// `BoxFit.cover` (+ rotação `-90°` anti-horária em Portrait) do fundo.
  Rect mapNormalizedRectToViewport(
    Rect normalizedRect, {
    required Size viewportSize,
    required bool isPortrait,
  });

  /// Realiza hit-test em [localPosition], ignorando hotspots fora do viewport
  /// visível ou cujo centro esteja oculto sob [excludedTopBand]/[excludedBottomBand].
  ArenaHotspotSpec? hitTestViewport(
    Offset localPosition, {
    required Size viewportSize,
    required bool isPortrait,
    Rect? excludedTopBand,
    Rect? excludedBottomBand,
  });

  /// Tenta acionar o hotspot [hotspotId], aplicando cooldown individual,
  /// ciclo da Vela (`O17`), detecção dos 2 Combos Secretos e hook opcional de SFX.
  ArenaVfxTriggerEvent? triggerHotspot(
    String hotspotId, {
    int? nowMs,
  });

  /// Libera recursos do serviço.
  void dispose();
}

/// Implementação padrão de [IArenaInteractionService] contendo o catálogo oficial
/// dos 35 objetos interativos (`O1`–`O17` e `P1`–`P18`), cooldowns individuais,
/// estados da Vela (`O17`) e detecção dos 2 Combos Secretos.
class ArenaInteractionService extends ChangeNotifier
    implements IArenaInteractionService {
  /// Resolução intrínseca oficial das imagens de arena (`1344×756`, 16:9).
  static const Size defaultArenaImageSize = Size(1344.0, 756.0);

  /// Janela máxima (ms) para o Combo 1 — Alinhamento Cósmico (`O1 + O6 + O16`).
  static const int cosmicComboWindowMs = 3000;

  /// Janela máxima (ms) para o Combo 2 — Tríade Rúnica (`P8 + P9 + P10`).
  static const int runicComboWindowMs = 3500;

  /// Cooldown global (ms) após ativar um combo secreto.
  static const int secretComboCooldownMs = 8000;

  static const Set<String> _cosmicComboIds = {'O1', 'O6', 'O16'};
  static const Set<String> _runicComboIds = {'P8', 'P9', 'P10'};

  /// Catálogo imutável dos 17 objetos da Arena Clássica (Mesa do Observatório),
  /// com coordenadas normalizadas pixel-exatas no espaço nativo `1344×756`.
  static const List<ArenaHotspotSpec> observatoryHotspots = [
    ArenaHotspotSpec(
      id: 'O1',
      label: 'Astrolábio de Latão',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.0521, 0.0794, 0.1451, 0.2857),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'o1_astrolabe_rings',
      propAssetPath: 'assets/images/arena_props/observatory/o1.png',
      durationMs: 780,
      cooldownMs: 650,
      sfxHint: 'Sino metálico suave',
      primaryColor: Color(0xFFFFD873),
      secondaryColor: Color(0xFF54C2FF),
    ),
    ArenaHotspotSpec(
      id: 'O2',
      label: 'Pergaminho Estelar',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.2098, 0.0635, 0.1682, 0.2011),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o2.png',
      durationMs: 950,
      cooldownMs: 800,
      sfxHint: 'Farfalhar de papel seco',
      primaryColor: Color(0xFFFFE169),
      secondaryColor: Color(0xFFE84364),
    ),
    ArenaHotspotSpec(
      id: 'O3',
      label: 'Tinteiro de Vidro',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.3951, 0.0913, 0.0543, 0.1138),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o3.png',
      durationMs: 620,
      cooldownMs: 500,
      sfxHint: 'Tilintar de vidro leve',
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF1E3A8A),
    ),
    ArenaHotspotSpec(
      id: 'O4',
      label: 'Pena de Escrever',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.4278, 0.0688, 0.1220, 0.1839),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'quill_feather_overlay',
      propAssetPath: 'assets/images/arena_props/observatory/o4.png',
      durationMs: 700,
      cooldownMs: 600,
      sfxHint: 'Traço de pena no papel',
      primaryColor: Color(0xFFFFE5A0),
      secondaryColor: Color(0xFFFFF4D6),
    ),
    ArenaHotspotSpec(
      id: 'O5',
      label: 'Lupa de Latão',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.5677, 0.0926, 0.1124, 0.1614),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o5.png',
      durationMs: 640,
      cooldownMs: 550,
      sfxHint: 'Brilho agudo de cristal',
      primaryColor: Color(0xFFE0F7FF),
      secondaryColor: Color(0xFFFFD97D),
    ),
    ArenaHotspotSpec(
      id: 'O6',
      label: 'Ampulheta Dourada',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.7016, 0.0754, 0.1027, 0.2116),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'hourglass_gold_overlay',
      propAssetPath: 'assets/images/arena_props/observatory/o6.png',
      durationMs: 920,
      cooldownMs: 900,
      sfxHint: 'Escorrer de areia fina',
      primaryColor: Color(0xFFFFD166),
      secondaryColor: Color(0xFFFFF2B2),
    ),
    ArenaHotspotSpec(
      id: 'O7',
      label: 'Grimório Encadernado',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.7999, 0.0979, 0.1421, 0.2751),
      tier: ArenaVfxTier.miniSpritesheet,
      assetKey: 'o7_grimoire_sheet_3f',
      propAssetPath: 'assets/images/arena_props/observatory/o7.png',
      activeAssetPath: 'assets/images/arena_props/observatory/o7_open.png',
      durationMs: 860,
      cooldownMs: 850,
      sfxHint: 'Livro abrindo + aura',
      primaryColor: Color(0xFFC084FC),
      secondaryColor: Color(0xFFFFD166),
    ),
    ArenaHotspotSpec(
      id: 'O8',
      label: 'Engrenagens (Topo)',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.8951, 0.3056, 0.0573, 0.1217),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'o8_brass_gears',
      propAssetPath: 'assets/images/arena_props/observatory/o8.png',
      durationMs: 580,
      cooldownMs: 450,
      sfxHint: 'Clique de relojoaria',
      primaryColor: Color(0xFFE8B963),
      secondaryColor: Color(0xFFFFF0A8),
    ),
    ArenaHotspotSpec(
      id: 'O9',
      label: 'Moedas (Canto Esq.)',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.0484, 0.6005, 0.0580, 0.0979),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'gold_coin_spin',
      propAssetPath: 'assets/images/arena_props/observatory/o9.png',
      durationMs: 620,
      cooldownMs: 500,
      sfxHint: 'Tilintar de moeda ouro',
      primaryColor: Color(0xFFFFD75E),
      secondaryColor: Color(0xFFFFF6C7),
    ),
    ArenaHotspotSpec(
      id: 'O10',
      label: 'Lanterna de Carvalho',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.0647, 0.6680, 0.1243, 0.2196),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/observatory/o10.png',
      activeAssetPath: 'assets/images/arena_props/observatory/o10_glow.png',
      durationMs: 840,
      cooldownMs: 650,
      sfxHint: 'Sopro quente de chama',
      primaryColor: Color(0xFFFF9F43),
      secondaryColor: Color(0xFFFFE599),
    ),
    ArenaHotspotSpec(
      id: 'O11',
      label: 'Cristais Arcanos',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.1778, 0.7950, 0.0685, 0.1124),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o11.png',
      durationMs: 720,
      cooldownMs: 500,
      sfxHint: 'Acorde cristalino curto',
      primaryColor: Color(0xFF33E8B2),
      secondaryColor: Color(0xFFC084FC),
    ),
    ArenaHotspotSpec(
      id: 'O12',
      label: 'Elixir Cósmico',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.3333, 0.7844, 0.0759, 0.1481),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/observatory/o12.png',
      activeAssetPath: 'assets/images/arena_props/observatory/o12_glow.png',
      durationMs: 760,
      cooldownMs: 600,
      sfxHint: 'Borbulhar alquímico',
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFFD8B4FE),
    ),
    ArenaHotspotSpec(
      id: 'O13',
      label: 'Sininho de Latão',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.4234, 0.8188, 0.0699, 0.1098),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o13.png',
      durationMs: 650,
      cooldownMs: 550,
      sfxHint: 'Ding metálico nítido',
      primaryColor: Color(0xFFFFE082),
      secondaryColor: Color(0xFFFFF8DC),
    ),
    ArenaHotspotSpec(
      id: 'O14',
      label: 'Carta Lacrada (Rubi)',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.5238, 0.7698, 0.1421, 0.2024),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o14.png',
      durationMs: 740,
      cooldownMs: 650,
      sfxHint: 'Pulso de selo mágico',
      primaryColor: Color(0xFFFF4D6D),
      secondaryColor: Color(0xFFFFD86B),
    ),
    ArenaHotspotSpec(
      id: 'O15',
      label: 'Estrelas de Latão',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.6763, 0.8360, 0.0573, 0.0754),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/observatory/o15.png',
      durationMs: 540,
      cooldownMs: 450,
      sfxHint: 'Plim estelar suave',
      primaryColor: Color(0xFFFFE680),
      secondaryColor: Color(0xFF7DD3FC),
    ),
    ArenaHotspotSpec(
      id: 'O16',
      label: 'Bússola de Bolso',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.7537, 0.7024, 0.0885, 0.2143),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'o16_compass_needle',
      propAssetPath: 'assets/images/arena_props/observatory/o16.png',
      durationMs: 980,
      cooldownMs: 850,
      sfxHint: 'Tique-taque de bússola',
      primaryColor: Color(0xFFFF5C77),
      secondaryColor: Color(0xFFFFD873),
    ),
    ArenaHotspotSpec(
      id: 'O17',
      label: 'Vela + Engrenagens Dir.',
      theme: ArenaTheme.observatory,
      normalizedRect: Rect.fromLTWH(0.8341, 0.6019, 0.1176, 0.2646),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/observatory/o17.png',
      activeAssetPath: 'assets/images/arena_props/observatory/o17_flared.png',
      secondaryAssetPath:
          'assets/images/arena_props/observatory/o17_extinguished.png',
      durationMs: 700,
      cooldownMs: 500,
      sfxHint: 'Sopro / Fósforo aceso',
      primaryColor: Color(0xFFFFAD42),
      secondaryColor: Color(0xFFB8C4D4),
    ),
  ];

  /// Catálogo imutável dos 18 objetos da Arena Rankeada (Pergaminho Limpo),
  /// com coordenadas normalizadas pixel-exatas no espaço nativo `1344×756`.
  static const List<ArenaHotspotSpec> parchmentHotspots = [
    ArenaHotspotSpec(
      id: 'P1',
      label: 'Baú Real de Nogueira',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.0484, 0.0675, 0.1280, 0.2381),
      tier: ArenaVfxTier.miniSpritesheet,
      assetKey: 'p1_chest_sheet_3f',
      propAssetPath: 'assets/images/arena_props/parchment/p1.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p1_open.png',
      durationMs: 880,
      cooldownMs: 900,
      sfxHint: 'Tampa madeira + ouro',
      primaryColor: Color(0xFFFFD257),
      secondaryColor: Color(0xFFFF4D6D),
    ),
    ArenaHotspotSpec(
      id: 'P2',
      label: 'Samambaias (Canto Esq.)',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.0387, 0.2526, 0.0714, 0.1746),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p2.png',
      durationMs: 760,
      cooldownMs: 550,
      sfxHint: 'Folhas roçando',
      primaryColor: Color(0xFF34D399),
      secondaryColor: Color(0xFFA7F3D0),
    ),
    ArenaHotspotSpec(
      id: 'P3',
      label: 'Moedas do Baú',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.1592, 0.2037, 0.0528, 0.0860),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'gold_coin_spin',
      propAssetPath: 'assets/images/arena_props/parchment/p3.png',
      durationMs: 600,
      cooldownMs: 500,
      sfxHint: 'Tilintar de moedas',
      primaryColor: Color(0xFFFFD75E),
      secondaryColor: Color(0xFFFFF6C7),
    ),
    ArenaHotspotSpec(
      id: 'P4',
      label: 'Pergaminho Lacrado',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.2143, 0.0503, 0.1414, 0.1680),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p4.png',
      durationMs: 680,
      cooldownMs: 600,
      sfxHint: 'Pergaminho estalando',
      primaryColor: Color(0xFFFFB74D),
      secondaryColor: Color(0xFFE84364),
    ),
    ArenaHotspotSpec(
      id: 'P5',
      label: 'Diário de Couro',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.5618, 0.0304, 0.1161, 0.1971),
      tier: ArenaVfxTier.miniSpritesheet,
      assetKey: 'p5_journal_sheet_2f',
      propAssetPath: 'assets/images/arena_props/parchment/p5.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p5_open.png',
      durationMs: 740,
      cooldownMs: 750,
      sfxHint: 'Folhear páginas rápido',
      primaryColor: Color(0xFFFFDF91),
      secondaryColor: Color(0xFFFFF3D1),
    ),
    ArenaHotspotSpec(
      id: 'P6',
      label: 'Pena de Campo',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.6518, 0.0661, 0.1004, 0.1720),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'quill_feather_overlay',
      propAssetPath: 'assets/images/arena_props/parchment/p6.png',
      durationMs: 680,
      cooldownMs: 600,
      sfxHint: 'Risco leve de pena',
      primaryColor: Color(0xFFD4A056),
      secondaryColor: Color(0xFFFFEAB6),
    ),
    ArenaHotspotSpec(
      id: 'P7',
      label: 'Florzinhas Vermelhas',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.7522, 0.0820, 0.0759, 0.1045),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p7.png',
      durationMs: 820,
      cooldownMs: 550,
      sfxHint: 'Brisa macia',
      primaryColor: Color(0xFFFF5A79),
      secondaryColor: Color(0xFFFFB3C1),
    ),
    ArenaHotspotSpec(
      id: 'P8',
      label: 'Pedra Rúnica: Mágico',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8199, 0.1362, 0.0543, 0.0979),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/parchment/p8.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p8_lit.png',
      durationMs: 760,
      cooldownMs: 450,
      sfxHint: 'Nota arcana Dó',
      fixedPitch: true,
      primaryColor: Color(0xFF38E8FF),
      secondaryColor: Color(0xFFBAF4FF),
    ),
    ArenaHotspotSpec(
      id: 'P9',
      label: 'Pedra Rúnica: Tempo',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8698, 0.1058, 0.0580, 0.1217),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/parchment/p9.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p9_lit.png',
      durationMs: 780,
      cooldownMs: 450,
      sfxHint: 'Nota arcana Mi',
      fixedPitch: true,
      primaryColor: Color(0xFFFFD55A),
      secondaryColor: Color(0xFFFFF3B0),
    ),
    ArenaHotspotSpec(
      id: 'P10',
      label: 'Pedra Rúnica: Vento',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8400, 0.2183, 0.0543, 0.0833),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/parchment/p10.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p10_lit.png',
      durationMs: 780,
      cooldownMs: 450,
      sfxHint: 'Nota arcana Sol',
      fixedPitch: true,
      primaryColor: Color(0xFF5EEAD4),
      secondaryColor: Color(0xFFE6FFFA),
    ),
    ArenaHotspotSpec(
      id: 'P11',
      label: 'Trevos & Bolota',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8839, 0.2315, 0.0677, 0.1587),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p11.png',
      durationMs: 620,
      cooldownMs: 500,
      sfxHint: 'Toc de madeira seca',
      primaryColor: Color(0xFF4ADE80),
      secondaryColor: Color(0xFFD9A05B),
    ),
    ArenaHotspotSpec(
      id: 'P12',
      label: 'Fogueira / Braseiro',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.0543, 0.6839, 0.1213, 0.2156),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/parchment/p12.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p12_flared.png',
      durationMs: 950,
      cooldownMs: 700,
      sfxHint: 'Crepitar de fogueira',
      primaryColor: Color(0xFFFF7A2F),
      secondaryColor: Color(0xFFFFDC66),
    ),
    ArenaHotspotSpec(
      id: 'P13',
      label: 'Poção Verde-Sálvia',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.1644, 0.7738, 0.0610, 0.1481),
      tier: ArenaVfxTier.miniSpritesheet,
      propAssetPath: 'assets/images/arena_props/parchment/p13.png',
      activeAssetPath: 'assets/images/arena_props/parchment/p13_glow.png',
      durationMs: 740,
      cooldownMs: 600,
      sfxHint: 'Borbulhar herbal',
      primaryColor: Color(0xFF4EE0A3),
      secondaryColor: Color(0xFFB8FFE0),
    ),
    ArenaHotspotSpec(
      id: 'P14',
      label: 'Ampulheta de Madeira',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.2292, 0.7857, 0.0885, 0.1601),
      tier: ArenaVfxTier.spriteOverlay,
      assetKey: 'hourglass_wood_overlay',
      propAssetPath: 'assets/images/arena_props/parchment/p14.png',
      durationMs: 900,
      cooldownMs: 900,
      sfxHint: 'Areia fina caindo',
      primaryColor: Color(0xFFE9B95B),
      secondaryColor: Color(0xFFFFEEB8),
    ),
    ArenaHotspotSpec(
      id: 'P15',
      label: 'Folhas Secas & Moedas',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.3051, 0.8307, 0.1257, 0.1151),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p15.png',
      durationMs: 680,
      cooldownMs: 550,
      sfxHint: 'Folha seca + tin ouro',
      primaryColor: Color(0xFFD9863D),
      secondaryColor: Color(0xFFFFD866),
    ),
    ArenaHotspotSpec(
      id: 'P16',
      label: 'Hera Rasteira',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.7128, 0.8254, 0.1510, 0.1151),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p16.png',
      durationMs: 1100,
      cooldownMs: 850,
      sfxHint: 'Folhas + sino sutil',
      primaryColor: Color(0xFFFFE57F),
      secondaryColor: Color(0xFF4ADE80),
    ),
    ArenaHotspotSpec(
      id: 'P17',
      label: 'Carimbo de Cera Real',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8348, 0.7116, 0.0670, 0.1389),
      tier: ArenaVfxTier.miniSpritesheet,
      assetKey: 'p17_wax_stamp_mark',
      propAssetPath: 'assets/images/arena_props/parchment/p17.png',
      secondaryAssetPath:
          'assets/images/arena_props/parchment/p17_stamp_mark.png',
      durationMs: 820,
      cooldownMs: 800,
      sfxHint: 'Batida seca de carimbo',
      primaryColor: Color(0xFFE11D48),
      secondaryColor: Color(0xFFFFD86B),
    ),
    ArenaHotspotSpec(
      id: 'P18',
      label: 'Trio de Cogumelos',
      theme: ArenaTheme.parchment,
      normalizedRect: Rect.fromLTWH(0.8757, 0.7659, 0.0781, 0.1481),
      tier: ArenaVfxTier.spriteOverlay,
      propAssetPath: 'assets/images/arena_props/parchment/p18.png',
      durationMs: 720,
      cooldownMs: 600,
      sfxHint: 'Boing orgânico suave',
      primaryColor: Color(0xFFFFDF73),
      secondaryColor: Color(0xFFFDE68A),
    ),
  ];

  @override
  final ArenaTheme theme;

  final Size _sourceImageSize;
  final int Function() _clock;
  final void Function(ArenaVfxTriggerEvent event)? onSfxCue;

  late final List<ArenaHotspotSpec> _hotspots;
  late final Map<String, ArenaHotspotSpec> _hotspotsById;

  final Map<String, int> _lastTriggeredAtMs = <String, int>{};
  final Map<String, int> _comboTimestampsMs = <String, int>{};

  CandleState _candleState = CandleState.lit;
  ArenaVfxTriggerEvent? _lastEvent;
  int _triggerSequence = 0;
  int _secretComboCount = 0;
  ArenaSecretComboKind? _lastSecretCombo;
  int? _lastSecretComboAtMs;
  bool _isDisposed = false;

  ArenaInteractionService({
    required this.theme,
    this._sourceImageSize = defaultArenaImageSize,
    int Function()? clock,
    this.onSfxCue,
  }) : _clock = clock ?? _defaultClock {
    _hotspots = List<ArenaHotspotSpec>.unmodifiable(
      theme == ArenaTheme.observatory ? observatoryHotspots : parchmentHotspots,
    );
    _hotspotsById = {
      for (final spec in _hotspots) spec.id: spec,
    };
  }

  static int _defaultClock() => DateTime.now().millisecondsSinceEpoch;

  @override
  List<ArenaHotspotSpec> get hotspots => _hotspots;

  @override
  CandleState get candleState => _candleState;

  @override
  ArenaVfxTriggerEvent? get lastEvent => _lastEvent;

  @override
  int get triggerSequence => _triggerSequence;

  @override
  int get secretComboCount => _secretComboCount;

  @override
  ArenaSecretComboKind? get lastSecretCombo => _lastSecretCombo;

  @override
  Rect mapNormalizedRectToViewport(
    Rect normalizedRect, {
    required Size viewportSize,
    required bool isPortrait,
  }) {
    if (viewportSize.isEmpty ||
        _sourceImageSize.isEmpty ||
        !viewportSize.isFinite) {
      return Rect.zero;
    }

    // Em Portrait a imagem sofre rotação `-90°` anti-horária: `(nx, ny) -> (ny, 1 - nx)`.
    final effectiveSourceW =
        isPortrait ? _sourceImageSize.height : _sourceImageSize.width;
    final effectiveSourceH =
        isPortrait ? _sourceImageSize.width : _sourceImageSize.height;

    final scale = math.max(
      viewportSize.width / effectiveSourceW,
      viewportSize.height / effectiveSourceH,
    );
    final fittedW = effectiveSourceW * scale;
    final fittedH = effectiveSourceH * scale;
    final offsetX = (viewportSize.width - fittedW) * 0.5;
    final offsetY = (viewportSize.height - fittedH) * 0.5;

    final mappedNorm = isPortrait
        ? Rect.fromLTWH(
            normalizedRect.top,
            1.0 - normalizedRect.right,
            normalizedRect.height,
            normalizedRect.width,
          )
        : normalizedRect;

    return Rect.fromLTWH(
      offsetX + mappedNorm.left * fittedW,
      offsetY + mappedNorm.top * fittedH,
      mappedNorm.width * fittedW,
      mappedNorm.height * fittedH,
    );
  }

  @override
  ArenaHotspotSpec? hitTestViewport(
    Offset localPosition, {
    required Size viewportSize,
    required bool isPortrait,
    Rect? excludedTopBand,
    Rect? excludedBottomBand,
  }) {
    if (viewportSize.isEmpty || !viewportSize.isFinite) {
      return null;
    }

    final viewportRect = Offset.zero & viewportSize;
    if (!viewportRect.contains(localPosition)) {
      return null;
    }
    if (excludedTopBand != null && excludedTopBand.contains(localPosition)) {
      return null;
    }
    if (excludedBottomBand != null &&
        excludedBottomBand.contains(localPosition)) {
      return null;
    }

    ArenaHotspotSpec? bestMatch;
    double bestDistanceSquared = double.infinity;

    for (final spec in _hotspots) {
      final rect = mapNormalizedRectToViewport(
        spec.normalizedRect,
        viewportSize: viewportSize,
        isPortrait: isPortrait,
      );
      final center = rect.center;

      // Ignora hotspots cujo centro caia fora do viewport visível ou sob faixas das mãos.
      if (!viewportRect.contains(center)) continue;
      if (excludedTopBand != null && excludedTopBand.contains(center)) continue;
      if (excludedBottomBand != null && excludedBottomBand.contains(center)) {
        continue;
      }

      if (!rect.contains(localPosition)) continue;

      final dx = localPosition.dx - center.dx;
      final dy = localPosition.dy - center.dy;
      final distanceSquared = dx * dx + dy * dy;
      if (distanceSquared < bestDistanceSquared) {
        bestDistanceSquared = distanceSquared;
        bestMatch = spec;
      }
    }

    return bestMatch;
  }

  @override
  ArenaVfxTriggerEvent? triggerHotspot(
    String hotspotId, {
    int? nowMs,
  }) {
    if (_isDisposed) return null;
    final spec = _hotspotsById[hotspotId];
    if (spec == null) return null;

    final now = nowMs ?? _clock();
    final lastTrigger = _lastTriggeredAtMs[hotspotId];
    if (lastTrigger != null && (now - lastTrigger) < spec.cooldownMs) {
      return null;
    }

    _lastTriggeredAtMs[hotspotId] = now;

    CandleState? candleAfter;
    if (spec.id == 'O17') {
      _candleState = _candleState.next;
      candleAfter = _candleState;
    }

    final secretCombo = _evaluateSecretCombo(spec.id, now);

    final event = ArenaVfxTriggerEvent(
      hotspot: spec,
      triggeredAtMs: now,
      candleStateAfter: candleAfter,
      secretCombo: secretCombo,
    );

    _lastEvent = event;
    _triggerSequence++;

    onSfxCue?.call(event);
    notifyListeners();
    return event;
  }

  ArenaSecretComboKind? _evaluateSecretCombo(String hotspotId, int nowMs) {
    final bool isCosmic =
        theme == ArenaTheme.observatory && _cosmicComboIds.contains(hotspotId);
    final bool isRunic =
        theme == ArenaTheme.parchment && _runicComboIds.contains(hotspotId);
    if (!isCosmic && !isRunic) {
      return null;
    }

    _comboTimestampsMs[hotspotId] = nowMs;

    final requiredIds = isCosmic ? _cosmicComboIds : _runicComboIds;
    final windowMs = isCosmic ? cosmicComboWindowMs : runicComboWindowMs;
    final comboKind = isCosmic
        ? ArenaSecretComboKind.cosmicAlignment
        : ArenaSecretComboKind.runicTriad;

    if (_lastSecretComboAtMs != null &&
        (nowMs - _lastSecretComboAtMs!) < secretComboCooldownMs) {
      return null;
    }

    int? oldestTimestamp;
    for (final id in requiredIds) {
      final ts = _comboTimestampsMs[id];
      if (ts == null) return null;
      if (oldestTimestamp == null || ts < oldestTimestamp) {
        oldestTimestamp = ts;
      }
    }

    if (oldestTimestamp == null || (nowMs - oldestTimestamp) > windowMs) {
      return null;
    }

    _secretComboCount++;
    _lastSecretCombo = comboKind;
    _lastSecretComboAtMs = nowMs;
    _comboTimestampsMs.clear();
    return comboKind;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
