import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/home/partials/home_bottom_dock_partial.dart';
import 'package:magic_king/screens/home/partials/home_hero_stage_partial.dart';
import 'package:magic_king/screens/home/partials/home_sidebar_partial.dart';
import 'package:magic_king/screens/home/partials/home_top_bar_partial.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/home/partials/starry_sky_backdrop.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/screens/missionsHub/missions_hub_screen.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/screens/perfil/perfil_screen.dart';
import 'package:magic_king/screens/preMatch/pre_match_screen.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/screens/shop/shop_sceen.dart';
import 'package:magic_king/screens/story/story_screen.dart';
import 'package:magic_king/widgets/popUps/customRoom/custom_room_modal.dart';
import 'package:magic_king/widgets/popUps/customRoom/services/custom_room_modal_service.dart';
import 'package:magic_king/widgets/popUps/friends/components/friends_drawer_handle.dart';
import 'package:magic_king/widgets/popUps/friends/friends_drawer.dart';
import 'package:magic_king/widgets/popUps/matchFound/match_found_modal.dart';
import 'package:magic_king/widgets/popUps/matchFound/services/match_found_service.dart';
import 'package:magic_king/widgets/popUps/ranking/ranking_pop_up.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';

/// Tela principal (Home) do Magic King construída fielmente a partir de
/// `docs/design/magic_king_home.fig` no estilo *Starry Bubble Glass*.
///
/// Toda comunicação, estado de domínio da Home e dados mockados ficam
/// isolados atrás da interface [IHomeService].
class HomeScreen extends StatefulWidget {
  final IHomeService? service;

