import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/perfil/components/perfil_main_deck_card.dart';
import 'package:magic_king/screens/perfil/components/perfil_match_history_row.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';

/// Partial inferior da tela de Perfil: cartão do Main Deck à esquerda e
/// histórico `LAST PLAYS` à direita.
class PerfilBottomCardsPartial extends StatelessWidget {
  final ProfileMainDeck mainDeck;
  final List<ProfileMatchRecord> recentMatches;
  final VoidCallback onMainDeckTap;

  const PerfilBottomCardsPartial({
    super.key,
    required this.mainDeck,
    required this.recentMatches,
    required this.onMainDeckTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 236.w,
          child: PerfilMainDeckCard(
            mainDeck: mainDeck,
            onTap: onMainDeckTap,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LAST PLAYS (HISTÓRICO)',
                      style: AppTypography.uiBold(
                        size: 13,
                        color: const Color(0xFFEAE4F8),
                      ),
                    ),
                    Text(
                      'Últimas ${recentMatches.length} partidas',
                      style: AppTypography.bubbleButton(
                        size: 10,
                        color: const Color(0xFFB8A6E8),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.r),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < recentMatches.length; i++) ...[
                        Expanded(
                          child: PerfilMatchHistoryRow(
                            record: recentMatches[i],
                          ).animate().fadeIn(
                                delay: (80 + i * 60).ms,
                                duration: 240.ms,
                              ).slideX(begin: 0.04, end: 0),
                        ),
                        if (i < recentMatches.length - 1)
                          SizedBox(height: 6.r),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
