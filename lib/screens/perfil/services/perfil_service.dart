import 'package:flutter/foundation.dart';

/// Identidade principal exibida no cartão de cabeçalho do Perfil.
class ProfileIdentity {
  final String name;
  final String idCode;
  final int level;
  final String eloLabel;
  final String bio;

  const ProfileIdentity({
    required this.name,
    required this.idCode,
    required this.level,
    required this.eloLabel,
    required this.bio,
  });

  ProfileIdentity copyWith({String? bio}) {
    return ProfileIdentity(
      name: name,
      idCode: idCode,
      level: level,
      eloLabel: eloLabel,
      bio: bio ?? this.bio,
    );
  }
}

/// Resumo do Main Deck exibido no perfil do duelista.
class ProfileMainDeck {
  final String name;
  final String archetype;
  final String formatTag;
  final String winRateLabel;
  final int cardCount;

  const ProfileMainDeck({
    required this.name,
    required this.archetype,
    required this.formatTag,
    required this.winRateLabel,
    required this.cardCount,
  });
}

/// Registro imutável de uma partida recente (`Last Plays`).
class ProfileMatchRecord {
  final String opponentName;
  final String modeSummary;
  final bool isVictory;
  final String deltaLabel;

  const ProfileMatchRecord({
    required this.opponentName,
    required this.modeSummary,
    required this.isVictory,
    required this.deltaLabel,
  });
}

/// Contrato explícito do service da tela de Perfil.
abstract interface class IProfileService implements Listenable {
  ProfileIdentity get identity;
  ProfileMainDeck get mainDeck;
  List<ProfileMatchRecord> get recentMatches;
  bool get idCopied;

  void updateBio(String newBio);
  void markIdCopied();
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IProfileService].
class PerfilService extends ChangeNotifier implements IProfileService {
  ProfileIdentity _identity;
  @override
  final ProfileMainDeck mainDeck;
  final List<ProfileMatchRecord> _recentMatches;
  bool _idCopied = false;

  PerfilService({
    ProfileIdentity? identity,
    ProfileMainDeck? mainDeck,
    List<ProfileMatchRecord>? recentMatches,
  })  : _identity = identity ?? _defaultIdentity,
        mainDeck = mainDeck ?? _defaultMainDeck,
        _recentMatches = List<ProfileMatchRecord>.unmodifiable(
          recentMatches ?? _defaultMatches,
        );

  static const ProfileIdentity _defaultIdentity = ProfileIdentity(
    name: 'Aethelgard',
    idCode: '#0482',
    level: 14,
    eloLabel: 'OURO II · 1,420 LP',
    bio: 'Mestre do Ciclo Temporal · Main Cajado Profecia desde a Temporada I!',
  );

  static const ProfileMainDeck _defaultMainDeck = ProfileMainDeck(
    name: 'Rei Temporal',
    archetype: 'Cajado Profecia',
    formatTag: '×12 Bullet',
    winRateLabel: '64% Vitórias',
    cardCount: 12,
  );

  static const List<ProfileMatchRecord> _defaultMatches = [
    ProfileMatchRecord(
      opponentName: 'vs Lyra_99',
      modeSummary: 'Ranked · Bullet',
      isVictory: true,
      deltaLabel: '+24 LP',
    ),
    ProfileMatchRecord(
      opponentName: 'vs VexMago',
      modeSummary: 'Classic · Rapid',
      isVictory: true,
      deltaLabel: '+120 XP',
    ),
    ProfileMatchRecord(
      opponentName: 'vs CronosBR',
      modeSummary: 'Ranked · Bullet',
      isVictory: false,
      deltaLabel: '-16 LP',
    ),
  ];

  @override
  ProfileIdentity get identity => _identity;

  @override
  List<ProfileMatchRecord> get recentMatches => _recentMatches;

  @override
  bool get idCopied => _idCopied;

  static const int maxBioLength = 90;

  @override
  void updateBio(String newBio) {
    final trimmed = newBio.trim();
    if (trimmed.isEmpty) return;
    final clamped = trimmed.length > maxBioLength
        ? trimmed.substring(0, maxBioLength)
        : trimmed;
    if (clamped == _identity.bio) return;
    _identity = _identity.copyWith(bio: clamped);
    notifyListeners();
  }

  @override
  void markIdCopied() {
    _idCopied = true;
    notifyListeners();
  }
}
