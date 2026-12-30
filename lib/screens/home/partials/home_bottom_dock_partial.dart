import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/screens/home/components/deck_selector_card.dart';
import 'package:magic_king/screens/home/components/play_cta_button.dart';
import 'package:magic_king/screens/home/components/ranking_crest_button.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Partial do dock inferior da Home: organiza o seletor de Deck à esquerda e
/// o agrupamento de Ranking + CTA principal à direita.
class HomeBottomDockPartial extends StatelessWidget {
  final HomeDeckSummary selectedDeck;
  final HomeRankingSummary ranking;
  final HomeModeContent content;
  final VoidCallback onDeckSelectorTap;
  final VoidCallback onRankingTap;
  final VoidCallback onPlayTap;

  const HomeBottomDockPartial({
    super.key,
    required this.selectedDeck,
    required this.ranking,
    required this.content,
    required this.onDeckSelectorTap,
    required this.onRankingTap,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: DeckSelectorCard(
              deck: selectedDeck,
              onTap: onDeckSelectorTap,
            ),
          ),
          SizedBox(width: 10.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RankingCrestButton(
                ranking: ranking,
                onTap: onRankingTap,
              ),
              SizedBox(width: 10.w),
              PlayCtaButton(
                title: content.ctaTitle,
                subtitle: content.ctaSubtitle,
                compactTitle: content.compactCtaTitle,
                onTap: onPlayTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
