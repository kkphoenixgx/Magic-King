import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/services/card_metadata_cache_service.dart';

/// Indica qual borda da carta fica colada à extremidade da tela (ex.: mão
/// recolhida em peek sangrando na borda superior ou inferior).
enum FieldCardEdgeFlush {
  /// Carta inteira solta com borda e cantos arredondados nos 4 lados.
  none,

  /// Topo colado na borda superior da tela (sem borda/raio superior).
  top,

  /// Base colada na borda inferior da tela (sem borda/raio inferior).
  bottom,
}

/// Renderiza uma carta real ou montinho físico (`stackCount > 1`) do campo de
/// batalha (`RF-UI-04` e `RF-UI-05`).
///
/// Regra inviolável: exibe exclusivamente a arte real do asset (frente ou verso)
/// sem fundo sintético nem texto cobrindo a superfície da carta. Adiciona apenas
/// contorno externo fino `#100C18`, moldura fina colorida por [highlight],
/// sombra de contato curta e, quando [stackCount] > 1, 1–2 bordas de cópias
/// empilhadas atrás com badge sólido amarelo `×N` no canto inferior direito.
class FieldCardTile extends StatelessWidget {
  final String assetPath;
  final double width;
  final double height;
  final FieldCardHighlight highlight;
  final int stackCount;
  final double topCropFraction;
  final FieldCardEdgeFlush edgeFlush;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const FieldCardTile({
    super.key,
    required this.assetPath,
    required this.width,
    required this.height,
    required this.highlight,
    this.stackCount = 1,
    this.topCropFraction = 1.0,
    this.edgeFlush = FieldCardEdgeFlush.none,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final safeWidth = math.max(1.0, width);
    final safeHeight = math.max(1.0, height);
    final clampedCrop = topCropFraction.clamp(0.15, 1.0);
    final visibleHeight = safeHeight * clampedCrop;

    final metrics = FieldMetrics.maybeOf(context);
    final scale = metrics?.scaleMin ?? 1.0;

    final outerStroke = (1.35 * scale).clamp(1.0, 2.0);
    final highlightColor = _highlightColorFor(highlight);
    final hasColoredFrame = highlightColor != null;
    final frameStroke = hasColoredFrame ? (1.75 * scale).clamp(1.2, 2.4) : 0.0;
    final cornerRadius = (safeWidth * 0.11).clamp(4.0, 9.0);
    final outerRadius = _radiusForFlush(cornerRadius, edgeFlush);

    final innerInset = outerStroke + frameStroke;
    final innerRadiusValue = math.max(1.5, cornerRadius - innerInset);
    final innerRadius = _radiusForFlush(innerRadiusValue, edgeFlush);
    final frameRadius = _radiusForFlush(
      math.max(1.5, cornerRadius - outerStroke),
      edgeFlush,
    );
    final innerWidth = math.max(1.0, safeWidth - (innerInset * 2));
    final verticalInset = edgeFlush == FieldCardEdgeFlush.none
        ? innerInset * 2
        : innerInset;
    final fullInnerHeight = math.max(1.0, safeHeight - verticalInset);

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = math.max(1, (innerWidth * dpr).round());
    final resolvedPath = assetPath.trim().isEmpty
        ? ICardMetadataCacheService.fallbackFrontAsset
        : assetPath;
    final fallbackPath = _resolveFallbackAsset(resolvedPath);

    final cardImage = _CardAssetArtwork(
      assetPath: resolvedPath,
      fallbackAssetPath: fallbackPath,
      width: innerWidth,
      height: fullInnerHeight,
      cacheWidth: cacheW,
    );

    final Widget clippedArt = clampedCrop < 0.999
        ? ClipRRect(
            borderRadius: innerRadius,
            child: OverflowBox(
              alignment: edgeFlush == FieldCardEdgeFlush.top
                  ? Alignment.bottomCenter
                  : Alignment.topCenter,
              minWidth: innerWidth,
              maxWidth: innerWidth,
              minHeight: fullInnerHeight,
              maxHeight: fullInnerHeight,
              child: cardImage,
            ),
          )
        : ClipRRect(
            borderRadius: innerRadius,
            child: cardImage,
          );

    final outerBorder = _borderForFlush(
      color: FieldColors.inkOutline,
      width: outerStroke,
      flush: edgeFlush,
    );
    final frameBorder = hasColoredFrame
        ? _borderForFlush(
            color: highlightColor,
            width: frameStroke,
            flush: edgeFlush,
          )
        : null;
    final framePadding = EdgeInsets.only(
      left: frameStroke,
      right: frameStroke,
      top: edgeFlush == FieldCardEdgeFlush.top ? 0.0 : frameStroke,
      bottom: edgeFlush == FieldCardEdgeFlush.bottom ? 0.0 : frameStroke,
    );

    final Widget frontCard = Container(
      width: safeWidth,
      height: visibleHeight,
      decoration: BoxDecoration(
        color: FieldColors.inkOutline,
        borderRadius: outerRadius,
        border: outerBorder,
        boxShadow: [
          BoxShadow(
            color: FieldColors.contactShadow,
            offset: Offset(
              0,
              edgeFlush == FieldCardEdgeFlush.bottom
                  ? -(2.0 * scale).clamp(1.0, 3.0)
                  : (2.2 * scale).clamp(1.2, 3.5),
            ),
            blurRadius: (4.5 * scale).clamp(2.5, 6.5),
          ),
        ],
      ),
      child: hasColoredFrame
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: frameRadius,
                border: frameBorder,
              ),
              child: Padding(
                padding: framePadding,
                child: clippedArt,
              ),
            )
          : clippedArt,
    );

