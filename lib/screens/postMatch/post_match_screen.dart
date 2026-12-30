import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/screens/postMatch/components/post_match_mvp_card_panel.dart';
import 'package:magic_king/screens/postMatch/partials/post_match_opponent_actions_partial.dart';
import 'package:magic_king/screens/postMatch/partials/post_match_progression_partial.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';
import 'package:magic_king/screens/preMatch/pre_match_screen.dart';
import 'package:magic_king/screens/report/report_screen.dart';
import 'package:magic_king/screens/report/services/report_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Tela Pós-Partida (`VITÓRIA!` · `07 - Fluxo MLBB · 03`) com progressão
/// animada de LP/XP, Carta Destaque MVP, atalhos sociais/report e rematch.
class PostMatchScreen extends StatefulWidget {
  final IPostMatchService? service;

  const PostMatchScreen({
    super.key,
    this.service,
  });

  @override
  State<PostMatchScreen> createState() => _PostMatchScreenState();
}

class _PostMatchScreenState extends State<PostMatchScreen> {
  late final IPostMatchService _service;
  late final bool _ownsService;
  bool _showMvpPeek = false;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? PostMatchService();
    _service.claimMatchRewardsOnce();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _openDeckComposer() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DeckComposerScreen()),
    );
  }

  void _openReportOpponent() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportScreen(
          service: ReportService(
            matchContextLabel: _service.summary.reportContextLabel,
          ),
        ),
      ),
    );
  }

  void _playAgain() {
    final session = AppServices.instance.session;
    final availableDecks = session.decks
        .map(HomeDeckSummary.fromPlayerDeck)
        .toList(growable: false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PreMatchScreen(
          mode: _service.summary.mode,
          opponentName: _service.summary.opponentName,
          availableDecks: availableDecks,
          initialDeckId: session.selectedDeckId,
        ),
      ),
    );
  }

  void _returnToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _service.summary;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: AppServices.instance.imageCachePolicy.resizedAssetProvider(
              'assets/images/purple_vangogh_bg.jpg',
              logicalWidth: viewportWidth > 0 ? viewportWidth : 915.0,
              devicePixelRatio: dpr,
            ),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xA6120B26),
                  Color(0x88151232),
                  Color(0xCC0D232A),
                ],
              ),
            ),
          ),

          //? Onda esmeralda fluida na base
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 120.r,
            child: IgnorePointer(
              child: JadeWaveWidget(
                style: summary.isVictory
                    ? AppModeStyle.classic
                    : AppModeStyle.ranked,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.r),
              child: ListenableBuilder(
                listenable: _service,
                builder: (context, _) {
                  return Column(
                    children: [
                      //? Cabeçalho: Coroa + VITÓRIA! +32 LP + Recompensas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/magic_king_logo.png',
                                  width: 26.r,
                                  height: 26.r,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 8.w),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            summary.headline,
                                            style: AppTypography.heroTitle(
                                              size: 22,
                                              color: const Color(0xFFFFF8F0),
                                            ).copyWith(height: 1.0),
                                          ),
                                          SizedBox(width: 8.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 8.w,
                                              vertical: 2.5.r,
                                            ),
                                            decoration: BoxDecoration(
                                              color: summary.isVictory
                                                  ? const Color(0x4414B88A)
                                                  : const Color(0x44D93B58),
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                              border: Border.all(
                                                color: summary.isVictory
                                                    ? const Color(0xAA63FFD0)
                                                    : const Color(0xAAFF9EB0),
                                                width: AppStroke.hairline,
                                              ),
                                            ),
                                            child: Text(
                                              summary.lpBadgeLabel,
                                              style: AppTypography.bubbleButton(
                                                size: 11,
                                                color: summary.isVictory
                                                    ? const Color(0xFF9EFFE0)
                                                    : const Color(0xFFFF9EB0),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 2.r),
                                      Text(
                                        summary.matchSubtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.uiBody(
                                          size: 9.5,
                                          color: const Color(0xFFC4B6E3),
                                        ).copyWith(height: 1.0),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RewardGainPill(
                                assetPath: 'assets/images/coin-icon.png',
                                label: '+${summary.earnedCoins}',
                              ),
                              SizedBox(width: 7.w),
                              _RewardGainPill(
                                assetPath: 'assets/images/diamond-icon.png',
                                label: '+${summary.earnedDimas}',
                                trailingTag: summary.dimasBonusTag,
                              ),
                            ],
                          ),
                        ],
                      ).animate().fadeIn(duration: 240.ms).slideY(
                            begin: -0.14,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          ),
                      SizedBox(height: 10.r),

                      //? Corpo em 3 colunas: Progressão | MVP | Adversário
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 35,
                              child: PostMatchProgressionPartial(
                                summary: summary,
                              ).animate().fadeIn(duration: 260.ms).slideX(
                                    begin: -0.05,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              flex: 32,
                              child: PostMatchMvpCardPanel(
                                summary: summary,
                                onInspectMvp: () =>
                                    setState(() => _showMvpPeek = true),
                              ).animate().fadeIn(delay: 60.ms, duration: 280.ms).scale(
                                    begin: const Offset(0.94, 0.94),
                                    end: const Offset(1.0, 1.0),
                                    curve: Curves.easeOutBack,
                                  ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              flex: 33,
                              child: PostMatchOpponentActionsPartial(
                                summary: summary,
                                friendRequestSent: _service.friendRequestSent,
                                onAddFriend: _service.sendOpponentFriendRequest,
                                onInspectReplay: _service.notifyReplayUnavailable,
                                onReportOpponent: _openReportOpponent,
                              ).animate().fadeIn(duration: 260.ms).slideX(
                                    begin: 0.05,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10.r),

                      //? Rodapé: Voltar à Home | Ajustar Deck | JOGAR NOVAMENTE
                      SizedBox(
                        height: 44.r,
                        child: Row(
                          children: [
                            _PostMatchSecondaryBtn(
                              icon: AppIcons.home,
                              label: 'Voltar à Home',
                              onTap: _returnToHome,
                            ),
                            SizedBox(width: 8.w),
                            _PostMatchSecondaryBtn(
                              icon: AppIcons.layers,
                              label: 'Ajustar Deck',
                              iconColor: const Color(0xFFDF9EFF),
                              onTap: _openDeckComposer,
                            ),
                            if (_service.feedbackMessage != null) ...[
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  _service.feedbackMessage!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBold(
                                    size: 9.5,
                                    color: const Color(0xFF9EFFE0),
                                  ),
                                ),
                              ),
                            ] else
                              const Spacer(),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                StarryBubbleButton(
                                  label: 'JOGAR NOVAMENTE',
                                  icon: AppIcons.rotateCcw,
                                  width: 214,
                                  height: 44,
                                  fontSize: 15,
                                  onTap: _playAgain,
                                ),
                                const Positioned.fill(
                                  child: SketchyImpactTicksOverlay(
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 110.ms, duration: 240.ms).slideY(
                            begin: 0.14,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          ),
                    ],
                  );
                },
              ),
            ),
          ),

          //? Overlay BattleCardPeek ao clicar na Carta Destaque MVP
          if (_showMvpPeek)
            Positioned.fill(
              child: BattleCardPeekOverlay(
                card: summary.mvpPeekData,
                onDismiss: () => setState(() => _showMvpPeek = false),
              ),
            ),
        ],
      ),
    );
  }
}

