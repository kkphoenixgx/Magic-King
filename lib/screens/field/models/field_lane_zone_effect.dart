import 'package:flutter/material.dart';

/// Efeito visual/elemental de zona aplicável a qualquer uma das 5 faixas
/// (`D1`–`D5`) do Campo de Batalha conforme o efeito de cartas em jogo.
///
/// Mantém o mesmo acabamento translúcido cristalino da faixa central `D3`
/// (sem rótulo de texto), variando paleta e detalhes internos sutis por tema:
/// - [magicBlue]: azul mágico padrão da faixa central `D3`;
/// - [shadow]: preto/obsidiana para efeitos de **Sombras**;
/// - [illuminated]: luz dourada-creme para efeitos de **Iluminado**;
/// - [wet]: azul aquático com ondulações/gotículas para **Molhado**;
/// - [burning]: vermelho/laranja flamejante com brasas para **Pegando Fogo**;
/// - [frozen]: ciano glacial para efeitos de **Congelado**;
/// - [nature]: esmeralda místico para efeitos de **Natureza / Esporos**.
enum FieldLaneZoneEffect {
  /// Sem zona elemental ativa (faixa limpa deixando a arena respirar).
  none,

  /// Zona mágica azul-celeste padrão da faixa central (`D3`).
  magicBlue,

  /// Zona preta/abissal para efeitos de sombras e escuridão.
  shadow,

  /// Zona luminosa dourada/branca para efeitos de luz e iluminação.
  illuminated,

  /// Zona azul aquática para efeitos de água / molhado.
  wet,

  /// Zona vermelha/alaranjada incandescente para efeitos de fogo / queimando.
  burning,

  /// Zona glacial cristalina para efeitos de gelo / congelamento.
  frozen,

  /// Zona verde-esmeralda mística para efeitos naturais / veneno / esporos.
  nature,
}

/// Paleta e estilo de partículas internas para cada [FieldLaneZoneEffect] ativo.
@immutable
class FieldLaneZonePalette {
  final Color gradientStart;
  final Color gradientMid;
  final Color gradientEnd;
  final double fillAlphaStart;
  final double fillAlphaMid;
  final double fillAlphaEnd;
  final Color borderColor;
  final double borderAlpha;
  final Color reflectionColor;
  final double reflectionAlpha;
  final Color waveColor;
  final double waveAlpha;
  final Color cornerColor;
  final double cornerAlpha;
  final Color particleColor;
  final Color secondaryParticleColor;

  const FieldLaneZonePalette({
    required this.gradientStart,
    required this.gradientMid,
    required this.gradientEnd,
    required this.fillAlphaStart,
    required this.fillAlphaMid,
    required this.fillAlphaEnd,
    required this.borderColor,
    required this.borderAlpha,
    required this.reflectionColor,
    required this.reflectionAlpha,
    required this.waveColor,
    required this.waveAlpha,
    required this.cornerColor,
    required this.cornerAlpha,
    required this.particleColor,
    required this.secondaryParticleColor,
  });

