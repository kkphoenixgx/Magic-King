import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Dados imutáveis de um duelista exibido na Sala Pré-Partida (`Sala de Duelo`).
class PreMatchDuelistInfo {
  final String name;
  final String divisionLabel;
  final String tag;
  final bool isReady;
  final String deckName;
  final String deckArchetype;
  final int deckCardCount;
  final List<String> elementAssetPaths;
  final bool isLocalPlayer;

  const PreMatchDuelistInfo({
    required this.name,
    required this.divisionLabel,
    required this.tag,
    required this.isReady,
    required this.deckName,
    required this.deckArchetype,
    required this.deckCardCount,
    required this.elementAssetPaths,
    required this.isLocalPlayer,
  });

  String get avatarInitial =>
      name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  PreMatchDuelistInfo copyWith({
    bool? isReady,
    String? deckName,
    String? deckArchetype,
    int? deckCardCount,
    List<String>? elementAssetPaths,
  }) {
    return PreMatchDuelistInfo(
      name: name,
      divisionLabel: divisionLabel,
      tag: tag,
      isReady: isReady ?? this.isReady,
      deckName: deckName ?? this.deckName,
      deckArchetype: deckArchetype ?? this.deckArchetype,
      deckCardCount: deckCardCount ?? this.deckCardCount,
      elementAssetPaths: elementAssetPaths ?? this.elementAssetPaths,
      isLocalPlayer: isLocalPlayer,
    );
  }
}

/// Contrato explícito do service da Sala Pré-Partida (`PreMatchScreen`).
abstract interface class IPreMatchService implements Listenable {
  GameMode get mode;
  MatchFormat? get matchFormat;
  String get modeBadgeLabel;
  String get roomCode;
  bool get roomCodeCopied;
  PreMatchDuelistInfo get localDuelist;
  PreMatchDuelistInfo get opponentDuelist;
  List<HomeDeckSummary> get availableDecks;
  HomeDeckSummary get selectedDeck;
  int get remainingSeconds;
  ValueListenable<int> get remainingSecondsListenable;
  String get formattedTimer;
  List<String> get quickChatPresets;
  String get latestChatMessage;
  String get ctaSubtitle;

  void selectDeckById(String deckId);
  void toggleLocalReady();
  void sendQuickChat(String text);
  void copyRoomCode();
  void tickSecond();
  void dispose();
}

/// Implementação Fase 1 do serviço da Sala Pré-Partida (`07 - Fluxo MLBB · 02`).
///
/// Isola os ticks de 1 segundo em [remainingSecondsListenable] para atualizar
/// somente o cronômetro no `PreMatchVsEmblem` sem reconstruir a tela inteira.
class PreMatchService extends ChangeNotifier implements IPreMatchService {
  @override
  final GameMode mode;

  @override
  final MatchFormat? matchFormat;

  @override
  final String modeBadgeLabel;

  @override
  final String roomCode;

  @override
  final List<HomeDeckSummary> availableDecks;

  final ValueNotifier<int> _remainingSecondsNotifier;

  late int _selectedDeckIndex;
  late PreMatchDuelistInfo _localDuelist;
  late PreMatchDuelistInfo _opponentDuelist;
  bool _roomCodeCopied = false;
  String _latestChatMessage;
  Timer? _timer;

  PreMatchService({
    required this.mode,
    MatchFormat? matchFormat,
    String? modeBadgeLabel,
    this.roomCode = '#MK-7492',
    String opponentName = 'Kaelen',
    List<HomeDeckSummary>? decks,
    String? initialDeckId,
    int initialSeconds = 18,
    Duration tickDuration = const Duration(seconds: 1),
    bool autoStartTimer = true,
  })  : matchFormat = matchFormat ?? _defaultFormatForMode(mode),
        modeBadgeLabel = _sanitizeBadgeLabel(
          modeBadgeLabel ??
              _defaultBadgeForMode(
                mode,
                matchFormat ?? _defaultFormatForMode(mode),
              ),
        ),
        availableDecks = List.unmodifiable(
          (decks == null || decks.isEmpty) ? _defaultDecks : decks,
        ),
        _remainingSecondsNotifier = ValueNotifier<int>(initialSeconds),
        _latestChatMessage = '$opponentName: "Bora testar o deck novo de Fogo!"' {
    final idx = initialDeckId == null
        ? 0
        : availableDecks.indexWhere((d) => d.id == initialDeckId);
    _selectedDeckIndex = idx < 0 ? 0 : idx;
    final deck = availableDecks[_selectedDeckIndex];

    _localDuelist = PreMatchDuelistInfo(
      name: 'Aethelgard',
      divisionLabel: 'OURO II · 1,420 LP',
      tag: '#0482',
      isReady: true,
      deckName: deck.name,
      deckArchetype: deck.archetype,
      deckCardCount: deck.cardCount,
      elementAssetPaths: deck.elementAssetPaths,
      isLocalPlayer: true,
    );

    _opponentDuelist = PreMatchDuelistInfo(
      name: opponentName,
      divisionLabel: 'OURO I · 1,690 LP',
      tag: '#1904',
      isReady: false,
      deckName: 'Chama Rubi',
      deckArchetype: 'Espada Solar',
      deckCardCount: 12,
      elementAssetPaths: const [
        ElementAssets.fogo,
        ElementAssets.combate,
        ElementAssets.abismo,
      ],
      isLocalPlayer: false,
    );

    if (autoStartTimer && initialSeconds > 0) {
      _timer = Timer.periodic(tickDuration, (_) => tickSecond());
    }
  }