  const HomeScreen({
    super.key,
    this.service,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final IHomeService _service;
  late final bool _ownsService;
  late final AnimationController _friendsDrawerController;
  late final CurvedAnimation _friendsDrawerCurve;
  late final ValueNotifier<bool> _isFriendsDrawerOpen;
  late final Listenable _friendsDrawerListenable;
  bool _assetsPrecached = false;

  @override
  void initState() {
    super.initState();
    AppServices.instance.imageCachePolicy.applyLobbyBudget();
    _ownsService = widget.service == null;
    _service = widget.service ?? HomeService();
    _friendsDrawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _friendsDrawerCurve = CurvedAnimation(
      parent: _friendsDrawerController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _isFriendsDrawerOpen = ValueNotifier<bool>(false);
    _friendsDrawerListenable = Listenable.merge([
      _friendsDrawerCurve,
      _isFriendsDrawerOpen,
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_assetsPrecached) return;
    _assetsPrecached = true;
    _precacheCriticalAssets();
  }

  @override
  void dispose() {
    _friendsDrawerCurve.dispose();
    _friendsDrawerController.dispose();
    _isFriendsDrawerOpen.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _precacheCriticalAssets() {
    final policy = AppServices.instance.imageCachePolicy;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final viewportWidth = MediaQuery.sizeOf(context).width;

    precacheImage(
      policy.resizedAssetProvider(
        'assets/images/purple_vangogh_bg.jpg',
        logicalWidth: viewportWidth > 0 ? viewportWidth : 915.0,
        devicePixelRatio: dpr,
      ),
      context,
    );

    const crestAssets = [
      'assets/images/GameTypeArtClassic.png',
      'assets/images/GameTypeArtStorymode.png',
      'assets/images/GameTypeArtRanked.png',
      'assets/images/GameTypeArtCustom.png',
    ];
    final crestWidth = 156.r;
    for (final path in crestAssets) {
      precacheImage(
        policy.resizedAssetProvider(
          path,
          logicalWidth: crestWidth,
          devicePixelRatio: dpr,
        ),
        context,
      );
    }
  }

  void _pushScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  void _openPopUp(Widget popUp) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xB3090514),
      builder: (_) => popUp,
    );
  }

  Future<void> _handlePlayTap() async {
    final mode = _service.selectedMode;
    switch (mode) {
      case GameMode.story:
        _pushScreen(const StoryScreen());
      case GameMode.custom:
        _openPopUp(
          CustomRoomModal(
            onStartRoom: (config) => _openPreMatchLobby(
              GameMode.custom,
              customRoomConfig: config,
            ),
          ),
        );
      case GameMode.classic:
      case GameMode.ranked:
        final format = _service.selectedFormat;
        final modeLabel = mode == GameMode.ranked ? 'RANKED' : 'CLÁSSICO';
        final outcome = await showMatchFoundModal(
          context: context,
          mode: mode,
          modeBadgeLabel: '$modeLabel · ${format.ctaTag} · ${format.cardCount}c',
        );
        if (!mounted || outcome != MatchFoundOutcome.accepted) return;
        _openPreMatchLobby(mode);
    }
  }

  void _openPreMatchLobby(
    GameMode mode, {
    String opponentName = 'Kaelen',
    CustomRoomConfig? customRoomConfig,
  }) {
    final matchFormat = mode == GameMode.custom
        ? MatchFormat.custom
        : _service.selectedMatchFormat;
    final prefix = switch (mode) {
      GameMode.classic => 'CLÁSSICO',
      GameMode.ranked => 'RANKED',
      GameMode.custom => 'CUSTOM',
      GameMode.story => 'HISTÓRIA',
    };
    final resolvedOpponent =
        customRoomConfig?.invitedPlayerName ?? opponentName;
    final resolvedRoomCode = customRoomConfig == null
        ? null
        : (customRoomConfig.roomCode.startsWith('#')
            ? customRoomConfig.roomCode
            : '#${customRoomConfig.roomCode}');
    final badgeLabel = customRoomConfig != null
        ? 'CUSTOM · ${customRoomConfig.deckSize}c · ${customRoomConfig.turnSeconds}s'
        : '$prefix · ${matchFormat.ctaTag}';
    _pushScreen(
      PreMatchScreen(
        mode: mode,
        matchFormat: (mode == GameMode.story || customRoomConfig != null)
            ? null
            : matchFormat,
        modeBadgeLabel: badgeLabel,
        roomCode: resolvedRoomCode,
        initialDeckId: _service.selectedDeck.id,
        availableDecks: _service.decks,
        opponentName: resolvedOpponent,
      ),
    );
  }

  Future<void> _openMissionsHub() async {
    final jumpTarget = await Navigator.of(context).push<MissionJumpTarget>(
      MaterialPageRoute<MissionJumpTarget>(
        builder: (_) => const MissionsHubScreen(),
      ),
    );
    if (!mounted || jumpTarget == null) return;
    switch (jumpTarget) {
      case MissionJumpTarget.classic:
        _service.selectMode(GameMode.classic);
      case MissionJumpTarget.ranked:
        _service.selectMode(GameMode.ranked);
      case MissionJumpTarget.story:
        _service.selectMode(GameMode.story);
      case MissionJumpTarget.deckComposer:
        _pushScreen(const DeckComposerScreen());
    }
  }

  void _toggleFriendsDrawer([bool? open]) {
    final next = open ?? !_isFriendsDrawerOpen.value;
    if (next == _isFriendsDrawerOpen.value) return;
    _isFriendsDrawerOpen.value = next;
    if (next) {
      _friendsDrawerController.forward();
    } else {
      _friendsDrawerController.reverse();
    }
  }

  Future<void> _openQuickDeckPicker() async {
    final chosenDeckId = await showStarryDeckSelect(
      context: context,
      decks: _service.decks,
      selectedDeckId: _service.selectedDeck.id,
      onCreateDeckTap: () => _pushScreen(const DeckComposerScreen()),
    );
    if (!mounted || chosenDeckId == null) return;
    _service.selectDeckById(chosenDeckId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      body: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          final mode = _service.selectedMode;
          final modeStyle = AppModeStyle.forMode(mode);
          final modeContent = _service.activeModeContent;

          return Stack(
            children: [
              //? Fundo estrelado Van Gogh + pontos estelares por modo
              Positioned.fill(
                child: StarrySkyBackdrop(style: modeStyle),
              ),

              //? Onda inferior fluida com morph contínuo de cor e impulso ao trocar modo
                Positioned(
                  left: 170.w,
                  right: 0,
                  bottom: 0,
                  height: 198.r,
                  child: IgnorePointer(
                    child: JadeWaveWidget(
                      style: modeStyle,
                      height: 198.r,
                    ),
                  ),
                ),

                //? Layout principal: Sidebar à esquerda + Conteúdo em SafeArea
                Row(
                  children: [
                    HomeSidebarPartial(
                      selectedMode: mode,
                      deckCountBadge: _service.selectedDeck.countBadge,
                      hasShopHighlight: _service.hasShopHighlight,
                      onModeSelected: _service.selectMode,
                      onDeckTap: () => _pushScreen(const DeckComposerScreen()),
                      onShopTap: () => _pushScreen(const ShopSceen()),
                    ),
                    Expanded(
                      child: SafeArea(
                        left: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 12.r,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              //? Barra superior (Perfil, Moedas, Missões, Ações)
                              HomeTopBarPartial(
                                profile: _service.profile,
                                formattedDiamonds: _service.formatStatNumber(
                                  _service.profile.diamonds,
                                ),
                                formattedCoins: _service.formatStatNumber(
                                  _service.profile.coins,
                                ),
                                pendingMissionsCount:
                                    _service.pendingMissionsCount,
                                onProfileTap: () =>
                                    _pushScreen(const PerfilScreen()),
                                onDiamondsTap: () => _pushScreen(
                                  const ShopSceen(
                                    initialCategory: ShopCategory.dimas,
                                  ),
                                ),
                                onCoinsTap: () => _pushScreen(
                                  const ShopSceen(
                                    initialCategory: ShopCategory.dimas,
                                  ),
                                ),
                                onFriendsTap: () => _toggleFriendsDrawer(true),
                                onAchievementsTap: _openMissionsHub,
                                onConfigTap: () =>
                                    _pushScreen(const ConfigurationsScreen()),
                              ).animate().fadeIn(duration: 260.ms).slideY(
                                    begin: -0.15,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),

                              //? Palco central do modo ativo
                              Expanded(
                                child: HomeHeroStagePartial(
                                  content: modeContent,
                                  style: modeStyle,
                                  selectedFormat: _service.selectedFormat,
                                  selectedMatchFormat:
                                      _service.selectedMatchFormat,
                                  showFormatSelector:
                                      _service.showsFormatSelector,
                                  onFormatSelected: _service.selectFormat,
                                ).animate().fadeIn(
                                      delay: 70.ms,
                                      duration: 280.ms,
                                    ),
                              ),

                              //? Dock inferior (Deck, Ranking, CTA Jogar)
                              HomeBottomDockPartial(
                                selectedDeck: _service.selectedDeck,
                                ranking: _service.ranking,
                                content: modeContent,
                                onDeckSelectorTap: _openQuickDeckPicker,
                                onRankingTap: () =>
                                    _openPopUp(const RankingPopUp()),
                                onPlayTap: _handlePlayTap,
                              ).animate().fadeIn(
                                    delay: 120.ms,
                                    duration: 280.ms,
                                  ).slideY(
                                    begin: 0.18,
                                    end: 0,
                                    curve: Curves.easeOutCubic,
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                //? Scrim + Puxador + Drawer Retrátil de Amigos sem rebuildar a Home
                AnimatedBuilder(
                  animation: _friendsDrawerListenable,
                  builder: (context, drawerChild) {
                    final progress = _friendsDrawerCurve.value;
                    final isOpen = _isFriendsDrawerOpen.value;
                    final drawerWidth = 316.w;
                    final isDismissed = !isOpen && progress == 0.0;

                    return Stack(
                      children: [
                        if (!isDismissed)
                          Positioned.fill(
                            child: IgnorePointer(
                              ignoring: !isOpen,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _toggleFriendsDrawer(false),
                                child: ColoredBox(
                                  color: const Color(0xFF090514)
                                      .withValues(alpha: 0.40 * progress),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          right: progress * drawerWidth,
                          top: 175.r,
                          child: FriendsDrawerHandle(
                            isOpen: isOpen,
                            hasOnlineFriends: _service.profile.hasOnlineFriends,
                            onTap: () => _toggleFriendsDrawer(),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          bottom: 0,
                          right: (progress - 1.0) * (drawerWidth + 10.w),
                          child: Offstage(
                            offstage: isDismissed,
                            child: IgnorePointer(
                              ignoring: !isOpen,
                              child: drawerChild,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  child: FriendsDrawer(
                    onClose: () => _toggleFriendsDrawer(false),
                    onInviteOrJoinFriend: (friend) {
                      _toggleFriendsDrawer(false);
                      _openPreMatchLobby(
                        _service.selectedMode == GameMode.story
                            ? GameMode.classic
                            : _service.selectedMode,
                        opponentName: friend.name,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      );
  }
}
