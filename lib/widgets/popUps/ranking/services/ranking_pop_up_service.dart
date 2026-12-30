import 'package:flutter/foundation.dart';

/// Entrada imutável do leaderboard global da temporada.
class RankingEntry {
  final int position;
  final String playerName;
  final String divisionLabel;
  final String lpLabel;
  final bool isCurrentPlayer;

  const RankingEntry({
    required this.position,
    required this.playerName,
    required this.divisionLabel,
    required this.lpLabel,
    this.isCurrentPlayer = false,
  });
}

/// Contrato explícito do service do pop-up `RankingPopUp`.
abstract interface class IRankingPopUpService implements Listenable {
  String get seasonTitle;
  List<RankingEntry> get topEntries;
  RankingEntry get selfEntry;

  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IRankingPopUpService].
class RankingPopUpService extends ChangeNotifier
    implements IRankingPopUpService {
  @override
  final String seasonTitle;
  final List<RankingEntry> _topEntries;
  @override
  final RankingEntry selfEntry;

  RankingPopUpService({
    this.seasonTitle = 'RANKING GLOBAL',
    List<RankingEntry>? topEntries,
    RankingEntry? selfEntry,
  })  : _topEntries = List<RankingEntry>.unmodifiable(
          topEntries ?? _defaultTopEntries,
        ),
        selfEntry = selfEntry ?? _defaultSelfEntry;

  static const List<RankingEntry> _defaultTopEntries = [
    RankingEntry(
      position: 1,
      playerName: 'ReiSolaris',
      divisionLabel: 'Mestre',
      lpLabel: '2,840 LP',
    ),
    RankingEntry(
      position: 2,
      playerName: 'AstralVex',
      divisionLabel: 'Diamante I',
      lpLabel: '2,690 LP',
    ),
    RankingEntry(
      position: 3,
      playerName: 'CronosBR',
      divisionLabel: 'Diamante II',
      lpLabel: '2,510 LP',
    ),
    RankingEntry(
      position: 4,
      playerName: 'Lyra_Estrelar',
      divisionLabel: 'Platina I',
      lpLabel: '2,380 LP',
    ),
    RankingEntry(
      position: 5,
      playerName: 'FênixReal',
      divisionLabel: 'Platina II',
      lpLabel: '2,295 LP',
    ),
  ];

  static const RankingEntry _defaultSelfEntry = RankingEntry(
    position: 148,
    playerName: 'Aethelgard (Você)',
    divisionLabel: 'Ouro II',
    lpLabel: '1,420 LP',
    isCurrentPlayer: true,
  );

  @override
  List<RankingEntry> get topEntries => _topEntries;
}
