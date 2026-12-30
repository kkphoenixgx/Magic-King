import 'dart:ui';

/// Formatos canônicos de partida do Magic King.
///
/// Define a capacidade do deck, a vida inicial do jogador, a tag de CTA
/// e a cor de destaque usadas na Home, Deck Composer e Sala Pré-Partida.
enum MatchFormat {
  bullet(
    label: 'Bullet',
    cardCount: 12,
    playerHp: 20,
    ctaTag: 'BULLET',
    accentColor: Color(0xFF33E8B2),
  ),
  rapid(
    label: 'Rapid',
    cardCount: 20,
    playerHp: 30,
    ctaTag: 'RAPID',
    accentColor: Color(0xFF54C2FF),
  ),
  normal(
    label: 'Normal',
    cardCount: 25,
    playerHp: 40,
    ctaTag: 'NORMAL',
    accentColor: Color(0xFFDF9EFF),
  ),
  custom(
    label: 'Custom',
    cardCount: 40,
    playerHp: 40,
    ctaTag: 'CUSTOM',
    accentColor: Color(0xFFFFD875),
  );

  final String label;
  final int cardCount;
  final int playerHp;
  final String ctaTag;
  final Color accentColor;

  const MatchFormat({
    required this.label,
    required this.cardCount,
    required this.playerHp,
    required this.ctaTag,
    required this.accentColor,
  });

  /// Rótulo compacto de capacidade do deck (ex.: `12c`, `20c`, `25c`, `40c`).
  String get shortCapacityLabel => '${cardCount}c';

  /// Resumo combinado de capacidade e vida inicial (ex.: `12c · 20HP`).
  String get specLabel => '${cardCount}c · ${playerHp}HP';

  /// Formatos padrão selecionáveis nas filas competitivas/clássicas.
  static List<MatchFormat> get standardFormats => const [
        bullet,
        rapid,
        normal,
      ];
}
