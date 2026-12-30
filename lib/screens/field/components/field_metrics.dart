import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta oficial do Campo de Batalha do Magic King (superfícies sólidas,
/// semântica de jogadores, destaque dourado, ação DUB e faixa mágica D3).
abstract final class FieldColors {
  /// Contorno escuro espesso compartilhado por toda a HUD sólida (`2.0–2.4px`).
  static const Color inkOutline = Color(0xFF100C18);

  /// Preenchimento sólido da zona do Oponente (vinho-carmesim).
  static const Color opponentFill = Color(0xFF5B1434);

  /// Acento e borda de destaque do Oponente (rosa-carmesim).
  static const Color opponentAccent = Color(0xFFFF6B81);

  /// Preenchimento sólido da zona do Jogador (verde-jade).
  static const Color playerFill = Color(0xFF0B5A4C);

  /// Acento e borda de destaque do Jogador (jade-menta).
  static const Color playerAccent = Color(0xFF33E8B2);

  /// Superfície principal sólida de painéis e gavetas (roxo-noite).
  static const Color panelSurface = Color(0xFF221542);

  /// Superfície sólida profunda para cavidades e trilhas internas.
  static const Color panelSurfaceDeep = Color(0xFF191033);

  /// Superfície sólida elevada para cards secundários e estados ativos.
  static const Color panelSurfaceElevated = Color(0xFF2D1D55);

  /// Cor principal sólida do botão `DUB ALL` (magenta vibrante).
  static const Color dubMagenta = Color(0xFFC80E7E);

  /// Estado pressionado do botão `DUB ALL`.
  static const Color dubMagentaPressed = Color(0xFFE01B92);

  /// Estado desabilitado sólido do botão `DUB ALL` (sem opacidade/saveLayer).
  static const Color dubDisabledFill = Color(0xFF4C2B57);

  /// Texto do botão `DUB ALL` quando desabilitado.
  static const Color dubDisabledText = Color(0xFF9E8FB5);

  /// Destaque dourado para montinhos (`×N`), estrela MK e rótulo `CICLO`.
  static const Color goldHighlight = Color(0xFFFFE169);

  /// Acento violeta para cartas em fila/efeito (`1vB`).
  static const Color queueViolet = Color(0xFF9B72FF);

  /// Carmesim do botão `Reportar` no Chat do Duelo.
  static const Color reportCrimson = Color(0xFFA61C3C);

  /// Creme quente para títulos de overlays e gavetas.
  static const Color creamText = Color(0xFFFFF6E3);

  /// Lavanda suave para legendas e textos secundários.
  static const Color mutedLavender = Color(0xFFC6BCE3);

  /// Sombra de contato curta e suave dos painéis sólidos.
  static const Color contactShadow = Color(0x66090514);

  /// Azul mágico claro exclusivo da faixa central `D3`.
  static const Color magicLaneLight = Color(0xFF49B6FF);

  /// Azul mágico profundo exclusivo da faixa central `D3`.
  static const Color magicLaneDeep = Color(0xFF2A8CE6);

  /// Borda cristalina da faixa central `D3`.
  static const Color magicLaneBorder = Color(0xFF8CD9FF);

  /// Face superior marfim dos 5 dados de combate.
  static const Color dieIvory = Color(0xFFF6EFE2);

  /// Borda inferior (espessura 3D sutil) dos 5 dados de combate.
  static const Color dieBevel = Color(0xFFD8CCB8);

  /// Cor dos pontos (pips) e numerais dos 5 dados de combate.
  static const Color diePip = Color(0xFF140F1F);
}

/// Métricas responsivas dual-orientation (`915×412` em Landscape e `412×915`
/// em Portrait) derivadas diretamente das `BoxConstraints` do estágio da
/// `FieldScreen`, 100% independentes do singleton `ScreenUtil`.
class FieldMetrics extends InheritedWidget {
  static const Size landscapeDesignSize = Size(915, 412);
  static const Size portraitDesignSize = Size(412, 915);

  final Size viewportSize;
  final bool isPortrait;

  const FieldMetrics._({
    super.key,
    required this.viewportSize,
    required this.isPortrait,
    required super.child,
  });

  /// Cria um [FieldMetrics] a partir do tamanho real da viewport disponível.
  factory FieldMetrics({
    Key? key,
    required Size viewportSize,
    required Widget child,
  }) {
    return FieldMetrics._(
      key: key,
      viewportSize: viewportSize,
      isPortrait: viewportSize.height > viewportSize.width,
      child: child,
    );
  }

  /// Cria um [FieldMetrics] diretamente das [BoxConstraints] de um `LayoutBuilder`.
  factory FieldMetrics.fromConstraints({
    Key? key,
    required BoxConstraints constraints,
    required Widget child,
  }) {
    final Size resolvedSize =
        constraints.hasBoundedWidth && constraints.hasBoundedHeight
            ? constraints.biggest
            : landscapeDesignSize;
    return FieldMetrics(
      key: key,
      viewportSize: resolvedSize,
      child: child,
    );
  }

  /// Tamanho de referência do design conforme a orientação atual.
  Size get designSize => isPortrait ? portraitDesignSize : landscapeDesignSize;

  /// Fator de escala horizontal em relação ao [designSize].
  double get scaleW => viewportSize.width / designSize.width;

  /// Fator de escala vertical em relação ao [designSize].
  double get scaleH => viewportSize.height / designSize.height;

  /// Menor fator de escala entre largura e altura (preserva proporções 1:1).
  double get scaleMin => math.min(scaleW, scaleH);

  /// Escala uma medida horizontal proporcionalmente à largura da viewport.
  double w(double v) => v * scaleW;

  /// Escala uma medida vertical proporcionalmente à altura da viewport.
  double h(double v) => v * scaleH;

  /// Escala um raio, espessura ou dimensão quadrada pelo menor eixo.
  double r(double v) => v * scaleMin;

  /// Escala o tamanho tipográfico pelo menor eixo (sem depender de `ScreenUtil`).
  double sp(double v) => v * scaleMin;

  /// Retorna o [FieldMetrics] ancestral mais próximo, ou `null` se ausente.
  static FieldMetrics? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<FieldMetrics>();
  }

  /// Retorna o [FieldMetrics] ancestral obrigatório na sub-árvore do campo.
  static FieldMetrics of(BuildContext context) {
    final metrics = maybeOf(context);
    assert(
      metrics != null,
      'FieldMetrics.of(context) chamado sem um FieldMetrics ancestral na árvore.',
    );
    return metrics!;
  }

  @override
  bool updateShouldNotify(covariant FieldMetrics oldWidget) {
    return oldWidget.viewportSize != viewportSize;
  }
}

/// Sistema tipográfico exclusivo da `FieldScreen` escalado por [FieldMetrics.sp]
/// (nunca pelo `.sp` global do `ScreenUtil`).
abstract final class FieldTypography {
  static const String excalifontFamily = 'ExcalidrawFont';

  /// Títulos de overlays e gavetas (`Philosopher` Bold em creme `#FFF6E3`).
  static TextStyle title(
    FieldMetrics m, {
    required double size,
    Color color = FieldColors.creamText,
  }) {
    return GoogleFonts.philosopher(
      fontSize: m.sp(size),
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.1,
    );
  }

  /// Números de vida, `DUB ALL`, chat e micro-dicas (`ExcalidrawFont`).
  static TextStyle handwritten(
    FieldMetrics m, {
    required double size,
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return TextStyle(
      fontFamily: excalifontFamily,
      fontSize: m.sp(size),
      fontWeight: fontWeight,
      color: color,
      height: 1.05,
    );
  }

  /// Badges, status, contadores e rótulos de HUD (`Space Grotesk`).
  static TextStyle ui(
    FieldMetrics m, {
    required double size,
    Color color = Colors.white,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: m.sp(size),
      fontWeight: fontWeight,
      color: color,
      height: 1.1,
    );
  }
}