  static const List<HomeDeckSummary> _defaultDecks = [
    HomeDeckSummary(
      id: 'rei-temporal',
      name: 'Rei Temporal',
      archetype: 'Cajado Profecia',
      mode: GameMode.classic,
      format: MatchFormat.bullet,
      cardCount: 12,
      elementAssetPaths: [
        ElementAssets.tempo,
        ElementAssets.arcano,
        ElementAssets.magico,
      ],
    ),
    HomeDeckSummary(
      id: 'fenix-veloz',
      name: 'Fênix Veloz',
      archetype: 'Fogo / Tempo',
      mode: GameMode.ranked,
      format: MatchFormat.rapid,
      cardCount: 12,
      elementAssetPaths: [
        ElementAssets.fogo,
        ElementAssets.luz,
        ElementAssets.vento,
      ],
    ),
    HomeDeckSummary(
      id: 'rosas-de-ferro',
      name: 'Rosas de Ferro',
      archetype: 'Rapid · Controle',
      mode: GameMode.ranked,
      format: MatchFormat.rapid,
      cardCount: 20,
      elementAssetPaths: [
        ElementAssets.natureza,
        ElementAssets.combate,
        ElementAssets.defensivo,
      ],
    ),
  ];

  static MatchFormat? _defaultFormatForMode(GameMode mode) {
    return switch (mode) {
      GameMode.classic => MatchFormat.bullet,
      GameMode.ranked => MatchFormat.bullet,
      GameMode.custom => MatchFormat.custom,
      GameMode.story => null,
    };
  }

  static String _defaultBadgeForMode(GameMode mode, MatchFormat? format) {
    final formatTag = format?.ctaTag ?? 'BULLET';
    return switch (mode) {
      GameMode.classic => 'CLÁSSICO · $formatTag',
      GameMode.ranked => 'RANKED · $formatTag',
      GameMode.story => 'HISTÓRIA · CAPÍTULO II',
      GameMode.custom => 'CUSTOM · SALA PRIVADA',
    };
  }

  static String _sanitizeBadgeLabel(String raw) {
    return raw.replaceAll('♥', '').trim();
  }

  /// Formata uma contagem de segundos no padrão `00:SS`.
  static String formatSeconds(int seconds) =>
      '00:${seconds.clamp(0, 99).toString().padLeft(2, '0')}';

  @override
  bool get roomCodeCopied => _roomCodeCopied;

  @override
  PreMatchDuelistInfo get localDuelist => _localDuelist;

  @override
  PreMatchDuelistInfo get opponentDuelist => _opponentDuelist;

  @override
  HomeDeckSummary get selectedDeck => availableDecks[_selectedDeckIndex];

  @override
  int get remainingSeconds => _remainingSecondsNotifier.value;

  @override
  ValueListenable<int> get remainingSecondsListenable =>
      _remainingSecondsNotifier;

  @override
  String get formattedTimer => formatSeconds(_remainingSecondsNotifier.value);

  @override
  List<String> get quickChatPresets => const [
        'Boa sorte!',
        'Pronto!',
        'Só um seg...',
      ];

  @override
  String get latestChatMessage => _latestChatMessage;

  @override
  String get ctaSubtitle => _opponentDuelist.isReady
      ? 'TODOS PRONTOS!'
      : 'AGUARDANDO ${_opponentDuelist.name.toUpperCase()}...';

  @override
  void selectDeckById(String deckId) {
    final index = availableDecks.indexWhere((d) => d.id == deckId);
    if (index == -1 || index == _selectedDeckIndex) return;
    _selectedDeckIndex = index;
    final deck = availableDecks[index];
    _localDuelist = _localDuelist.copyWith(
      deckName: deck.name,
      deckArchetype: deck.archetype,
      deckCardCount: deck.cardCount,
      elementAssetPaths: deck.elementAssetPaths,
    );
    notifyListeners();
  }

  @override
  void toggleLocalReady() {
    _localDuelist = _localDuelist.copyWith(isReady: !_localDuelist.isReady);
    notifyListeners();
  }

  @override
  void sendQuickChat(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    _latestChatMessage = 'Aethelgard: "$cleaned"';
    if (cleaned.toLowerCase().contains('pronto')) {
      _opponentDuelist = _opponentDuelist.copyWith(isReady: true);
    }
    notifyListeners();
  }

  @override
  void copyRoomCode() {
    _roomCodeCopied = true;
    notifyListeners();
  }

  @override
  void tickSecond() {
    final current = _remainingSecondsNotifier.value;
    if (current <= 0) {
      _timer?.cancel();
      return;
    }

    final next = current - 1;
    _remainingSecondsNotifier.value = next;
    if (next == 0) {
      _timer?.cancel();
    }

    // Só notifica a tela inteira quando o estado do duelista oponente muda.
    if (next <= 14 && !_opponentDuelist.isReady) {
      _opponentDuelist = _opponentDuelist.copyWith(isReady: true);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remainingSecondsNotifier.dispose();
    super.dispose();
  }
}
