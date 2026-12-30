import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/services/player_session_service.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Formatos padrão selecionáveis na Home (Bullet, Rapid e Normal), alinhados
/// ao enum canônico [MatchFormat].
enum HomeMatchFormat {
  bullet(
    label: 'Bullet',
    cardCount: 12,
    playerHp: 20,
    ctaTag: 'BULLET',
  ),
  rapid(
    label: 'Rapid',
    cardCount: 20,
    playerHp: 30,
    ctaTag: 'RAPID',
  ),
  normal(
    label: 'Normal',
    cardCount: 25,
    playerHp: 40,
    ctaTag: 'NORMAL',
  );

  final String label;
  final int cardCount;
  final int playerHp;
  final String ctaTag;

  const HomeMatchFormat({
    required this.label,
    required this.cardCount,
    required this.playerHp,
    required this.ctaTag,
  });

  /// Converte este formato da Home para o [MatchFormat] canônico da sessão.
  MatchFormat get toMatchFormat => switch (this) {
        HomeMatchFormat.bullet => MatchFormat.bullet,
        HomeMatchFormat.rapid => MatchFormat.rapid,
        HomeMatchFormat.normal => MatchFormat.normal,
      };

  /// Mapeia um [MatchFormat] canônico para o formato equivalente na Home.
  static HomeMatchFormat fromMatchFormat(MatchFormat format) {
    return switch (format) {
      MatchFormat.bullet => HomeMatchFormat.bullet,
      MatchFormat.rapid => HomeMatchFormat.rapid,
      MatchFormat.normal => HomeMatchFormat.normal,
      MatchFormat.custom => HomeMatchFormat.normal,
    };
  }

  /// Rótulo textual compacto sem emoji (o coração é renderizado via `ExcalidrawHeartIcon`).
  String get specLabel => '${cardCount}c · $playerHp HP';
}

/// Resumo do perfil do jogador exibido na barra superior da Home.
class HomePlayerProfile {
  final String name;
  final String tag;
  final int level;
  final double xpProgress;
  final int diamonds;
  final int coins;
  final bool hasOnlineFriends;

  const HomePlayerProfile({
    required this.name,
    required this.tag,
    required this.level,
    required this.xpProgress,
    required this.diamonds,
    required this.coins,
    required this.hasOnlineFriends,
  });
}

/// Resumo de um deck disponível para seleção rápida no dock da Home,
/// preservando o vínculo explícito de [mode] e [format] (Regra A3).
class HomeDeckSummary {
  final String id;
  final String name;
  final String archetype;
  final GameMode mode;
  final MatchFormat format;
  final int cardCount;
  final bool hasSubdeck;
  final List<String> elementAssetPaths;

  const HomeDeckSummary({
    required this.id,
    required this.name,
    required this.archetype,
    this.mode = GameMode.classic,
    this.format = MatchFormat.bullet,
    required this.cardCount,
    this.hasSubdeck = false,
    this.elementAssetPaths = const [
      ElementAssets.tempo,
      ElementAssets.arcano,
      ElementAssets.magico,
    ],
  });

  /// Converte um [PlayerDeckRecord] da sessão central em [HomeDeckSummary].
  factory HomeDeckSummary.fromPlayerDeck(PlayerDeckRecord record) {
    return HomeDeckSummary(
      id: record.id,
      name: record.name,
      archetype: record.archetype,
      mode: record.mode,
      format: record.format,
      cardCount: record.cardCount,
      hasSubdeck: record.hasSubdeck,
      elementAssetPaths: record.elementAssetPaths,
    );
  }

  /// Selo curto de quantidade de cartas (`×12`, `×20`, `×25`, `×40`).
  String get countBadge => '×$cardCount';

  /// Rótulo curto do modo explícito vinculado a este deck.
  String get modeBadgeLabel => switch (mode) {
        GameMode.classic => 'Classic',
        GameMode.ranked => 'Ranked',
        GameMode.custom => 'Custom',
        GameMode.story => 'Story',
      };
}

/// Resumo de liga e posição no ranking exibido no dock e no modo Ranked.
class HomeRankingSummary {
  final int rankPosition;
  final String shortTier;
  final String fullDivision;
  final int currentLp;
  final int targetLp;

