import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Abas laterais do Hub de Missões & Conquistas (`07 - Fluxo MLBB · 04`).
enum MissionsHubTab {
  diarias(label: 'Diárias', icon: AppIcons.sun),
  semanais(label: 'Semanais', icon: AppIcons.calendar),
  conquistas(label: 'Conquistas', icon: AppIcons.achievements),
  temporada(label: 'Temporada I', icon: AppIcons.crown);

  final String label;
  final IconData icon;

  const MissionsHubTab({
    required this.label,
    required this.icon,
  });
}

/// Destino retornado no `Navigator.pop` ao tocar em `Ir Jogar` (evita ciclo).
enum MissionJumpTarget {
  classic,
  ranked,
  story,
  deckComposer,
}

/// Marco de pontuação da `Trilha Diária do Reino` (`20`, `50`, `70`, `100`).
class MissionMilestone {
  final int threshold;
  final int rewardCoins;
  final int rewardDimas;
  final bool isClaimed;

  const MissionMilestone({
    required this.threshold,
    this.rewardCoins = 0,
    this.rewardDimas = 0,
    this.isClaimed = false,
  });

  bool get isDimasMilestone => rewardDimas > 0;

  MissionMilestone copyWith({bool? isClaimed}) {
    return MissionMilestone(
      threshold: threshold,
      rewardCoins: rewardCoins,
      rewardDimas: rewardDimas,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}

/// Missão individual exibida no Hub de Missões.
class MissionEntry {
  final String id;
  final String title;
  final int currentProgress;
  final int targetProgress;
  final int trailPoints;
  final int rewardAmount;
  final bool isDimasReward;
  final String primaryElementAsset;
  final String secondaryElementAsset;
  final Color progressColor;
  final MissionsHubTab tab;
  final MissionJumpTarget jumpTarget;
  final bool isClaimed;

  const MissionEntry({
    required this.id,
    required this.title,
    required this.currentProgress,
    required this.targetProgress,
    required this.trailPoints,
    required this.rewardAmount,
    required this.isDimasReward,
    required this.primaryElementAsset,
    required this.secondaryElementAsset,
    required this.progressColor,
    required this.tab,
    required this.jumpTarget,
    this.isClaimed = false,
  });

  bool get isCompleted => currentProgress >= targetProgress;
  bool get isClaimable => isCompleted && !isClaimed;
  double get progressRatio =>
      targetProgress <= 0 ? 1.0 : (currentProgress / targetProgress).clamp(0.0, 1.0);

  String get completedSubtitle =>
      'Concluída · $currentProgress / $targetProgress · +$trailPoints pts na Trilha';

  MissionEntry copyWith({bool? isClaimed}) {
    return MissionEntry(
      id: id,
      title: title,
      currentProgress: currentProgress,
      targetProgress: targetProgress,
      trailPoints: trailPoints,
      rewardAmount: rewardAmount,
      isDimasReward: isDimasReward,
      primaryElementAsset: primaryElementAsset,
      secondaryElementAsset: secondaryElementAsset,
      progressColor: progressColor,
      tab: tab,
      jumpTarget: jumpTarget,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}

/// Contrato explícito do service do Hub de Missões & Conquistas.
abstract interface class IMissionsHubService implements Listenable {
  MissionsHubTab get activeTab;
  int get dailyPoints;
  int get maxDailyPoints;
  int get dimasBalance;
  int get coinsBalance;
  String get dailyResetLabel;
  List<MissionMilestone> get milestones;
  List<MissionEntry> get visibleMissions;
  int get claimableDailyBadgeCount;
  int get claimableMissionsCount;
  int get claimableMilestonesCount;
  int get totalClaimableCount;
  int get totalClaimableAcrossAllTabs;
  String? get lastFeedback;

  String formatNumber(int value);
  bool isMilestoneClaimable(MissionMilestone milestone);

  void selectTab(MissionsHubTab tab);
  bool claimMission(String missionId);
  bool claimMilestone(int threshold);
  int claimAllAvailable();
  void dispose();
}

/// Implementação Fase 1 do serviço do Hub de Missões (`07 - Fluxo MLBB · 04`),
/// conectada à carteira compartilhada ([IWalletService]).
class MissionsHubService extends ChangeNotifier implements IMissionsHubService {
  final IWalletService _wallet;
  MissionsHubTab _activeTab;
  int _dailyPoints = 70;
  String? _lastFeedback;
  bool _isMutatingWallet = false;
  late final List<MissionMilestone> _milestones;
  late final List<MissionEntry> _missions;

  MissionsHubService({
    MissionsHubTab initialTab = MissionsHubTab.diarias,
    IWalletService? wallet,
  })  : _activeTab = initialTab,
        _wallet = wallet ?? AppServices.instance.wallet {
    _milestones = List<MissionMilestone>.of(_buildInitialMilestones());
    _missions = List<MissionEntry>.of(_buildInitialMissions());
    _wallet.addListener(_onWalletChanged);
  }

  void _onWalletChanged() {
    if (_isMutatingWallet) return;
    notifyListeners();
  }

  @override
  MissionsHubTab get activeTab => _activeTab;

  @override
  int get dailyPoints => _dailyPoints;

  @override
  int get maxDailyPoints => 100;

  @override
  int get dimasBalance => _wallet.diamonds;

  @override
  int get coinsBalance => _wallet.coins;

  @override
  String get dailyResetLabel => '08h 14m';

  @override
  List<MissionMilestone> get milestones => List.unmodifiable(_milestones);

  @override
  List<MissionEntry> get visibleMissions => List.unmodifiable(
        _missions.where((m) => m.tab == _activeTab),
      );

  int get _claimableDailyMilestonesCount =>
      _milestones.where(isMilestoneClaimable).length;

  @override
  int get claimableMissionsCount =>
      _missions.where((m) => m.tab == _activeTab && m.isClaimable).length;

  @override
  int get claimableMilestonesCount => _activeTab == MissionsHubTab.diarias
      ? _claimableDailyMilestonesCount
      : 0;

  @override
  int get totalClaimableCount =>
      claimableMissionsCount + claimableMilestonesCount;

  @override
  int get totalClaimableAcrossAllTabs =>
      _missions.where((m) => m.isClaimable).length +
      _claimableDailyMilestonesCount;

  @override
  int get claimableDailyBadgeCount =>
      _missions
          .where((m) => m.tab == MissionsHubTab.diarias && m.isClaimable)
          .length +
      _claimableDailyMilestonesCount;

  @override
  String? get lastFeedback => _lastFeedback;

  @override
  bool isMilestoneClaimable(MissionMilestone milestone) {
    return !milestone.isClaimed && _dailyPoints >= milestone.threshold;
  }

  @override
  String formatNumber(int value) {
    final isNegative = value < 0;
    final raw = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final remaining = raw.length - i;
      buffer.write(raw[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return isNegative ? '-$buffer' : buffer.toString();
  }

  @override
  void selectTab(MissionsHubTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  @override
  bool claimMission(String missionId) {
    final idx = _missions.indexWhere((m) => m.id == missionId);
    if (idx == -1 || !_missions[idx].isClaimable) return false;

    final mission = _missions[idx];
    _missions[idx] = mission.copyWith(isClaimed: true);
    _isMutatingWallet = true;
    try {
      if (mission.isDimasReward) {
        _wallet.creditDiamonds(
          mission.rewardAmount,
          reason: 'Missão: ${mission.title}',
        );
      } else {
        _wallet.creditCoins(
          mission.rewardAmount,
          reason: 'Missão: ${mission.title}',
        );
      }
    } finally {
      _isMutatingWallet = false;
    }
    if (mission.tab == MissionsHubTab.diarias) {
      _dailyPoints =
          (_dailyPoints + mission.trailPoints).clamp(0, maxDailyPoints);
    }
    _lastFeedback =
        'Resgatado +${mission.rewardAmount} ${mission.isDimasReward ? "Dimas" : "Moedas"}!';
    notifyListeners();
    return true;
  }

  @override
  bool claimMilestone(int threshold) {
    final idx = _milestones.indexWhere((m) => m.threshold == threshold);
    if (idx == -1 || !isMilestoneClaimable(_milestones[idx])) return false;

    final milestone = _milestones[idx];
    _milestones[idx] = milestone.copyWith(isClaimed: true);
    _isMutatingWallet = true;
    try {
      if (milestone.rewardCoins > 0) {
        _wallet.creditCoins(
          milestone.rewardCoins,
          reason: 'Marco da Trilha ($threshold pts)',
        );
      }
      if (milestone.rewardDimas > 0) {
        _wallet.creditDiamonds(
          milestone.rewardDimas,
          reason: 'Marco da Trilha ($threshold pts)',
        );
      }
    } finally {
      _isMutatingWallet = false;
    }
    _lastFeedback = 'Marco $threshold pts resgatado!';
    notifyListeners();
    return true;
  }

  @override
  int claimAllAvailable() {
    var claimedCount = 0;
    var totalCoins = 0;
    var totalDimas = 0;

    for (var i = 0; i < _missions.length; i++) {
      final m = _missions[i];
      if (m.tab == _activeTab && m.isClaimable) {
        _missions[i] = m.copyWith(isClaimed: true);
        if (m.isDimasReward) {
          totalDimas += m.rewardAmount;
        } else {
          totalCoins += m.rewardAmount;
        }
        if (m.tab == MissionsHubTab.diarias) {
          _dailyPoints =
              (_dailyPoints + m.trailPoints).clamp(0, maxDailyPoints);
        }
        claimedCount++;
      }
    }

    if (_activeTab == MissionsHubTab.diarias) {
      for (var i = 0; i < _milestones.length; i++) {
        final ms = _milestones[i];
        if (isMilestoneClaimable(ms)) {
          _milestones[i] = ms.copyWith(isClaimed: true);
          totalCoins += ms.rewardCoins;
          totalDimas += ms.rewardDimas;
          claimedCount++;
        }
      }
    }

    if (claimedCount > 0) {
      _isMutatingWallet = true;
      try {
        if (totalCoins > 0) {
          _wallet.creditCoins(
            totalCoins,
            reason: 'Resgate de Missões & Marcos ($claimedCount)',
          );
        }
        if (totalDimas > 0) {
          _wallet.creditDiamonds(
            totalDimas,
            reason: 'Resgate de Missões & Marcos ($claimedCount)',
          );
        }
      } finally {
        _isMutatingWallet = false;
      }
      _lastFeedback = '$claimedCount recompensas resgatadas!';
      notifyListeners();
    }
    return claimedCount;
  }

  @override
  void dispose() {
    _wallet.removeListener(_onWalletChanged);
    super.dispose();
  }

  static List<MissionMilestone> _buildInitialMilestones() {
    return const [
      MissionMilestone(threshold: 20, rewardCoins: 80, isClaimed: true),
      MissionMilestone(threshold: 50, rewardCoins: 150, isClaimed: true),
      MissionMilestone(threshold: 70, rewardCoins: 200, isClaimed: false),
      MissionMilestone(threshold: 100, rewardDimas: 35, isClaimed: false),
    ];
  }

  static List<MissionEntry> _buildInitialMissions() {
    return const [
      //? 4 Missões Diárias fiéis a screen_missions_hub.png
      MissionEntry(
        id: 'daily_fogo_luz',
        title: 'Vença 2 duelos usando cartas de Fogo ou Luz',
        currentProgress: 2,
        targetProgress: 2,
        trailPoints: 30,
        rewardAmount: 150,
        isDimasReward: false,
        primaryElementAsset: ElementAssets.fogo,
        secondaryElementAsset: ElementAssets.luz,
        progressColor: Color(0xFF33E8B2),
        tab: MissionsHubTab.diarias,
        jumpTarget: MissionJumpTarget.classic,
      ),
      MissionEntry(
        id: 'daily_dub_ciclo',
        title: 'Ative 3 efeitos de DUB no Ciclo Temporal',
        currentProgress: 3,
        targetProgress: 3,
        trailPoints: 20,
        rewardAmount: 25,
        isDimasReward: true,
        primaryElementAsset: ElementAssets.tempo,
        secondaryElementAsset: ElementAssets.agua,
        progressColor: Color(0xFF33E8B2),
        tab: MissionsHubTab.diarias,
        jumpTarget: MissionJumpTarget.ranked,
      ),
      MissionEntry(
        id: 'daily_arcano_tempo',
        title: 'Jogue 5 cartas dos elementos Arcano ou Tempo',
        currentProgress: 3,
        targetProgress: 5,
        trailPoints: 20,
        rewardAmount: 100,
        isDimasReward: false,
        primaryElementAsset: ElementAssets.arcano,
        secondaryElementAsset: ElementAssets.magico,
        progressColor: Color(0xFFDF9EFF),
        tab: MissionsHubTab.diarias,
        jumpTarget: MissionJumpTarget.classic,
      ),
      MissionEntry(
        id: 'daily_defesa_cura',
        title: 'Defenda 15 de dano com cartas Defensivas ou Cura',
        currentProgress: 12,
        targetProgress: 15,
        trailPoints: 20,
        rewardAmount: 120,
        isDimasReward: false,
        primaryElementAsset: ElementAssets.defensivo,
        secondaryElementAsset: ElementAssets.cura,
        progressColor: Color(0xFF54C2FF),
        tab: MissionsHubTab.diarias,
        jumpTarget: MissionJumpTarget.classic,
      ),

      //? Missões Semanais
      MissionEntry(
        id: 'weekly_ranked_5',
        title: 'Conquiste 5 vitórias na Arena Ranqueada',
        currentProgress: 5,
        targetProgress: 5,
        trailPoints: 25,
        rewardAmount: 400,
        isDimasReward: false,
        primaryElementAsset: ElementAssets.combate,
        secondaryElementAsset: ElementAssets.fogo,
        progressColor: Color(0xFF33E8B2),
        tab: MissionsHubTab.semanais,
        jumpTarget: MissionJumpTarget.ranked,
      ),
      MissionEntry(
        id: 'weekly_deck_edit',
        title: 'Monte ou atualize 2 decks no Deck Composer',
        currentProgress: 1,
        targetProgress: 2,
        trailPoints: 15,
        rewardAmount: 40,
        isDimasReward: true,
        primaryElementAsset: ElementAssets.magico,
        secondaryElementAsset: ElementAssets.arcano,
        progressColor: Color(0xFFDF9EFF),
        tab: MissionsHubTab.semanais,
        jumpTarget: MissionJumpTarget.deckComposer,
      ),

      //? Missões da Temporada I
      MissionEntry(
        id: 'season_ouro_i',
        title: 'Alcance a divisão Ouro I na Temporada I',
        currentProgress: 1420,
        targetProgress: 1600,
        trailPoints: 30,
        rewardAmount: 120,
        isDimasReward: true,
        primaryElementAsset: ElementAssets.primordial,
        secondaryElementAsset: ElementAssets.tempo,
        progressColor: Color(0xFFFFE169),
        tab: MissionsHubTab.temporada,
        jumpTarget: MissionJumpTarget.ranked,
      ),
    ];
  }
}
