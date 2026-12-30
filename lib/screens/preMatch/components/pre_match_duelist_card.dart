import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/preMatch/services/pre_match_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Cartão de duelista na `Sala de Duelo` (Esmeralda para o jogador local com
/// botão `Trocar` deck e toggle `PRONTO`; Rubi para o adversário).
class PreMatchDuelistCard extends StatelessWidget {
  final PreMatchDuelistInfo duelist;
  final VoidCallback? onToggleReady;
  final VoidCallback? onChangeDeck;

  const PreMatchDuelistCard({
    super.key,
    required this.duelist,
    this.onToggleReady,
    this.onChangeDeck,
  });

  @override
  Widget build(BuildContext context) {
    final isLocal = duelist.isLocalPlayer;
    final accent = isLocal ? const Color(0xFF63FFD0) : const Color(0xFFFF8CA3);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isLocal
                  ? const [Color(0x99124B4A), Color(0xC2171236)]
                  : const [Color(0x994F1936), Color(0xC21A1032)],
            ),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isLocal
                  ? const Color(0xAA4DFFBE)
                  : const Color(0x99FF8CA3),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //? Cabeçalho: Avatar + Nome/Elo + Badge PRONTO / ESCOLHENDO
              Row(
                children: [
                  Container(
                    width: 42.r,
                    height: 42.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xCC160E2E),
                      borderRadius: BorderRadius.circular(9.r),
                      border: Border.all(color: accent, width: 1.4),
                    ),
                    child: isLocal
                        ? Image.asset(
                            'assets/images/magic_king_logo.png',
                            width: 28.r,
                            height: 28.r,
                            fit: BoxFit.contain,
                          )
                        : Text(
                            duelist.avatarInitial,
                            style: AppTypography.sectionTitle(
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          duelist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sectionTitle(
                            size: 16,
                            color: Colors.white,
                          ).copyWith(letterSpacing: 0.2),
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                duelist.divisionLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.uiBold(
                                  size: 8.8,
                                  color: accent,
                                ),
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              duelist.tag,
                              style: AppTypography.uiBody(
                                size: 8.5,
                                color: const Color(0xFFA698CC),
                              ).copyWith(height: 1.0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  _ReadyStatusBadge(
                    isReady: duelist.isReady,
                    onTap: onToggleReady,
                  ),
                ],
              ),

              //? Cartão interno do Deck Equipado / Adversário
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: const Color(0xB3160E2E),
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 58.r,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(
                          color: const Color(0xCCFFFFFF),
                          width: AppStroke.hairline,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: Image.asset(
                          'assets/images/welcome_card.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLocal
                                ? 'DECK EQUIPADO · ×${duelist.deckCardCount}'
                                : 'DECK ADVERSÁRIO · ×${duelist.deckCardCount}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBold(
                              size: 8.5,
                              color: accent,
                            ),
                          ),
                          SizedBox(height: 2.r),
                          Text(
                            duelist.deckName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle(
                              size: 14.5,
                              color: Colors.white,
                            ).copyWith(letterSpacing: 0.1),
                          ),
                          SizedBox(height: 2.r),
                          Text(
                            'Arquétipo: ${duelist.deckArchetype}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bubbleButton(
                              size: 9.5,
                              color: const Color(0xFFD8D0EC),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isLocal && onChangeDeck != null) ...[
                      SizedBox(width: 6.w),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: onChangeDeck,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.r,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC2C1D54),
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.30),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Text(
                              'Trocar',
                              style: AppTypography.uiBold(
                                size: 9.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              //? Rodapé: Elementos do Deck / Aura Detectada
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isLocal ? 'Elementos do Deck:' : 'Aura Detectada:',
                    style: AppTypography.uiBody(
                      size: 9.5,
                      color: const Color(0xFFD8D0EC),
                    ).copyWith(height: 1.0),
                  ),
                  ElementMedallionRow(
                    assetPaths: duelist.elementAssetPaths,
                    size: 17,
                    gap: 4,
                    showGlow: true,
                    glowColor: accent.withValues(alpha: 0.45),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: SketchyBorderOverlay(
            radius: 12.r,
            strokeWidth: 2.0,
            doubleStroke: false,
          ),
        ),
      ],
    );
  }
}

class _ReadyStatusBadge extends StatelessWidget {
  final bool isReady;
  final VoidCallback? onTap;

  const _ReadyStatusBadge({
    required this.isReady,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badge = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.r),
      decoration: BoxDecoration(
        color: isReady ? const Color(0x4414B88A) : const Color(0x44B87A14),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: isReady ? const Color(0xCC63FFD0) : const Color(0xCCFFD166),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isReady ? AppIcons.check : AppIcons.cycle,
            size: 11.r,
            color: isReady ? const Color(0xFF9EFFE0) : const Color(0xFFFFE18C),
          ),
          SizedBox(width: 4.w),
          Text(
            isReady ? 'PRONTO' : 'ESCOLHENDO',
            style: AppTypography.uiBold(
              size: 8.8,
              color: isReady ? const Color(0xFF9EFFE0) : const Color(0xFFFFE18C),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return badge;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: badge),
    );
  }
}
