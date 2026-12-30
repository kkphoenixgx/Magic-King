import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Dados imutáveis da carta inspecionada durante a batalha (toque/segurar).
class BattleCardPeekData {
  final String name;
  final String categoryBadge;
  final int manaCost;
  final String damageLabel;
  final String timeLabel;
  final String description;
  final List<String> elementNames;
  final List<String> elementAssetPaths;
  final String? specialBadge;
  final String artAssetPath;

  const BattleCardPeekData({
    required this.name,
    required this.categoryBadge,
    required this.manaCost,
    required this.damageLabel,
    required this.timeLabel,
    required this.description,
    required this.elementNames,
    required this.elementAssetPaths,
    this.specialBadge,
    this.artAssetPath = 'assets/images/welcome_card.png',
  });

  /// Carta canônica presente em `07 - Fluxo MLBB · 06`.
  static const BattleCardPeekData fenixSolarSample = BattleCardPeekData(
    name: 'Fênix Solar',
    categoryBadge: 'MONSTRO · OURO',
    manaCost: 3,
    damageLabel: '2d6',
    timeLabel: '2',
    description:
        'Ao entrar no Ciclo Temporal via DUB, causa +1d6 de dano em área (Fogo) e retorna com +1 de espera.',
    elementNames: ['Fogo', 'Luz', 'Vento'],
    elementAssetPaths: [
      ElementAssets.fogo,
      ElementAssets.luz,
      ElementAssets.vento,
    ],
    specialBadge: '1VB Ativo',
  );
}

/// Overlay de divulgação progressiva em batalha (`07 - Fluxo MLBB · 06`):
/// mostra atributos completos de uma carta ao tocar/segurar sem poluir o campo,
/// pronto para uso direto em `GameWidget.controlled(overlayBuilderMap: ...)`.
class BattleCardPeekOverlay extends StatelessWidget {
  final BattleCardPeekData card;
  final VoidCallback? onDismiss;