  /// Retorna a paleta visual oficial correspondente a [effect].
  static FieldLaneZonePalette forEffect(FieldLaneZoneEffect effect) {
    return switch (effect) {
      FieldLaneZoneEffect.none ||
      FieldLaneZoneEffect.magicBlue =>
        const FieldLaneZonePalette(
          gradientStart: Color(0xFF49B6FF),
          gradientMid: Color(0xFF2A8CE6),
          gradientEnd: Color(0xFF49B6FF),
          fillAlphaStart: 0.34,
          fillAlphaMid: 0.25,
          fillAlphaEnd: 0.30,
          borderColor: Color(0xFF8CD9FF),
          borderAlpha: 0.88,
          reflectionColor: Colors.white,
          reflectionAlpha: 0.085,
          waveColor: Color(0xFFBFE9FF),
          waveAlpha: 0.36,
          cornerColor: Color(0xFFDFF4FF),
          cornerAlpha: 0.72,
          particleColor: Colors.white,
          secondaryParticleColor: Color(0xFFBFE9FF),
        ),
      FieldLaneZoneEffect.shadow => const FieldLaneZonePalette(
          gradientStart: Color(0xFF0A0612),
          gradientMid: Color(0xFF170D29),
          gradientEnd: Color(0xFF07040D),
          fillAlphaStart: 0.72,
          fillAlphaMid: 0.62,
          fillAlphaEnd: 0.70,
          borderColor: Color(0xFF7B61B8),
          borderAlpha: 0.86,
          reflectionColor: Color(0xFF9E7EE6),
          reflectionAlpha: 0.07,
          waveColor: Color(0xFF8A6CD1),
          waveAlpha: 0.34,
          cornerColor: Color(0xFFC2AEF2),
          cornerAlpha: 0.68,
          particleColor: Color(0xFFD7C6FF),
          secondaryParticleColor: Color(0xFF5D3E9E),
        ),
      FieldLaneZoneEffect.illuminated => const FieldLaneZonePalette(
          gradientStart: Color(0xFFFFF8D6),
          gradientMid: Color(0xFFFFE169),
          gradientEnd: Color(0xFFFFF4BD),
          fillAlphaStart: 0.42,
          fillAlphaMid: 0.30,
          fillAlphaEnd: 0.38,
          borderColor: Color(0xFFFFFBE6),
          borderAlpha: 0.94,
          reflectionColor: Color(0xFFFFFFFF),
          reflectionAlpha: 0.16,
          waveColor: Color(0xFFFFF6C2),
          waveAlpha: 0.56,
          cornerColor: Color(0xFFFFFFFF),
          cornerAlpha: 0.86,
          particleColor: Color(0xFFFFFFFF),
          secondaryParticleColor: Color(0xFFFFE169),
        ),
      FieldLaneZoneEffect.wet => const FieldLaneZonePalette(
          gradientStart: Color(0xFF16A0FF),
          gradientMid: Color(0xFF095BC2),
          gradientEnd: Color(0xFF1EC4FF),
          fillAlphaStart: 0.38,
          fillAlphaMid: 0.30,
          fillAlphaEnd: 0.36,
          borderColor: Color(0xFF7BE8FF),
          borderAlpha: 0.90,
          reflectionColor: Color(0xFFD6F7FF),
          reflectionAlpha: 0.11,
          waveColor: Color(0xFF9BF0FF),
          waveAlpha: 0.48,
          cornerColor: Color(0xFFD6F7FF),
          cornerAlpha: 0.78,
          particleColor: Color(0xFFE0FAFF),
          secondaryParticleColor: Color(0xFF66D9FF),
        ),
      FieldLaneZoneEffect.burning => const FieldLaneZonePalette(
          gradientStart: Color(0xFFE8242C),
          gradientMid: Color(0xFFB51526),
          gradientEnd: Color(0xFFFF6A1A),
          fillAlphaStart: 0.42,
          fillAlphaMid: 0.34,
          fillAlphaEnd: 0.40,
          borderColor: Color(0xFFFF965E),
          borderAlpha: 0.92,
          reflectionColor: Color(0xFFFFC978),
          reflectionAlpha: 0.11,
          waveColor: Color(0xFFFFAE52),
          waveAlpha: 0.48,
          cornerColor: Color(0xFFFFD8A3),
          cornerAlpha: 0.80,
          particleColor: Color(0xFFFFE169),
          secondaryParticleColor: Color(0xFFFF6A1A),
        ),
      FieldLaneZoneEffect.frozen => const FieldLaneZonePalette(
          gradientStart: Color(0xFF8BE8FF),
          gradientMid: Color(0xFF4BB8E8),
          gradientEnd: Color(0xFFB8F5FF),
          fillAlphaStart: 0.38,
          fillAlphaMid: 0.28,
          fillAlphaEnd: 0.36,
          borderColor: Color(0xFFE2FAFF),
          borderAlpha: 0.92,
          reflectionColor: Colors.white,
          reflectionAlpha: 0.14,
          waveColor: Color(0xFFE0FAFF),
          waveAlpha: 0.45,
          cornerColor: Colors.white,
          cornerAlpha: 0.84,
          particleColor: Colors.white,
          secondaryParticleColor: Color(0xFF9CEEFF),
        ),
      FieldLaneZoneEffect.nature => const FieldLaneZonePalette(
          gradientStart: Color(0xFF1EC98B),
          gradientMid: Color(0xFF0E7A56),
          gradientEnd: Color(0xFF33E8B2),
          fillAlphaStart: 0.36,
          fillAlphaMid: 0.28,
          fillAlphaEnd: 0.34,
          borderColor: Color(0xFF8CFFD9),
          borderAlpha: 0.88,
          reflectionColor: Color(0xFFD6FFF0),
          reflectionAlpha: 0.09,
          waveColor: Color(0xFF9EFFDD),
          waveAlpha: 0.42,
          cornerColor: Color(0xFFD6FFF0),
          cornerAlpha: 0.76,
          particleColor: Color(0xFFE6FFF6),
          secondaryParticleColor: Color(0xFF66F5C4),
        ),
    };
  }
}
