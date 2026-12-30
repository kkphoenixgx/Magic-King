import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Badge de palavra-chave ou edição exibido no modal de zoom da carta.
class CardKeywordBadge {
  final String label;
  final Color accentColor;

  const CardKeywordBadge({
    required this.label,
    required this.accentColor,
  });
}

/// Dados imutáveis para inspeção ampliada de uma carta.
class CardZoomData {
  final String name;
  final String subtitle;
  final String description;
  final int manaCost;
  final String cycleLabel;
  final String statLabel;
  final IconData emblemIcon;
  final Color emblemColor;
  final List<CardKeywordBadge> keywords;

  const CardZoomData({
    required this.name,
    required this.subtitle,
    required this.description,
    required this.manaCost,
    required this.cycleLabel,
    required this.statLabel,
    this.emblemIcon = AppIcons.cycle,
    this.emblemColor = const Color(0xFF33E8B2),
    this.keywords = const [],
  });

  /// Carta de exemplo canônica presente em `magic_king_home.fig`.
  static const CardZoomData guardianSample = CardZoomData(
    name: 'GUARDIÃO TEMPORAL',
    subtitle: 'Tropa Invocada (OPG) · Elemento Tempo',
    description:
        'Ao entrar em campo, avança imediatamente. Quando ativar DUB neste turno, ganha +1d6 até o próximo Dado.',
    manaCost: 3,
    cycleLabel: '2T',
    statLabel: '2d6 · V:1',
    emblemIcon: AppIcons.cycle,
    emblemColor: Color(0xFF33E8B2),
    keywords: [
      CardKeywordBadge(label: 'DUB', accentColor: Color(0xFF54C2FF)),
      CardKeywordBadge(label: 'OPG', accentColor: Color(0xFF33E8B2)),
      CardKeywordBadge(label: 'The Staff', accentColor: Color(0xFFFFE169)),
    ],
  );
}

/// Modal de Zoom de Carta com keywords (`06 · Pop-ups — Bloco 6A`).
class CardZoomModal extends StatelessWidget {
  final CardZoomData card;

  const CardZoomModal({
    super.key,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 422,
      maxHeight: 206,
      padding: EdgeInsets.all(12.r),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF52C1E57), Color(0xFA181033)],
      ),
      borderColor: Colors.white.withValues(alpha: 0.53),
      borderWidth: AppStroke.bubble,
      child: Row(
        children: [
          //? Miniatura ampliada da carta
          Container(
            width: 116.w,
            height: double.infinity,
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: const Color(0xFF140C29),
              borderRadius: AppRadius.sharpBorder,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
                width: AppStroke.hairline,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 22.r,
                      height: 22.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF54C2FF),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: AppStroke.hairline,
                        ),
                      ),
                      child: Text(
                        '${card.manaCost}',
                        style: AppTypography.stat(
                          size: 12,
                          color: const Color(0xFF120B24),
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 1.5.r,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF33E8B2),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        card.cycleLabel,
                        style: AppTypography.bubbleButton(
                          size: 9,
                          color: const Color(0xFF120B24),
                        ),
                      ),
                    ),
                  ],
                ),
                Icon(
                  card.emblemIcon,
                  size: 44.r,
                  color: card.emblemColor,
                ),
                Container(
                  width: double.infinity,
                  height: 24.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.33),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Text(
                    card.statLabel,
                    style: AppTypography.stat(
                      size: 12.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),

          //? Detalhes, descrição e keywords
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle(
                              size: 16,
                              color: const Color(0xFFFFF9EE),
                            ),
                          ),
                          SizedBox(height: 2.r),
                          Text(
                            card.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bubbleButton(
                              size: 10,
                              color: card.emblemColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6.w),
                    StarryCloseButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                Text(
                  card.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBody(
                    size: 10.5,
                    color: const Color(0xFFE7DDFC),
                  ),
                ),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 4.r,
                  children: [
                    for (final kw in card.keywords)
                      Container(
                        height: 22.r,
                        padding: EdgeInsets.symmetric(horizontal: 7.w),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: kw.accentColor.withValues(alpha: 0.20),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: kw.accentColor,
                            width: 1.3,
                          ),
                        ),
                        child: Text(
                          kw.label,
                          style: AppTypography.bubbleButton(
                            size: 9.5,
                            color: const Color(0xFFEAE4F8),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).scale(
          begin: const Offset(0.92, 0.92),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}
