import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/field/field_screen.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/screens/preMatch/components/pre_match_duelist_card.dart';
import 'package:magic_king/screens/preMatch/components/pre_match_vs_emblem.dart';
import 'package:magic_king/screens/preMatch/partials/pre_match_chat_dock_partial.dart';
import 'package:magic_king/screens/preMatch/partials/pre_match_top_bar_partial.dart';
import 'package:magic_king/screens/preMatch/services/pre_match_service.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';

/// Sala Pré-Partida (`Sala de Duelo` · `07 - Fluxo MLBB · 02`) com confronto
/// VS, troca rápida de deck, chat com atalhos e entrada limpa em [FieldScreen].
class PreMatchScreen extends StatefulWidget {
  final GameMode mode;
  final MatchFormat? matchFormat;
  final String? modeBadgeLabel;
  final String? roomCode;
  final String? initialDeckId;
  final List<HomeDeckSummary>? availableDecks;
  final String opponentName;
  final IPreMatchService? service;

  const PreMatchScreen({
    super.key,
    required this.mode,
    this.matchFormat,
    this.modeBadgeLabel,
    this.roomCode,
    this.initialDeckId,
    this.availableDecks,
    this.opponentName = 'Kaelen',
    this.service,
  });

  @override
  State<PreMatchScreen> createState() => _PreMatchScreenState();
}

class _PreMatchScreenState extends State<PreMatchScreen> {
  late final IPreMatchService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ??
        PreMatchService(
          mode: widget.mode,
          matchFormat: widget.matchFormat,
          modeBadgeLabel: widget.modeBadgeLabel,
          roomCode: widget.roomCode ?? '#MK-7492',
          initialDeckId: widget.initialDeckId,
          decks: widget.availableDecks,
          opponentName: widget.opponentName,
        );
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _copyRoomCode() {
    Clipboard.setData(ClipboardData(text: _service.roomCode));
    _service.copyRoomCode();
  }

  Future<void> _openDeckPicker() async {
    final chosen = await showStarryDeckSelect(
      context: context,
      decks: _service.availableDecks,
      selectedDeckId: _service.selectedDeck.id,
      onCreateDeckTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const DeckComposerScreen()),
        );
      },
    );
    if (!mounted || chosen == null) return;
    _service.selectDeckById(chosen);
    AppServices.instance.session.selectDeckById(chosen);
  }

  /// Desmonta 100% do lobby antes de montar o campo de batalha (Regra A2).
  void _startDuel() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => FieldScreen(
          mode: _service.mode,
          opponentName: _service.opponentDuelist.name,
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final waveStyle = _service.mode == GameMode.classic
        ? AppModeStyle.ranked
        : AppModeStyle.forMode(_service.mode);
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
                  Color(0xAA140D2C),
                  Color(0x881B1136),
                  Color(0xCC120A24),
                ],
              ),
            ),
          ),

          //? Onda fluida rubi/temática ao fundo do dock
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 124.r,
            child: IgnorePointer(
              child: JadeWaveWidget(style: waveStyle),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.r),
              child: ListenableBuilder(
                listenable: _service,
                builder: (context, _) {
                  return Column(
                    children: [
                      PreMatchTopBarPartial(
                        modeBadgeLabel: _service.modeBadgeLabel,
                        matchFormat: _service.matchFormat,
                        roomCode: _service.roomCode,
                        roomCodeCopied: _service.roomCodeCopied,
                        onBack: () => Navigator.of(context).maybePop(),
                        onCopyCode: _copyRoomCode,
                      ).animate().fadeIn(duration: 220.ms).slideY(
                            begin: -0.12,
                            end: 0,
                            curve: Curves.easeOutCubic,
                          ),
                      SizedBox(height: 12.r),

                      //? Palco VS: Duelista Local | VS | Adversário
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: PreMatchDuelistCard(
                                duelist: _service.localDuelist,
                                onToggleReady: _service.toggleLocalReady,
                                onChangeDeck: _openDeckPicker,
                              ).animate().fadeIn(duration: 260.ms).slideX(
                                    begin: -0.06,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),
                            ),
                            PreMatchVsEmblem(
                              remainingSecondsListenable:
                                  _service.remainingSecondsListenable,
                            ).animate().fadeIn(delay: 60.ms, duration: 240.ms).scale(
                                  begin: const Offset(0.88, 0.88),
                                  end: const Offset(1.0, 1.0),
                                  curve: Curves.easeOutBack,
                                ),
                            Expanded(
                              child: PreMatchDuelistCard(
                                duelist: _service.opponentDuelist,
                              ).animate().fadeIn(duration: 260.ms).slideX(
                                    begin: 0.06,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.r),

                      //? Chat rápido + INICIAR DUELO
                      PreMatchChatDockPartial(
                        latestChatMessage: _service.latestChatMessage,
                        quickChatPresets: _service.quickChatPresets,
                        ctaSubtitle: _service.ctaSubtitle,
                        onSendQuickChat: _service.sendQuickChat,
                        onStartDuel: _startDuel,
                      ).animate().fadeIn(delay: 100.ms, duration: 260.ms).slideY(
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
        ],
      ),
    );
  }
}
