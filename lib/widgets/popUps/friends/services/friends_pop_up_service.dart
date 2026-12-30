import 'package:flutter/material.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Abas disponíveis no sistema social de Amigos (Pop-up e Drawer retrátil).
enum FriendsTab { friends, requests, recent }

/// Estado de atividade granular do amigo para definir o CTA social (`Convidar`,
/// `Assistir`, `Entrar`).
enum FriendActivityKind {
  lobby,
  deckBuilding,
  inDuel,
  customRoom,
  offline,
}

/// Representação imutável de um amigo na lista social.
class FriendEntry {
  final String id;
  final String name;
  final String tag;
  final String statusLine;
  final bool isOnline;
  final String divisionLabel;
  final Color avatarAccent;
  final String elementAssetPath;
  final FriendActivityKind activityKind;

  const FriendEntry({
    required this.id,
    required this.name,
    required this.tag,
    required this.statusLine,
    required this.isOnline,
    this.divisionLabel = 'Ouro I',
    this.avatarAccent = const Color(0xFF33E8B2),
    this.elementAssetPath = ElementAssets.fogo,
    this.activityKind = FriendActivityKind.lobby,
  });

  String get avatarInitial =>
      name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  String get actionLabel => switch (activityKind) {
        FriendActivityKind.lobby => 'Convidar',
        FriendActivityKind.deckBuilding => 'Convidar',
        FriendActivityKind.inDuel => 'Assistir',
        FriendActivityKind.customRoom => 'Entrar',
        FriendActivityKind.offline => 'Offline',
      };
}

/// Representação imutável de um pedido de amizade pendente.
class FriendRequestEntry {
  final String id;
  final String name;
  final String tag;
  final String divisionLabel;

  const FriendRequestEntry({
    required this.id,
    required this.name,
    required this.tag,
    required this.divisionLabel,
  });
}

/// Contrato explícito do service do pop-up de Amigos.
abstract interface class IFriendsPopUpService implements Listenable {
  FriendsTab get activeTab;
  String get searchQuery;
  List<FriendEntry> get visibleFriends;
  List<FriendEntry> get recentDuelists;
  List<FriendRequestEntry> get pendingRequests;
  int get onlineCount;
  int get pendingCount;
  String get ownPlayerCode;
  bool get ownCodeCopied;
  String? get feedbackMessage;

