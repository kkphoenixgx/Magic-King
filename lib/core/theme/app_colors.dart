import 'package:flutter/material.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_tokens.dart';

/// Paleta semântica, gradientes e temas por modo do Magic King (Starry Bubble Glass).
///
/// As cores base vêm de [AppTokenColors] (gerado por `scripts/sync_tokens.py`).
abstract final class AppColors {
  // Base & Superfícies translúcidas
  static const Color bgStarryBase = AppTokenColors.bgStarryBase;
  static const Color surfaceGlassDark = AppTokenColors.surfaceGlassDark;
  static const Color surfaceGlassPanel = AppTokenColors.surfaceGlassPanel;
  static const Color surfaceCardDark = AppTokenColors.surfaceCardDark;

  // Bordas finas luminosas (estilo Bubblebutton)
  static const Color borderGlassWhite = AppTokenColors.borderGlassWhite;
  static const Color borderSubtle = AppTokenColors.borderSubtle;

  // CTA Principal (Bubble Magenta original)
  static const Color bubbleMagenta = AppTokenColors.bubbleMagenta;
  static const Color bubbleMagentaHover = AppTokenColors.bubbleMagentaHover;
  static const Color bubbleMagentaGlow = AppTokenColors.bubbleMagentaGlow;

  // Textos
  static const Color textPrimary = AppTokenColors.textPrimary;
  static const Color textSecondary = AppTokenColors.textSecondary;
  static const Color textMuted = AppTokenColors.textMuted;

  // Gradiente padrão do CTA principal (Bubblebutton)
  static const LinearGradient bubblePrimaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppTokenColors.bubbleMagentaHover,
      AppTokenColors.bubbleMagenta,
    ],
  );

  // Gradiente padrão de barras de progresso (XP / LP)
  static const LinearGradient progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppTokenColors.modeClassicWaveLight,
      AppTokenColors.modeStoryWaveLight,
    ],
  );
}

/// Conjunto visual dinâmico por modo de jogo (Gema + Glassmorphism + Wave + Céu).
class AppModeStyle {
  final Color accent;
  final Color iconAccent;
  final Color glassBorder;
  final Color glassGlow;
  final LinearGradient glassFill;
  final LinearGradient waveFill;
  final Color waveBorder;
  final LinearGradient backWaveFill;
  final Color backWaveBorder;
  final Color brushStrokeColor;
  final Color ribbonFill;
  final Color ribbonBorder;
  final Color swirlInner;
  final Color swirlMid;
  final Color ringBorder;
  final String gemAsset;
  final String heroArtAsset;

  const AppModeStyle({
    required this.accent,
    required this.iconAccent,
    required this.glassBorder,
    required this.glassGlow,
    required this.glassFill,
    required this.waveFill,
    required this.waveBorder,
    required this.backWaveFill,
    required this.backWaveBorder,
    required this.brushStrokeColor,
    required this.ribbonFill,
    required this.ribbonBorder,
    required this.swirlInner,
    required this.swirlMid,
    required this.ringBorder,
    required this.gemAsset,
    required this.heroArtAsset,
  });

