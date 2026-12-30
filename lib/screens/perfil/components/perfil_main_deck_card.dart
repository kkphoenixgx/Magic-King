import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';

/// Cartão de visualização rápida do Main Deck no Perfil do Duelista.
class PerfilMainDeckCard extends StatelessWidget {
  final ProfileMainDeck mainDeck;
  final VoidCallback onTap;

  const PerfilMainDeckCard({
    super.key,
    required this.mainDeck,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: const Color(0xE6231747),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: AppStroke.hairline,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'MAIN DECK',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBold(
                        size: 13,
                        color: const Color(0xFF33E8B2),
                      ),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 1.5.r,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF33E8B2),
                      borderRadius: AppRadius.sharpBorder,
                    ),
                    child: Text(
                      mainDeck.formatTag,
                      style: AppTypography.bubbleButton(
                        size: 9.5,
                        color: const Color(0xFF120B24),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.r),
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxHeight: 86.r),
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFCF42A3), Color(0xFF7D185E)],
                    ),
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44.w,
                        height: 54.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF160E2E),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.53),
                            width: AppStroke.bubble,
                          ),
                        ),
                        child: Icon(
                          AppIcons.sparkles,
                          size: 20.r,
                          color: const Color(0xFFFFE169),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                mainDeck.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.uiBold(
                                  size: 14,
                                  color: const Color(0xFFFFF9EE),
                                ),
                              ),
                              Text(
                                mainDeck.archetype,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bubbleButton(
                                  size: 10,
                                  color: const Color(0xFFEAE4F8),
                                ),
                              ),
                              Text(
                                mainDeck.winRateLabel,
                                style: AppTypography.stat(
                                  size: 9.5,
                                  color: const Color(0xFFC7FFEE),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 6.r),
              Text(
                'Toque para inspecionar as ${mainDeck.cardCount} cartas',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBody(
                  size: 10,
                  color: const Color(0xFFB8A6E8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