    final extraStackLayers = stackCount >= 3
        ? 2
        : stackCount == 2
            ? 1
            : 0;
    final stackOffset = (2.5 * scale).clamp(1.8, 3.4);

    Widget content;
    if (extraStackLayers == 0) {
      content = frontCard;
    } else {
      content = SizedBox(
        width: safeWidth,
        height: visibleHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var layer = extraStackLayers; layer >= 1; layer--)
              Positioned(
                left: -layer * stackOffset,
                top: -layer * stackOffset,
                width: safeWidth,
                height: visibleHeight,
                child: IgnorePointer(
                  child: _CardStackBackingEdge(
                    borderRadius: outerRadius,
                    outerStroke: outerStroke,
                    frameColor: highlightColor ?? const Color(0xFF7D768F),
                    frameStroke:
                        hasColoredFrame ? frameStroke : (1.1 * scale).clamp(0.9, 1.5),
                  ),
                ),
              ),
            Positioned.fill(child: frontCard),
            Positioned(
              right: -(2.0 * scale).clamp(1.0, 3.0),
              bottom: -(2.0 * scale).clamp(1.0, 3.0),
              child: IgnorePointer(
                child: _StackCountBadge(
                  count: stackCount,
                  cardWidth: safeWidth,
                  scale: scale,
                  metrics: metrics,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (onTap == null && onLongPress == null) {
      return content;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: content,
      ),
    );
  }

  static BorderRadius _radiusForFlush(double radius, FieldCardEdgeFlush flush) {
    return switch (flush) {
      FieldCardEdgeFlush.none => BorderRadius.circular(radius),
      FieldCardEdgeFlush.top =>
        BorderRadius.vertical(bottom: Radius.circular(radius)),
      FieldCardEdgeFlush.bottom =>
        BorderRadius.vertical(top: Radius.circular(radius)),
    };
  }

  static Border _borderForFlush({
    required Color color,
    required double width,
    required FieldCardEdgeFlush flush,
  }) {
    final side = BorderSide(color: color, width: width);
    return Border(
      left: side,
      right: side,
      top: flush == FieldCardEdgeFlush.top ? BorderSide.none : side,
      bottom: flush == FieldCardEdgeFlush.bottom ? BorderSide.none : side,
    );
  }

  static Color? _highlightColorFor(FieldCardHighlight highlight) {
    return switch (highlight) {
      FieldCardHighlight.opponent => FieldColors.opponentAccent,
      FieldCardHighlight.player => FieldColors.playerAccent,
      FieldCardHighlight.effectQueue => FieldColors.queueViolet,
      FieldCardHighlight.selected => FieldColors.goldHighlight,
      FieldCardHighlight.none => null,
    };
  }

  static String _resolveFallbackAsset(String path) {
    final lower = path.toLowerCase();
    if (lower.contains('/fundo/') || lower.contains('_fundo')) {
      return ICardMetadataCacheService.fallbackBackAsset;
    }
    return ICardMetadataCacheService.fallbackFrontAsset;
  }
}

/// Carrega a imagem real do asset da carta com `cacheWidth` otimizado,
/// `FilterQuality.medium` e fallback seguro via `errorBuilder`.
class _CardAssetArtwork extends StatelessWidget {
  final String assetPath;
  final String fallbackAssetPath;
  final double width;
  final double height;
  final int cacheWidth;

  const _CardAssetArtwork({
    required this.assetPath,
    required this.fallbackAssetPath,
    required this.width,
    required this.height,
    required this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      cacheWidth: cacheWidth,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (context, _, _) {
        if (assetPath == fallbackAssetPath) {
          return const ColoredBox(color: FieldColors.panelSurfaceDeep);
        }
        return Image.asset(
          fallbackAssetPath,
          width: width,
          height: height,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          cacheWidth: cacheWidth,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: FieldColors.panelSurfaceDeep),
        );
      },
    );
  }
}

/// Borda traseira de cópia empilhada atrás da carta principal de um montinho
/// físico (`stackCount > 1`).
class _CardStackBackingEdge extends StatelessWidget {
  final BorderRadius borderRadius;
  final double outerStroke;
  final Color frameColor;
  final double frameStroke;