  /// Classic -> Gema Verde + Wave Esmeralda
  static const AppModeStyle classic = AppModeStyle(
    accent: AppTokenColors.modeClassicGreen,
    iconAccent: Color(0xFF33E8B2),
    glassBorder: Color(0xCC4DFFBE),
    glassGlow: Color(0x4424E5B2),
    glassFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x5214B88A), Color(0x380A5C48)],
    ),
    waveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.42, 0.82, 1.0],
      colors: [
        AppTokenColors.modeClassicWaveLight,
        Color(0xFF15A87D),
        AppTokenColors.modeClassicWaveDeep,
        Color(0xFF092933),
      ],
    ),
    waveBorder: AppTokenColors.modeClassicWaveBorder,
    backWaveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xE6146E5A), Color(0xF20D2938)],
    ),
    backWaveBorder: Color(0x994DFFBE),
    brushStrokeColor: Color(0xCCB8FFE8),
    ribbonFill: Color(0x3833E8B2),
    ribbonBorder: Color(0xD933E8B2),
    swirlInner: Color(0x4D33E8B2),
    swirlMid: Color(0x2214B88A),
    ringBorder: Color(0x884DFF9A),
    gemAsset: 'assets/images/green_defence_gem.png',
    heroArtAsset: 'assets/images/GameTypeArtClassic.png',
  );

  /// Story -> Gema Azul + Wave Safira
  static const AppModeStyle story = AppModeStyle(
    accent: AppTokenColors.modeStoryBlue,
    iconAccent: Color(0xFF54C2FF),
    glassBorder: Color(0xCC7DD4FF),
    glassGlow: Color(0x442994F2),
    glassFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x522994F2), Color(0x3812448C)],
    ),
    waveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.44, 0.82, 1.0],
      colors: [
        AppTokenColors.modeStoryWaveLight,
        Color(0xFF1D78D8),
        AppTokenColors.modeStoryWaveDeep,
        Color(0xF20A1C3D),
      ],
    ),
    waveBorder: AppTokenColors.modeStoryWaveBorder,
    backWaveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xE61D4E9C), Color(0xF20D1E45)],
    ),
    backWaveBorder: Color(0x996BD0FF),
    brushStrokeColor: Color(0xCCC7EEFF),
    ribbonFill: Color(0x3854C2FF),
    ribbonBorder: Color(0xD954C2FF),
    swirlInner: Color(0x4D47B8FF),
    swirlMid: Color(0x222994F2),
    ringBorder: Color(0x9954C2FF),
    gemAsset: 'assets/images/blue_magic_gem.png',
    heroArtAsset: 'assets/images/GameTypeArtStorymode.png',
  );

  /// Rank -> Gema Vermelha + Wave Rubi
  static const AppModeStyle ranked = AppModeStyle(
    accent: AppTokenColors.modeRankRed,
    iconAccent: Color(0xFFFF6B81),
    glassBorder: Color(0xCCFF8599),
    glassGlow: Color(0x44E84364),
    glassFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x52D93B58), Color(0x386E152B)],
    ),
    waveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.44, 0.82, 1.0],
      colors: [
        AppTokenColors.modeRankWaveLight,
        Color(0xFFD13456),
        AppTokenColors.modeRankWaveDeep,
        Color(0xF2360B1B),
      ],
    ),
    waveBorder: AppTokenColors.modeRankWaveBorder,
    backWaveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xE68C2346), Color(0xF2300E24)],
    ),
    backWaveBorder: Color(0x99FF8596),
    brushStrokeColor: Color(0xCCFFD1D9),
    ribbonFill: Color(0x38FF6B81),
    ribbonBorder: Color(0xD9FF6B81),
    swirlInner: Color(0x4DFF6B81),
    swirlMid: Color(0x22D93B58),
    ringBorder: Color(0x99FF788B),
    gemAsset: 'assets/images/red_atack_gem.png',
    heroArtAsset: 'assets/images/GameTypeArtRanked.png',
  );

  /// Custom -> Estrela Roxa + Wave Ametista
  static const AppModeStyle custom = AppModeStyle(
    accent: Color(0xFFB84DFF),
    iconAccent: Color(0xFFD48CFF),
    glassBorder: Color(0xCCDF9EFF),
    glassGlow: Color(0x44B84DFF),
    glassFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x52B84DFF), Color(0x386E1EA8)],
    ),
    waveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.44, 0.82, 1.0],
      colors: [
        Color(0xFFB35CFF),
        Color(0xFF7B2CBF),
        Color(0xFF49167A),
        Color(0xF2200A3B),
      ],
    ),
    waveBorder: Color(0xFFDF9EFF),
    backWaveFill: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xE65C238F), Color(0xF2210E3B)],
    ),
    backWaveBorder: Color(0x99C980FF),
    brushStrokeColor: Color(0xCCEED1FF),
    ribbonFill: Color(0x38B84DFF),
    ribbonBorder: Color(0xCCDF9EFF),
    swirlInner: Color(0x4DB84DFF),
    swirlMid: Color(0x228F0365),
    ringBorder: Color(0x99DF9EFF),
    gemAsset: 'assets/images/star_icon.png',
    heroArtAsset: 'assets/images/GameTypeArtCustom.png',
  );

  static AppModeStyle forMode(GameMode mode) {
    return switch (mode) {
      GameMode.classic => classic,
      GameMode.story => story,
      GameMode.ranked => ranked,
      GameMode.custom => custom,
    };
  }

  /// Interpola suavemente todos os tokens visuais entre dois modos de jogo
  /// para transições fluidas de onda, aura e anéis orbitais.
  static AppModeStyle lerp(AppModeStyle a, AppModeStyle b, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return AppModeStyle(
      accent: Color.lerp(a.accent, b.accent, clamped) ?? b.accent,
      iconAccent: Color.lerp(a.iconAccent, b.iconAccent, clamped) ?? b.iconAccent,
      glassBorder:
          Color.lerp(a.glassBorder, b.glassBorder, clamped) ?? b.glassBorder,
      glassGlow: Color.lerp(a.glassGlow, b.glassGlow, clamped) ?? b.glassGlow,
      glassFill:
          LinearGradient.lerp(a.glassFill, b.glassFill, clamped) ?? b.glassFill,
      waveFill:
          LinearGradient.lerp(a.waveFill, b.waveFill, clamped) ?? b.waveFill,
      waveBorder: Color.lerp(a.waveBorder, b.waveBorder, clamped) ?? b.waveBorder,
      backWaveFill:
          LinearGradient.lerp(a.backWaveFill, b.backWaveFill, clamped) ??
              b.backWaveFill,
      backWaveBorder:
          Color.lerp(a.backWaveBorder, b.backWaveBorder, clamped) ??
              b.backWaveBorder,
      brushStrokeColor:
          Color.lerp(a.brushStrokeColor, b.brushStrokeColor, clamped) ??
              b.brushStrokeColor,
      ribbonFill: Color.lerp(a.ribbonFill, b.ribbonFill, clamped) ?? b.ribbonFill,
      ribbonBorder:
          Color.lerp(a.ribbonBorder, b.ribbonBorder, clamped) ?? b.ribbonBorder,
      swirlInner: Color.lerp(a.swirlInner, b.swirlInner, clamped) ?? b.swirlInner,
      swirlMid: Color.lerp(a.swirlMid, b.swirlMid, clamped) ?? b.swirlMid,
      ringBorder: Color.lerp(a.ringBorder, b.ringBorder, clamped) ?? b.ringBorder,
      gemAsset: clamped < 0.5 ? a.gemAsset : b.gemAsset,
      heroArtAsset: clamped < 0.5 ? a.heroArtAsset : b.heroArtAsset,
    );
  }
}
