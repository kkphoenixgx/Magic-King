import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/services/wallet_service.dart';

/// Estado de progresso/resgate de uma conquista.
enum AchievementStatus { inProgress, claimable, claimed }

/// Modelo imutável de uma conquista exibida na grade de Conquistas.
class AchievementItem {
  final String id;
  final String title;
  final String rewardLabel;
  final String claimButtonLabel;
  final String description;
  final IconData icon;
  final int currentProgress;
  final int targetProgress;
  final AchievementStatus status;
  final int rewardCoins;
  final int rewardDimas;

  const AchievementItem({
    required this.id,
    required this.title,
    required this.rewardLabel,
    required this.claimButtonLabel,
    required this.description,
    required this.icon,
    required this.currentProgress,
    required this.targetProgress,
    required this.status,
    this.rewardCoins = 0,
    this.rewardDimas = 0,
  });

  double get progressRatio =>
      targetProgress <= 0 ? 0.0 : (currentProgress / targetProgress).clamp(0.0, 1.0);

  String get progressText => '$currentProgress/$targetProgress';

  AchievementItem copyWith({AchievementStatus? status}) {
    return AchievementItem(
      id: id,
      title: title,
      rewardLabel: rewardLabel,
      claimButtonLabel: claimButtonLabel,
      description: description,
      icon: icon,
      currentProgress: currentProgress,
      targetProgress: targetProgress,
      status: status ?? this.status,
      rewardCoins: rewardCoins,
      rewardDimas: rewardDimas,
    );
  }
}

/// Contrato explícito do service da tela de Conquistas.
abstract interface class IAchievementsService implements Listenable {
  int get completedCount;
  int get totalCount;
  double get globalProgress;
  List<AchievementItem> get items;
  String? get lastClaimedMessage;

  bool claimAchievement(String achievementId);
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IAchievementsService],
/// integrada à carteira compartilhada ([IWalletService]).
class AchievementsService extends ChangeNotifier
    implements IAchievementsService {
  final IWalletService _wallet;
  final List<AchievementItem> _items;
  int _completedCount;
  @override
  final int totalCount;
  String? _lastClaimedMessage;

  AchievementsService({
    IWalletService? wallet,
    List<AchievementItem>? items,
    int initialCompletedCount = 18,
    this.totalCount = 40,
  })  : _wallet = wallet ?? AppServices.instance.wallet,
        _items = List<AchievementItem>.of(items ?? _defaultItems),
        _completedCount = initialCompletedCount;

  static const List<AchievementItem> _defaultItems = [
    AchievementItem(
      id: 'first-duel',
      title: 'Primeiro Duelo',
      rewardLabel: 'Prêmio: +150',
      claimButtonLabel: 'RESGATAR +150',
      description: 'Vença sua primeira partida no modo Clássico.',
      icon: AppIcons.classic,
      currentProgress: 1,
      targetProgress: 1,
      status: AchievementStatus.claimable,
      rewardCoins: 150,
    ),
    AchievementItem(
      id: 'dub-master',
      title: 'Mestre do DUB',
      rewardLabel: 'Prêmio: +250',
      claimButtonLabel: 'RESGATAR +250',
      description: 'Use a habilidade DUB 25 vezes em partidas.',
      icon: AppIcons.fastForward,
      currentProgress: 19,
      targetProgress: 25,
      status: AchievementStatus.inProgress,
      rewardCoins: 250,
    ),
    AchievementItem(
      id: 'power-1vb',
      title: 'Poder 1VB',
      rewardLabel: 'Prêmio: +40 💎',
      claimButtonLabel: 'RESGATAR +40 💎',
      description: 'Ative 10 cartas Uma Vez por Batalha.',
      icon: AppIcons.sparkles,
      currentProgress: 10,
      targetProgress: 10,
      status: AchievementStatus.claimable,
      rewardDimas: 40,
    ),
    AchievementItem(
      id: 'royal-collector',
      title: 'Colecionador Real',
      rewardLabel: 'Prêmio: +400',
      claimButtonLabel: 'RESGATAR +400',
      description: 'Desbloqueie 50 cartas diferentes no acervo.',
      icon: AppIcons.layers,
      currentProgress: 32,
      targetProgress: 50,
      status: AchievementStatus.inProgress,
      rewardCoins: 400,
    ),
    AchievementItem(
      id: 'gold-climb',
      title: 'Subida de Ouro',
      rewardLabel: 'Prêmio: Skin',
      claimButtonLabel: 'RESGATAR SKIN',
      description: 'Alcance a divisão Ouro na Arena Ranqueada.',
      icon: AppIcons.ranked,
      currentProgress: 1,
      targetProgress: 1,
      status: AchievementStatus.claimed,
    ),
    AchievementItem(
      id: 'unbeaten-5',
      title: 'Invicto (5x)',
      rewardLabel: 'Prêmio: +60 💎',
      claimButtonLabel: 'RESGATAR +60 💎',
      description: 'Vença 5 duelos seguidos sem perder.',
      icon: AppIcons.flame,
      currentProgress: 3,
      targetProgress: 5,
      status: AchievementStatus.inProgress,
      rewardDimas: 60,
    ),
  ];

  @override
  int get completedCount => _completedCount;

  @override
  double get globalProgress =>
      totalCount <= 0 ? 0.0 : (_completedCount / totalCount).clamp(0.0, 1.0);

  @override
  List<AchievementItem> get items => List.unmodifiable(_items);

  @override
  String? get lastClaimedMessage => _lastClaimedMessage;

  @override
  bool claimAchievement(String achievementId) {
    final index = _items.indexWhere((item) => item.id == achievementId);
    if (index == -1) return false;
    final target = _items[index];
    if (target.status != AchievementStatus.claimable) return false;

    _items[index] = target.copyWith(status: AchievementStatus.claimed);
    _completedCount = (_completedCount + 1).clamp(0, totalCount);
    if (target.rewardCoins > 0) {
      _wallet.creditCoins(
        target.rewardCoins,
        reason: 'Conquista: ${target.title}',
      );
    }
    if (target.rewardDimas > 0) {
      _wallet.creditDiamonds(
        target.rewardDimas,
        reason: 'Conquista: ${target.title}',
      );
    }
    _lastClaimedMessage =
        'Recompensa de "${target.title}" resgatada (${target.rewardLabel})!';
    notifyListeners();
    return true;
  }
}
