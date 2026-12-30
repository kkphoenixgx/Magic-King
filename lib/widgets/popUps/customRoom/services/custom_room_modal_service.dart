import 'package:flutter/foundation.dart';

/// Configuração imutável de uma Sala Customizada pronta para iniciar.
class CustomRoomConfig {
  final String roomCode;
  final int deckSize;
  final int turnSeconds;
  final String? invitedPlayerName;

  const CustomRoomConfig({
    required this.roomCode,
    required this.deckSize,
    required this.turnSeconds,
    this.invitedPlayerName,
  });
}

/// Contrato explícito do service do modal `CustomRoomModal`.
abstract interface class ICustomRoomModalService implements Listenable {
  String get roomCode;
  String get hostName;
  String? get invitedPlayerName;
  int get deckSize;
  int get turnSeconds;
  List<int> get availableDeckSizes;
  List<int> get availableTurnTimers;
  bool get codeCopied;

  void setDeckSize(int size);
  void setTurnSeconds(int seconds);
  void setInvitedPlayer(String? playerName);
  void markCodeCopied();
  CustomRoomConfig buildConfig();
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [ICustomRoomModalService].
class CustomRoomModalService extends ChangeNotifier
    implements ICustomRoomModalService {
  @override
  final String roomCode;
  @override
  final String hostName;

  int _deckSize;
  int _turnSeconds;
  String? _invitedPlayerName;
  bool _codeCopied = false;

  CustomRoomModalService({
    this.roomCode = 'MK-8492',
    this.hostName = 'Aethelgard',
    int initialDeckSize = 25,
    int initialTurnSeconds = 45,
    String? initialInvitedPlayer,
  })  : _deckSize = initialDeckSize,
        _turnSeconds = initialTurnSeconds,
        _invitedPlayerName = initialInvitedPlayer;

  @override
  String? get invitedPlayerName => _invitedPlayerName;

  @override
  int get deckSize => _deckSize;

  @override
  int get turnSeconds => _turnSeconds;

  @override
  List<int> get availableDeckSizes => const [12, 20, 25, 40];

  @override
  List<int> get availableTurnTimers => const [30, 45, 60, 90];

  @override
  bool get codeCopied => _codeCopied;

  @override
  void setDeckSize(int size) {
    if (!availableDeckSizes.contains(size) || _deckSize == size) return;
    _deckSize = size;
    notifyListeners();
  }

  @override
  void setTurnSeconds(int seconds) {
    if (!availableTurnTimers.contains(seconds) || _turnSeconds == seconds) {
      return;
    }
    _turnSeconds = seconds;
    notifyListeners();
  }

  @override
  void setInvitedPlayer(String? playerName) {
    if (_invitedPlayerName == playerName) return;
    _invitedPlayerName = playerName;
    notifyListeners();
  }

  @override
  void markCodeCopied() {
    _codeCopied = true;
    notifyListeners();
  }

  @override
  CustomRoomConfig buildConfig() {
    return CustomRoomConfig(
      roomCode: roomCode,
      deckSize: _deckSize,
      turnSeconds: _turnSeconds,
      invitedPlayerName: _invitedPlayerName,
    );
  }
}
