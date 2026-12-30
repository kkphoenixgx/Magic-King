import 'dart:async';

import 'package:flutter/material.dart';
import 'package:magic_king/core/game_mode.dart';

/// Resultado final do modal de confirmação de partida encontrada.
enum MatchFoundOutcome {
  pending,
  accepted,
  declined,
  timedOut,
}

/// Contrato explícito do service do modal `PARTIDA ENCONTRADA!`.
abstract interface class IMatchFoundService implements Listenable {
  GameMode get mode;
  String get modeBadgeLabel;
  int get totalSeconds;
  int get remainingSeconds;
  double get progress;
  bool get localAccepted;
  bool get opponentAccepted;
  MatchFoundOutcome get outcome;

  void accept();
  void decline();
  void tickSecond();
  void dispose();
}

/// Implementação Fase 1 do service de Matchmaking (timer circular 12s MLBB).
class MatchFoundService extends ChangeNotifier implements IMatchFoundService {
  @override
  final GameMode mode;

  @override
  final String modeBadgeLabel;

  @override
  final int totalSeconds;

  final Duration tickDuration;

  late int _remainingSeconds;
  bool _localAccepted = true;
  bool _opponentAccepted = false;
  MatchFoundOutcome _outcome = MatchFoundOutcome.pending;
  Timer? _timer;

  MatchFoundService({
    required this.mode,
    required this.modeBadgeLabel,
    this.totalSeconds = 12,
    this.tickDuration = const Duration(seconds: 1),
    bool autoStartTimer = true,
  }) : _remainingSeconds = totalSeconds {
    if (autoStartTimer && totalSeconds > 0) {
      _timer = Timer.periodic(tickDuration, (_) => tickSecond());
    }
  }

  @override
  int get remainingSeconds => _remainingSeconds;

  @override
  double get progress =>
      totalSeconds <= 0 ? 0.0 : (_remainingSeconds / totalSeconds).clamp(0.0, 1.0);

  @override
  bool get localAccepted => _localAccepted;

  @override
  bool get opponentAccepted => _opponentAccepted;

  @override
  MatchFoundOutcome get outcome => _outcome;

  @override
  void accept() {
    if (_outcome != MatchFoundOutcome.pending) return;
    _localAccepted = true;
    _opponentAccepted = true;
    _outcome = MatchFoundOutcome.accepted;
    _timer?.cancel();
    notifyListeners();
  }

  @override
  void decline() {
    if (_outcome != MatchFoundOutcome.pending) return;
    _outcome = MatchFoundOutcome.declined;
    _timer?.cancel();
    notifyListeners();
  }

  @override
  void tickSecond() {
    if (_outcome != MatchFoundOutcome.pending) return;
    if (_remainingSeconds <= 1) {
      _remainingSeconds = 0;
      _outcome = MatchFoundOutcome.timedOut;
      _timer?.cancel();
      notifyListeners();
      return;
    }
    _remainingSeconds--;
    //? Na Fase 1, o oponente confirma naturalmente após 3 segundos
    if (totalSeconds - _remainingSeconds >= 3) {
      _opponentAccepted = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