  const HomeRankingSummary({
    required this.rankPosition,
    required this.shortTier,
    required this.fullDivision,
    required this.currentLp,
    required this.targetLp,
  });

  String get dockSubtitle => '#$rankPosition · $shortTier';
  double get lpProgress => (currentLp / targetLp).clamp(0.0, 1.0);
}

/// Card de progresso exibido sob a arte do modo (Campanha Story ou Elo Ranked).
class HomeProgressBannerData {
  final String title;
  final String trailingLabel;
  final double progress;
  final Color backgroundColor;
  final Color borderColor;
  final LinearGradient fillGradient;

  const HomeProgressBannerData({
    required this.title,
    required this.trailingLabel,
    required this.progress,
    required this.backgroundColor,
    required this.borderColor,
    required this.fillGradient,
  });
}

/// Conteúdo textual e visual contextual de cada modo selecionado na Home.
class HomeModeContent {
  final GameMode mode;
  final String sidebarLabel;
  final String ribbonText;
  final IconData ribbonIcon;
  final String heroTitle;
  final String heroDescription;
  final String ctaTitle;
  final String ctaSubtitle;
  final bool compactCtaTitle;
  final HomeProgressBannerData? progressBanner;

  const HomeModeContent({
    required this.mode,
    required this.sidebarLabel,
    required this.ribbonText,
    required this.ribbonIcon,
    required this.heroTitle,
    required this.heroDescription,
    required this.ctaTitle,
    required this.ctaSubtitle,
    this.compactCtaTitle = false,
    this.progressBanner,
  });
}

/// Contrato explícito do service da Home.
///
/// Expõe apenas estado somente-leitura e comandos de intenção necessários
/// para a composição visual da [HomeScreen], mantendo baixo acoplamento.
abstract interface class IHomeService implements Listenable {
  HomePlayerProfile get profile;
  HomeRankingSummary get ranking;
  List<HomeDeckSummary> get decks;
  bool get hasShopHighlight;
  bool get showsFormatSelector;
  int get pendingMissionsCount;

  GameMode get selectedMode;
  HomeMatchFormat get selectedFormat;
  MatchFormat get selectedMatchFormat;
  HomeDeckSummary get selectedDeck;
  HomeModeContent get activeModeContent;

  void selectMode(GameMode mode);
  void selectFormat(HomeMatchFormat format);
  void selectDeckById(String deckId);
  String formatStatNumber(int value);
  String sidebarLabelFor(GameMode mode);
  HomeModeContent contentFor(GameMode mode);
  void dispose();
}

/// Implementação Fase 1 do contrato [IHomeService], conectada à carteira
/// compartilhada ([IWalletService]) e à sessão central ([IPlayerSessionService]).
class HomeService extends ChangeNotifier implements IHomeService {
  final IWalletService _wallet;
  final IPlayerSessionService _session;
  final IMissionsHubService _missionsHub;
  final HomePlayerProfile _baseProfile;
  final List<HomeDeckSummary>? _customDecks;
  final int? _pendingMissionsCountOverride;

  int _customDeckIndex = 0;
  late int _lastPendingMissionsCount;

  @override
  final HomeRankingSummary ranking;
  @override
  final bool hasShopHighlight;

  HomeService({
    IWalletService? wallet,
    IPlayerSessionService? session,
    IMissionsHubService? missionsHub,
    HomePlayerProfile? profile,
    HomeRankingSummary? ranking,
    List<HomeDeckSummary>? decks,
    this.hasShopHighlight = false,
    int? pendingMissionsCount,
    GameMode? initialMode,
    HomeMatchFormat? initialFormat,
    int? initialDeckIndex,
  })  : _wallet = wallet ?? AppServices.instance.wallet,
        _session = session ?? AppServices.instance.session,
        _missionsHub = missionsHub ?? AppServices.instance.missionsHub,
        _baseProfile = profile ?? _defaultProfile,
        ranking = ranking ?? _defaultRanking,
        _pendingMissionsCountOverride = pendingMissionsCount,
        _customDecks =
            decks != null ? List<HomeDeckSummary>.unmodifiable(decks) : null {
    if (_customDecks != null && _customDecks.isNotEmpty) {
      _customDeckIndex =
          (initialDeckIndex ?? 0).clamp(0, _customDecks.length - 1);
    } else if (initialDeckIndex != null &&
        initialDeckIndex >= 0 &&
        initialDeckIndex < _session.decks.length) {
      _session.selectDeckById(_session.decks[initialDeckIndex].id);
    }

    if (initialMode != null) {
      _session.selectMode(initialMode);
    }
    if (initialFormat != null) {
      _session.selectFormat(initialFormat.toMatchFormat);
    }

    _lastPendingMissionsCount = this.pendingMissionsCount;
    _wallet.addListener(_onSharedServiceChanged);
    _session.addListener(_onSharedServiceChanged);
    _missionsHub.addListener(_onMissionsHubChanged);
  }