  void selectTab(FriendsTab tab);
  void updateSearchQuery(String query);
  bool sendFriendRequest(String codeOrName);
  void acceptRequest(String requestId);
  void declineRequest(String requestId);
  void copyOwnCode();
  void clearFeedback();
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IFriendsPopUpService].
class FriendsPopUpService extends ChangeNotifier
    implements IFriendsPopUpService {
  final List<FriendEntry> _friends;
  final List<FriendEntry> _recentDuelists;
  final List<FriendRequestEntry> _requests;

  FriendsTab _activeTab = FriendsTab.friends;
  String _searchQuery = '';
  bool _ownCodeCopied = false;
  String? _feedbackMessage;

  FriendsPopUpService({
    List<FriendEntry>? initialFriends,
    List<FriendEntry>? initialRecent,
    List<FriendRequestEntry>? initialRequests,
  })  : _friends = List<FriendEntry>.of(initialFriends ?? _defaultFriends),
        _recentDuelists =
            List<FriendEntry>.of(initialRecent ?? _defaultRecentDuelists),
        _requests =
            List<FriendRequestEntry>.of(initialRequests ?? _defaultRequests);

  /// Fábrica pré-populada com os 4 duelistas online do Drawer MLBB (`07 · 01`).
  factory FriendsPopUpService.mlbbDrawer() {
    return FriendsPopUpService(
      initialFriends: _mlbbDrawerFriends,
    );
  }

  static const List<FriendEntry> _mlbbDrawerFriends = [
    FriendEntry(
      id: 'kaelen',
      name: 'Kaelen',
      tag: '#1904',
      statusLine: 'No Lobby · Classic',
      isOnline: true,
      divisionLabel: 'Ouro I',
      avatarAccent: Color(0xFF33E8B2),
      elementAssetPath: ElementAssets.fogo,
      activityKind: FriendActivityKind.lobby,
    ),
    FriendEntry(
      id: 'lyra_mk',
      name: 'Lyra_MK',
      tag: '#1042',
      statusLine: 'Montando Deck',
      isOnline: true,
      divisionLabel: 'Platina III',
      avatarAccent: Color(0xFF54C2FF),
      elementAssetPath: ElementAssets.agua,
      activityKind: FriendActivityKind.deckBuilding,
    ),
    FriendEntry(
      id: 'dravenx',
      name: 'DravenX',
      tag: '#3308',
      statusLine: 'Em Duelo · Turno 6',
      isOnline: true,
      divisionLabel: 'Ouro II',
      avatarAccent: Color(0xFFFF788B),
      elementAssetPath: ElementAssets.abismo,
      activityKind: FriendActivityKind.inDuel,
    ),
    FriendEntry(
      id: 'nyx_arcana',
      name: 'Nyx_Arcana',
      tag: '#0315',
      statusLine: 'Sala Custom #401',
      isOnline: true,
      divisionLabel: 'Prata I',
      avatarAccent: Color(0xFFDF9EFF),
      elementAssetPath: ElementAssets.arcano,
      activityKind: FriendActivityKind.customRoom,
    ),
  ];

  static const List<FriendEntry> _defaultRecentDuelists = [
    FriendEntry(
      id: 'recent-kaelen',
      name: 'Kaelen',
      tag: '#1904',
      statusLine: 'Ranked · Vitória há 6m',
      isOnline: true,
      divisionLabel: 'Ouro I',
      avatarAccent: Color(0xFF33E8B2),
      elementAssetPath: ElementAssets.fogo,
      activityKind: FriendActivityKind.lobby,
    ),
    FriendEntry(
      id: 'recent-cronos',
      name: 'CronosBR',
      tag: '#7720',
      statusLine: 'Classic · Há 22m',
      isOnline: false,
      divisionLabel: 'Platina II',
      avatarAccent: Color(0xFF54C2FF),
      elementAssetPath: ElementAssets.tempo,
      activityKind: FriendActivityKind.offline,
    ),
  ];

  static const List<FriendEntry> _defaultFriends = [
    FriendEntry(
      id: 'lyra',
      name: 'Lyra_Estrelar',
      tag: '#1042',
      statusLine: 'Online · Lobby · Ouro I',
      isOnline: true,
    ),
    FriendEntry(
      id: 'vex',
      name: 'VexMago',
      tag: '#0871',
      statusLine: 'Em partida (Classic) · Prata II',
      isOnline: true,
    ),
    FriendEntry(
      id: 'kael',
      name: 'KaelCronos',
      tag: '#2190',
      statusLine: 'Online · Lobby · Platina III',
      isOnline: true,
    ),
    FriendEntry(
      id: 'nyx',
      name: 'NyxArcana',
      tag: '#0315',
      statusLine: 'Offline · há 2h · Ouro III',
      isOnline: false,
    ),
  ];

  static const List<FriendRequestEntry> _defaultRequests = [
    FriendRequestEntry(
      id: 'req-solaris',
      name: 'ReiSolaris',
      tag: '#0001',
      divisionLabel: 'Mestre · 2,840 LP',
    ),
    FriendRequestEntry(
      id: 'req-orion',
      name: 'OrionArc',
      tag: '#4419',
      divisionLabel: 'Prata I · 980 LP',
    ),
  ];

  @override
  FriendsTab get activeTab => _activeTab;

  @override
  String get searchQuery => _searchQuery;

  @override
  List<FriendEntry> get visibleFriends {
    final normalized = _searchQuery.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List.unmodifiable(_friends);
    }
    return List.unmodifiable(
      _friends.where(
        (friend) =>
            friend.name.toLowerCase().contains(normalized) ||
            friend.tag.toLowerCase().contains(normalized),
      ),
    );
  }

  @override
  List<FriendEntry> get recentDuelists {
    final normalized = _searchQuery.trim().toLowerCase();
    if (normalized.isEmpty) {
      return List.unmodifiable(_recentDuelists);
    }
    return List.unmodifiable(
      _recentDuelists.where(
        (friend) =>
            friend.name.toLowerCase().contains(normalized) ||
            friend.tag.toLowerCase().contains(normalized),
      ),
    );
  }

  @override
  List<FriendRequestEntry> get pendingRequests => List.unmodifiable(_requests);

  @override
  int get onlineCount => _friends.where((friend) => friend.isOnline).length;

  @override
  int get pendingCount => _requests.length;

  @override
  String get ownPlayerCode => '#0482';

  @override
  bool get ownCodeCopied => _ownCodeCopied;

  @override
  String? get feedbackMessage => _feedbackMessage;

  @override
  void selectTab(FriendsTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  @override
  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  bool sendFriendRequest(String codeOrName) {
    final trimmed = codeOrName.trim();
    if (trimmed.isEmpty) {
      _feedbackMessage = 'Digite um código (#0000) ou nome de duelista.';
      notifyListeners();
      return false;
    }
    _feedbackMessage = 'Convite enviado para "$trimmed"!';
    notifyListeners();
    return true;
  }

  @override
  void acceptRequest(String requestId) {
    final index = _requests.indexWhere((request) => request.id == requestId);
    if (index == -1) return;
    final accepted = _requests.removeAt(index);
    _friends.insert(
      0,
      FriendEntry(
        id: accepted.id,
        name: accepted.name,
        tag: accepted.tag,
        statusLine: 'Online · Lobby · ${accepted.divisionLabel}',
        isOnline: true,
      ),
    );
    _feedbackMessage = '${accepted.name} agora está na sua lista de amigos!';
    notifyListeners();
  }

  @override
  void declineRequest(String requestId) {
    final removed = _requests.where((r) => r.id == requestId).toList();
    if (removed.isEmpty) return;
    _requests.removeWhere((r) => r.id == requestId);
    _feedbackMessage = 'Pedido de ${removed.first.name} recusado.';
    notifyListeners();
  }

  @override
  void copyOwnCode() {
    _ownCodeCopied = true;
    _feedbackMessage = 'Código $ownPlayerCode copiado!';
    notifyListeners();
  }

  @override
  void clearFeedback() {
    if (_feedbackMessage == null) return;
    _feedbackMessage = null;
    notifyListeners();
  }
}