  const BattleCardPeekOverlay({
    super.key,
    required this.card,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final viewportSize = MediaQuery.sizeOf(context);
    final isPortrait = viewportSize.height > viewportSize.width;
    final portraitScale = isPortrait
        ? math
              .min(viewportSize.width / 412.0, viewportSize.height / 915.0)
              .clamp(0.75, 1.35)
        : 1.0;

    final Widget cardShell = isPortrait
        ? _PortraitPeekCard(
            card: card,
            viewportSize: viewportSize,
            scale: portraitScale,
          )
        : _LandscapePeekCard(
            card: card,
            viewportSize: viewportSize,
          );

    final content = cardShell
        .animate()
        .fadeIn(duration: 160.ms)
        .scale(
          begin: const Offset(0.93, 0.93),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );

    if (onDismiss == null) {
      return Center(child: content);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDismiss,
      child: ColoredBox(
        color: const Color(0x99090514),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                content,
                Positioned(
                  top: isPortrait ? -10 * portraitScale : -8.r,
                  right: isPortrait ? -10 * portraitScale : -8.w,
                  child: isPortrait
                      ? _PortraitCloseButton(
                          scale: portraitScale,
                          onTap: onDismiss!,
                        )
                      : StarryCloseButton(onTap: onDismiss!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Layout horizontal canônico em Landscape (preserva 100% do visual original).
class _LandscapePeekCard extends StatelessWidget {
  final BattleCardPeekData card;
  final Size viewportSize;

  const _LandscapePeekCard({
    required this.card,
    required this.viewportSize,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = math.min(460.w, math.max(240.0, viewportSize.width - 24));
    final maxHeight = math.min(
      252.r,
      math.max(180.0, viewportSize.height - 24),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xE81D123A), Color(0xF2110924)],
              ),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: const Color(0x887EFFD9),
                width: 1.3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 36,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Row(
              children: [
                //? Miniatura ampliada da carta + medalhões de elementos
                SizedBox(
                  width: 130.w,
                  height: 194.r,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 130.w,
                        height: 194.r,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9.r),
                          border: Border.all(
                            color: const Color(0xDDFFFFFF),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x55D48CFF),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7.5.r),
                          child: Image.asset(
                            card.artAssetPath,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 12.r,
                        child: ElementMedallionRow(
                          assetPaths: card.elementAssetPaths,
                          size: 21,
                          gap: 4,
                          showGlow: true,
                          glowColor: const Color(0x66FF8CA3),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 14.w),

                //? Atributos, descrição e elementos
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 7.w,
                                    vertical: 2.r,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x44D93B58),
                                    borderRadius: BorderRadius.circular(5.r),
                                    border: Border.all(
                                      color: const Color(0x88FF8CA3),
                                      width: AppStroke.hairline,
                                    ),
                                  ),
                                  child: Text(
                                    card.categoryBadge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBold(
                                      size: 9,
                                      color: const Color(0xFFFFD8E0),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Flexible(
                                flex: 0,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Segure p/ ver',
                                    maxLines: 1,
                                    style: AppTypography.bubbleButton(
                                      size: 11,
                                      color: const Color(0xFF7EFFD9),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.r),
                          Text(
                            card.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle(
                              size: 20,
                              color: const Color(0xFFFFF8F0),
                            ),
                          ),
                          SizedBox(height: 6.r),
                          Wrap(
                            spacing: 6.w,
                            runSpacing: 4.r,
                            children: [
                              _PeekStatPill(
                                text: 'Mana: ${card.manaCost}',
                                borderColor: const Color(0x6663CBFF),
                                textColor: const Color(0xFFB8E6FF),
                              ),
                              _PeekStatPill(
                                text: 'Dano: ${card.damageLabel}',
                                borderColor: const Color(0x66FF8CA3),
                                textColor: const Color(0xFFFFD0DC),
                              ),
                              _PeekStatPill(
                                text: 'Tempo: ${card.timeLabel}',
                                borderColor: const Color(0x667EFFD9),
                                textColor: const Color(0xFFB8FFE8),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.r),
                          Text(
                            card.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBody(
                              size: 10,
                              color: const Color(0xFFDFD4F7),
                            ),
                          ),
                        ],
                      ),

                      //? Rodapé: Elementos + badge 1VB Ativo
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Elementos: ${card.elementNames.join(' · ')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: 9.5,
                                color: const Color(0xFFC4B6E3),
                              ),
                            ),
                          ),
                          if (card.specialBadge != null) ...[
                            SizedBox(width: 6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.r,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x3814B88A),
                                borderRadius: BorderRadius.circular(5.r),
                                border: Border.all(
                                  color: const Color(0x7763FFD0),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Text(
                                card.specialBadge!,
                                style: AppTypography.bubbleButton(
                                  size: 10,
                                  color: const Color(0xFFB8FFE8),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: SketchyBorderOverlay(
              radius: 14.r,
              strokeWidth: 2.2,
              doubleStroke: false,
            ),
          ),
        ],
      ),
    );
  }
}

/// Layout vertical responsivo em Portrait (empilha arte da carta + detalhes
/// usando `MediaQuery.sizeOf`, sem depender da escala Landscape do `ScreenUtil`).
class _PortraitPeekCard extends StatelessWidget {
  final BattleCardPeekData card;
  final Size viewportSize;
  final double scale;

  const _PortraitPeekCard({
    required this.card,
    required this.viewportSize,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = math.min(viewportSize.width - 32.0, 344.0 * scale);
    final maxHeight = math.min(viewportSize.height - 64.0, 580.0 * scale);
    final artWidth = (146.0 * scale).clamp(112.0, maxWidth * 0.56);
    final artHeight = artWidth * (194.0 / 130.0);
    final cardRadius = 14.0 * scale;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.all(16.0 * scale),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xE81D123A), Color(0xF2110924)],
              ),
              borderRadius: BorderRadius.circular(cardRadius),
              border: Border.all(
                color: const Color(0x887EFFD9),
                width: 1.3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 36,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //? Miniatura ampliada da carta centralizada no topo
                Center(
                  child: SizedBox(
                    width: artWidth,
                    height: artHeight,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: artWidth,
                          height: artHeight,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9.0 * scale),
                            border: Border.all(
                              color: const Color(0xDDFFFFFF),
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x55D48CFF),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7.5 * scale),
                            child: Image.asset(
                              card.artAssetPath,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (card.elementAssetPaths.isNotEmpty)
                          Positioned(
                            bottom: 10.0 * scale,
                            child: _PortraitElementMedallionRow(
                              assetPaths: card.elementAssetPaths,
                              scale: scale,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 14.0 * scale),

                //? Painel de detalhes empilhado abaixo da carta
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.0 * scale,
                                  vertical: 3.0 * scale,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x44D93B58),
                                  borderRadius: BorderRadius.circular(
                                    5.0 * scale,
                                  ),
                                  border: Border.all(
                                    color: const Color(0x88FF8CA3),
                                    width: AppStroke.hairline,
                                  ),
                                ),
                                child: Text(
                                  card.categoryBadge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 10.5 * scale,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFD8E0),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 6.0 * scale),
                            Flexible(
                              flex: 0,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Segure p/ ver',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: AppTypography.excalifontFamily,
                                    fontSize: 12.0 * scale,
                                    color: const Color(0xFF7EFFD9),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.0 * scale),
                        Text(
                          card.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.philosopher(
                            fontSize: 22.0 * scale,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: const Color(0xFFFFF8F0),
                          ),
                        ),
                        SizedBox(height: 8.0 * scale),
                        Wrap(
                          spacing: 6.0 * scale,
                          runSpacing: 6.0 * scale,
                          children: [
                            _PortraitStatPill(
                              text: 'Mana: ${card.manaCost}',
                              borderColor: const Color(0x6663CBFF),
                              textColor: const Color(0xFFB8E6FF),
                              scale: scale,
                            ),
                            _PortraitStatPill(
                              text: 'Dano: ${card.damageLabel}',
                              borderColor: const Color(0x66FF8CA3),
                              textColor: const Color(0xFFFFD0DC),
                              scale: scale,
                            ),
                            _PortraitStatPill(
                              text: 'Tempo: ${card.timeLabel}',
                              borderColor: const Color(0x667EFFD9),
                              textColor: const Color(0xFFB8FFE8),
                              scale: scale,
                            ),
                          ],
                        ),
                        SizedBox(height: 10.0 * scale),
                        Text(
                          card.description,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 12.0 * scale,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                            color: const Color(0xFFDFD4F7),
                          ),
                        ),
                        SizedBox(height: 12.0 * scale),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Elementos: ${card.elementNames.join(' · ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 11.0 * scale,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFC4B6E3),
                                ),
                              ),
                            ),
                            if (card.specialBadge != null) ...[
                              SizedBox(width: 8.0 * scale),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 9.0 * scale,
                                  vertical: 4.0 * scale,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x3814B88A),
                                  borderRadius: BorderRadius.circular(
                                    5.0 * scale,
                                  ),
                                  border: Border.all(
                                    color: const Color(0x7763FFD0),
                                    width: AppStroke.hairline,
                                  ),
                                ),
                                child: Text(
                                  card.specialBadge!,
                                  style: TextStyle(
                                    fontFamily: AppTypography.excalifontFamily,
                                    fontSize: 11.5 * scale,
                                    color: const Color(0xFFB8FFE8),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: SketchyBorderOverlay(
              radius: cardRadius,
              strokeWidth: 2.2,
              doubleStroke: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _PortraitElementMedallionRow extends StatelessWidget {
  final List<String> assetPaths;
  final double scale;

  const _PortraitElementMedallionRow({
    required this.assetPaths,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final dim = 24.0 * scale;
    final gap = 5.0 * scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < assetPaths.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Container(
            width: dim,
            height: dim,
            padding: EdgeInsets.all(dim * 0.14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xF5F6F2FF),
              border: Border.all(
                color: const Color(0xE614101C),
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66FF8CA3),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                ),
              ],
            ),
            child: Image.asset(
              assetPaths[i],
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ],
      ],
    );
  }
}

class _PortraitStatPill extends StatelessWidget {
  final String text;
  final Color borderColor;
  final Color textColor;
  final double scale;

  const _PortraitStatPill({
    required this.text,
    required this.borderColor,
    required this.textColor,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 9.0 * scale,
        vertical: 4.5 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xD8140C2A),
        borderRadius: BorderRadius.circular(6.0 * scale),
        border: Border.all(
          color: borderColor,
          width: AppStroke.hairline,
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 11.0 * scale,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _PortraitCloseButton extends StatelessWidget {
  final double scale;
  final VoidCallback onTap;

  const _PortraitCloseButton({
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dim = (32.0 * scale).clamp(28.0, 40.0);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: dim,
          height: dim,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B81),
            borderRadius: BorderRadius.circular(8.0 * scale),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: AppStroke.hairline,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66090514),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            AppIcons.close,
            size: dim * 0.56,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _PeekStatPill extends StatelessWidget {
  final String text;
  final Color borderColor;
  final Color textColor;

  const _PeekStatPill({
    required this.text,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.r),
      decoration: BoxDecoration(
        color: const Color(0xD8140C2A),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: borderColor,
          width: AppStroke.hairline,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.uiBold(
          size: 9.5,
          color: textColor,
        ),
      ),
    );
  }
}