  static const HomePlayerProfile _defaultProfile = HomePlayerProfile(
    name: 'Aethelgard',
    tag: '#0482',
    level: 14,
    xpProgress: 0.75,
    diamonds: WalletService.defaultInitialDiamonds,
    coins: WalletService.defaultInitialCoins,
    hasOnlineFriends: true,
  );

  static const HomeRankingSummary _defaultRanking = HomeRankingSummary(
    rankPosition: 148,
    shortTier: 'Ouro',
    fullDivision: 'OURO II',
    currentLp: 1420,
    targetLp: 1600,
  );

  void _onSharedServiceChanged() {
    notifyListeners();
  }

  void _onMissionsHubChanged() {
    final currentPending = pendingMissionsCount;
    if (currentPending == _lastPendingMissionsCount) return;
    _lastPendingMissionsCount = currentPending;
    notifyListeners();
  }

  @override
  int get pendingMissionsCount =>
      _pendingMissionsCountOverride ?? _missionsHub.totalClaimableAcrossAllTabs;

  @override
  HomePlayerProfile get profile => HomePlayerProfile(
        name: _baseProfile.name,
        tag: _baseProfile.tag,
        level: _baseProfile.level,
        xpProgress: _baseProfile.xpProgress,
        diamonds: _wallet.diamonds,
        coins: _wallet.coins,
        hasOnlineFriends: _baseProfile.hasOnlineFriends,
      );

  @override
  List<HomeDeckSummary> get decks =>
      _customDecks ??
      _session.decks
          .map(HomeDeckSummary.fromPlayerDeck)
          .toList(growable: false);

  @override
  bool get showsFormatSelector =>
      selectedMode != GameMode.story && selectedMode != GameMode.custom;

  @override
  GameMode get selectedMode => _session.selectedMode;

  @override
  MatchFormat get selectedMatchFormat => _session.selectedFormat;

  @override
  HomeMatchFormat get selectedFormat =>
      HomeMatchFormat.fromMatchFormat(_session.selectedFormat);

  @override
  HomeDeckSummary get selectedDeck {
    if (_customDecks != null && _customDecks.isNotEmpty) {
      return _customDecks[_customDeckIndex];
    }
    return HomeDeckSummary.fromPlayerDeck(_session.selectedDeck);
  }

  @override
  HomeModeContent get activeModeContent => contentFor(selectedMode);

  /// Altera o modo principal ativo na sidebar e propaga para a sessão central.
  @override
  void selectMode(GameMode mode) {
    if ((mode == GameMode.classic || mode == GameMode.ranked) &&
        _session.selectedFormat == MatchFormat.custom) {
      _session.selectFormat(MatchFormat.normal);
    }
    _session.selectMode(mode);
  }

  /// Altera o formato de partida (Bullet, Rapid ou Normal) na sessão central.
  @override
  void selectFormat(HomeMatchFormat format) {
    _session.selectFormat(format.toMatchFormat);
  }

  /// Seleciona um deck pelo identificador e força automaticamente a troca do
  /// `selectedMode` e do `selectedFormat` vinculados àquele deck (Regra A3).
  @override
  void selectDeckById(String deckId) {
    if (_customDecks != null) {
      final index = _customDecks.indexWhere((deck) => deck.id == deckId);
      if (index == -1) return;
      final deck = _customDecks[index];
      _customDeckIndex = index;
      _session.selectMode(deck.mode);
      _session.selectFormat(deck.format);
      notifyListeners();
      return;
    }

    _session.selectDeckById(deckId);
  }

