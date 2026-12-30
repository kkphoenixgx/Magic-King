import 'package:flutter/material.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';

/// Dados imutáveis do resumo pós-partida (`07 - Fluxo MLBB · 03`).
class PostMatchSummary {
  final GameMode mode;
  final bool isVictory;
  final String headline;
  final String lpBadgeLabel;
  final String matchSubtitle;
  final int earnedCoins;
  final int earnedDimas;
  final String dimasBonusTag;
  final String divisionLabel;
  final String lpProgressLabel;
  final String lpDeltaLabel;
  final double lpProgress;
  final String xpProgressLabel;
  final String xpDeltaLabel;
  final double xpProgress;
  final int totalDamage;
  final int dubTriggers;
  final int cardsPlayed;
  final String mvpCardName;
  final String mvpCardSubtitle;
  final List<String> mvpElementAssetPaths;
  final BattleCardPeekData mvpPeekData;
  final String opponentName;
  final String opponentTag;
  final String opponentSubtitle;

  const PostMatchSummary({
    required this.mode,
    required this.isVictory,
    required this.headline,
    required this.lpBadgeLabel,
    required this.matchSubtitle,
    required this.earnedCoins,
    required this.earnedDimas,
    required this.dimasBonusTag,
    required this.divisionLabel,
    required this.lpProgressLabel,
    required this.lpDeltaLabel,
    required this.lpProgress,
    required this.xpProgressLabel,
    required this.xpDeltaLabel,
    required this.xpProgress,
    required this.totalDamage,
    required this.dubTriggers,
    required this.cardsPlayed,
    required this.mvpCardName,
    required this.mvpCardSubtitle,
    required this.mvpElementAssetPaths,
    required this.mvpPeekData,
    required this.opponentName,
    required this.opponentTag,
    required this.opponentSubtitle,
  });

  String get opponentInitial =>
      opponentName.isEmpty ? '?' : opponentName.substring(0, 1).toUpperCase();

  String get reportContextLabel =>
      '$opponentName $opponentTag · $matchSubtitle';

  /// Resumo canônico de vitória presente em `screen_postmatch_victory.png`.
  static const PostMatchSummary victorySample = PostMatchSummary(
    mode: GameMode.ranked,
    isVictory: true,
    headline: 'VITÓRIA!',
    lpBadgeLabel: '+32 LP',
    matchSubtitle: 'Ranked · Bullet · 9 Turnos · 04m 18s',
    earnedCoins: 120,
    earnedDimas: 15,
    dimasBonusTag: '1ª Vit.',
    divisionLabel: 'OURO II',
    lpProgressLabel: '1,452 / 1,600 LP',
    lpDeltaLabel: '+32 LP ↑',
    lpProgress: 0.90,
    xpProgressLabel: 'Nível 14 · 780 / 1,000 XP',
    xpDeltaLabel: '+180 XP',
    xpProgress: 0.78,
    totalDamage: 24,
    dubTriggers: 3,
    cardsPlayed: 11,
    mvpCardName: 'Fênix Solar',
    mvpCardSubtitle: '11 de dano · 2× ativação de Ciclo',
    mvpElementAssetPaths: [
      ElementAssets.fogo,
      ElementAssets.luz,
      ElementAssets.vento,
    ],
    mvpPeekData: BattleCardPeekData.fenixSolarSample,
    opponentName: 'Kaelen',
    opponentTag: '#1904',
    opponentSubtitle: 'Ouro I · Deck Chama Rubi',
  );
  /// Resumo canônico de derrota para cenários negativos de pós-partida.
  static const PostMatchSummary defeatSample = PostMatchSummary(
    mode: GameMode.ranked,
    isVictory: false,
    headline: 'DERROTA',
    lpBadgeLabel: '-18 LP',
    matchSubtitle: 'Ranked · Bullet · 8 Turnos · 03m 54s',
    earnedCoins: 45,
    earnedDimas: 0,
    dimasBonusTag: '',
    divisionLabel: 'OURO II',
    lpProgressLabel: '1,402 / 1,600 LP',
    lpDeltaLabel: '-18 LP ↓',
    lpProgress: 0.87,
    xpProgressLabel: 'Nível 14 · 670 / 1,000 XP',
    xpDeltaLabel: '+70 XP',
    xpProgress: 0.67,
    totalDamage: 16,
    dubTriggers: 1,
    cardsPlayed: 9,
    mvpCardName: 'Fênix Solar',
    mvpCardSubtitle: '8 de dano · 1× ativação de Ciclo',
    mvpElementAssetPaths: [
      ElementAssets.fogo,
      ElementAssets.luz,
      ElementAssets.vento,
    ],
    mvpPeekData: BattleCardPeekData.fenixSolarSample,
    opponentName: 'Kaelen',
    opponentTag: '#1904',
    opponentSubtitle: 'Ouro I · Deck Chama Rubi',
  );
}

/// Contrato explícito do service da tela Pós-Partida (`PostMatchScreen`).
abstract interface class IPostMatchService implements Listenable {
  PostMatchSummary get summary;
  bool get friendRequestSent;
  bool get rewardsCredited;
  String? get feedbackMessage;

  void claimMatchRewardsOnce();
  void sendOpponentFriendRequest();
  void notifyReplayUnavailable();
  void clearFeedback();
  void dispose();
}

/// Implementação Fase 1 do serviço de Pós-Partida.
class PostMatchService extends ChangeNotifier implements IPostMatchService {
  @override
  final PostMatchSummary summary;

  final IWalletService _wallet;
  bool _friendRequestSent = false;
  bool _rewardsCredited = false;
  String? _feedbackMessage;

  PostMatchService({
    this.summary = PostMatchSummary.victorySample,
    IWalletService? wallet,
  }) : _wallet = wallet ?? AppServices.instance.wallet;

  @override
  bool get friendRequestSent => _friendRequestSent;

  @override
  bool get rewardsCredited => _rewardsCredited;

  @override
  String? get feedbackMessage => _feedbackMessage;

  @override
  void claimMatchRewardsOnce() {
    if (_rewardsCredited) return;
    _rewardsCredited = true;
    if (summary.earnedCoins > 0) {
      _wallet.creditCoins(
        summary.earnedCoins,
        reason: 'Pós-Partida (${summary.headline})',
      );
    }
    if (summary.earnedDimas > 0) {
      _wallet.creditDiamonds(
        summary.earnedDimas,
        reason: 'Pós-Partida (${summary.headline})',
      );
    }
  }

  @override
  void sendOpponentFriendRequest() {
    if (_friendRequestSent) return;
    _friendRequestSent = true;
    _feedbackMessage =
        'Pedido de amizade enviado para ${summary.opponentName}!';
    notifyListeners();
  }

  @override
  void notifyReplayUnavailable() {
    _feedbackMessage = 'Deck ${summary.opponentSubtitle} inspecionado!';
    notifyListeners();
  }

  @override
  void clearFeedback() {
    if (_feedbackMessage == null) return;
    _feedbackMessage = null;
    notifyListeners();
  }
}