  const _CardStackBackingEdge({
    required this.borderRadius,
    required this.outerStroke,
    required this.frameColor,
    required this.frameStroke,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF5D5B69),
        borderRadius: borderRadius,
        border: Border.all(
          color: FieldColors.inkOutline,
          width: outerStroke,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(outerStroke),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: frameColor,
              width: frameStroke,
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge amarelo sólido `#FFE169` (`×N`) exibido no canto inferior direito de
/// montinhos físicos (`stackCount > 1`).
class _StackCountBadge extends StatelessWidget {
  final int count;
  final double cardWidth;
  final double scale;
  final FieldMetrics? metrics;

  const _StackCountBadge({
    required this.count,
    required this.cardWidth,
    required this.scale,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = (cardWidth * 0.25).clamp(7.5, 11.5);
    final padH = (cardWidth * 0.10).clamp(3.0, 5.5);
    final padV = (cardWidth * 0.045).clamp(1.2, 2.6);
    final borderStroke = (1.3 * scale).clamp(1.0, 1.8);
    final radius = (4.5 * scale).clamp(3.5, 6.0);

    final textStyle = metrics != null
        ? FieldTypography.ui(
            metrics!,
            size: fontSize / (metrics!.scaleMin == 0 ? 1.0 : metrics!.scaleMin),
            color: FieldColors.inkOutline,
            fontWeight: FontWeight.w700,
          )
        : GoogleFonts.spaceGrotesk(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: FieldColors.inkOutline,
            height: 1.0,
          );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: BoxDecoration(
        color: FieldColors.goldHighlight,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: FieldColors.inkOutline,
          width: borderStroke,
        ),
        boxShadow: [
          BoxShadow(
            color: FieldColors.contactShadow,
            offset: Offset(0, (1.5 * scale).clamp(1.0, 2.2)),
            blurRadius: (2.5 * scale).clamp(1.5, 4.0),
          ),
        ],
      ),
      child: Text(
        '×$count',
        style: textStyle.copyWith(
          height: 1.0,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