  /// Formata inteiros com separador de milhar (`4850` -> `4,850`, `-1000` -> `-1,000`).
  @override
  String formatStatNumber(int value) {
    final isNegative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return isNegative ? '-$buffer' : buffer.toString();
  }

  /// Retorna o rótulo curto de cada modo na barra lateral.
  @override
  String sidebarLabelFor(GameMode mode) {
    return switch (mode) {
      GameMode.classic => 'Classic',
      GameMode.story => 'Story',
      GameMode.ranked => 'Rank',
      GameMode.custom => 'Custom',
    };
  }

  /// Retorna os metadados textuais e de progresso para o modo informado.
  @override
  HomeModeContent contentFor(GameMode mode) {
    return switch (mode) {
      GameMode.classic => HomeModeContent(
          mode: GameMode.classic,
          sidebarLabel: 'Classic',
          ribbonText: 'MODO CLÁSSICO · ARENA LIVRE',
          ribbonIcon: AppIcons.sparkles,
          heroTitle: 'DUELO CLÁSSICO',
          heroDescription:
              'Domine o Ciclo Temporal e a magia do DUB nos 5 Dados sem arriscar pontos de liga!',
          ctaTitle: 'JOGAR',
          ctaSubtitle: 'CLÁSSICO · ${selectedFormat.ctaTag}',
        ),
      GameMode.story => const HomeModeContent(
          mode: GameMode.story,
          sidebarLabel: 'Story',
          ribbonText: 'MODO HISTÓRIA · CAPÍTULO II',
          ribbonIcon: AppIcons.crown,
          heroTitle: 'A TORRE DO TEMPO',
          heroDescription:
              'Desvende a origem das 3 Gemas da Coroa e derrote os guardiões do Ciclo Temporal!',
          ctaTitle: 'JOGAR',
          ctaSubtitle: 'CAMPANHA · FASE 2-4',
          progressBanner: HomeProgressBannerData(
            title: 'CHEFE: GUARDIÃO',
            trailingLabel: '60% · 3/5 FASES',
            progress: 0.60,
            backgroundColor: Color(0xE614224A),
            borderColor: Color(0x8854C2FF),
            fillGradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF54C2FF), Color(0xFF24E5B2)],
            ),
          ),
        ),
      GameMode.ranked => HomeModeContent(
          mode: GameMode.ranked,
          sidebarLabel: 'Rank',
          ribbonText: 'TEMPORADA I · LIGA DO REI',
          ribbonIcon: AppIcons.crown,
          heroTitle: 'ARENA RANQUEADA',
          heroDescription:
              'Mostre sua maestria nos 5 Dados, suba de elo e conquiste tesouros reais!',
          ctaTitle: 'JOGAR',
          ctaSubtitle: 'RANKED · ${selectedFormat.ctaTag}',
          progressBanner: HomeProgressBannerData(
            title: ranking.fullDivision,
            trailingLabel:
                '${formatStatNumber(ranking.currentLp)} / ${formatStatNumber(ranking.targetLp)} LP',
            progress: ranking.lpProgress,
            backgroundColor: const Color(0xE6331226),
            borderColor: const Color(0x88FF788B),
            fillGradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFF6B81), Color(0xFFC70D8E)],
            ),
          ),
        ),
      GameMode.custom => const HomeModeContent(
          mode: GameMode.custom,
          sidebarLabel: 'Custom',
          ribbonText: 'MODO CUSTOM · SALA PRIVADA',
          ribbonIcon: AppIcons.sparkles,
          heroTitle: 'SALA CUSTOMIZADA',
          heroDescription:
              'Crie sua própria arena com regras livres, convide amigos por código e teste combos sem limites!',
          ctaTitle: 'CRIAR SALA',
          ctaSubtitle: 'CUSTOM · CÓDIGO',
          compactCtaTitle: true,
        ),
    };
  }

  @override
  void dispose() {
    _wallet.removeListener(_onSharedServiceChanged);
    _session.removeListener(_onSharedServiceChanged);
    _missionsHub.removeListener(_onMissionsHubChanged);
    super.dispose();
  }
}