class _RewardGainPill extends StatelessWidget {
  final String assetPath;
  final String label;
  final String? trailingTag;

  const _RewardGainPill({
    required this.assetPath,
    required this.label,
    this.trailingTag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.r,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: const Color(0xCC1E143B),
        borderRadius: BorderRadius.circular(7.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            assetPath,
            width: 14.r,
            height: 14.r,
            fit: BoxFit.contain,
          ),
          SizedBox(width: 5.w),
          Text(
            label,
            style: AppTypography.stat(
              size: 11,
              color: const Color(0xFFFFE169),
            ),
          ),
          if (trailingTag != null && trailingTag!.isNotEmpty) ...[
            SizedBox(width: 5.w),
            Text(
              trailingTag!,
              style: AppTypography.uiBody(
                size: 8.5,
                color: const Color(0xFFB8A6E8),
              ).copyWith(height: 1.0),
            ),
          ],
        ],
      ),
    );
  }
}

class _PostMatchSecondaryBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;

  const _PostMatchSecondaryBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38.r,
          padding: EdgeInsets.symmetric(horizontal: 13.w),
          decoration: BoxDecoration(
            color: const Color(0xE6221642),
            borderRadius: BorderRadius.circular(9.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.24),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14.r, color: iconColor),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTypography.uiBold(size: 10.5, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
