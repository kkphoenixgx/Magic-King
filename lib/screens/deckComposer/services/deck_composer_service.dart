import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/services/player_session_service.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/popUps/cardZoom/card_zoom_modal.dart';

/// Ranks de raridade disponíveis no filtro lateral do Deck Composer.
enum DeckCardRank {
  bronze(
    label: 'Bronze',
    borderColor: Color(0xAACD7F32),
    textColor: Color(0xFFF0B57D),
  ),
  silver(
    label: 'Prata',
    borderColor: Color(0x99C8D1DC),
    textColor: Color(0xFFE6ECF5),
  ),
  gold(
    label: 'Ouro',
    borderColor: Color(0xAAFFE169),
    textColor: Color(0xFFFFE169),
  ),
  platinum(
    label: 'Platina',
    borderColor: Color(0xAA54C2FF),
    textColor: Color(0xFF8CE0FF),
  ),
  rainbow(
    label: 'Rainbow',
    borderColor: Color(0xAAE35BC0),
    textColor: Color(0xFFF7C2FF),
  );

  final String label;
  final Color borderColor;
  final Color textColor;

  const DeckCardRank({
    required this.label,
    required this.borderColor,
    required this.textColor,
  });
}

/// Tipos de carta oficiais do Magic King exibidos no Drop-Up `CARD TYPE`.
enum DeckCardType {
  tropaInvocada('Tropa Invocada'),
  tropaEnviada('Tropa Enviada'),
  field('Field'),
  onePerBattle('1VB'),
  equip('Equip'),
  build('Build'),
  spell('Spell');

  final String label;

  const DeckCardType(this.label);
}

/// Modos de capacidade de deck (`Bullet 12c`, `Rapid 20c`, `Normal 25c`, `Custom 40c`).
enum DeckFormatMode {
  bullet(label: 'Bullet', maxCards: 12, matchFormat: MatchFormat.bullet),
  rapid(label: 'Rapid', maxCards: 20, matchFormat: MatchFormat.rapid),
  normal(label: 'Normal', maxCards: 25, matchFormat: MatchFormat.normal),
  custom(label: 'Custom', maxCards: 40, matchFormat: MatchFormat.custom);

  final String label;
  final int maxCards;
  final MatchFormat matchFormat;

  const DeckFormatMode({
    required this.label,
    required this.maxCards,
    required this.matchFormat,
  });

  String get capacityShortLabel => '${maxCards}c';
}

/// Qual painel Drop-Up inferior está aberto no momento.
enum DeckDropUpKind {
  cardType,
  element,
  edition,
}

/// Elemento oficial do Magic King (19 elementos com cor e emblema artesanal).
class DeckElementOption {
  final String name;
  final Color dotColor;
  final String assetPath;

  const DeckElementOption({
    required this.name,
    required this.dotColor,
    required this.assetPath,
  });

  /// Lista canônica dos 19 elementos oficiais com emblemas Excalidraw.
  static const List<DeckElementOption> all = [
    DeckElementOption(
      name: 'Fogo',
      dotColor: Color(0xFFFF6B81),
      assetPath: 'assets/images/elements/fogo.png',
    ),
    DeckElementOption(
      name: 'Água',
      dotColor: Color(0xFF54C2FF),
      assetPath: 'assets/images/elements/agua.png',
    ),
    DeckElementOption(
      name: 'Terra',
      dotColor: Color(0xFFC48A5A),
      assetPath: 'assets/images/elements/terra.png',
    ),
    DeckElementOption(
      name: 'Natureza',
      dotColor: Color(0xFF33E8B2),
      assetPath: 'assets/images/elements/natureza.png',
    ),
    DeckElementOption(
      name: 'Vento',
      dotColor: Color(0xFFA8E6FF),
      assetPath: 'assets/images/elements/vento.png',
    ),
    DeckElementOption(
      name: 'Raio',
      dotColor: Color(0xFFD6B85A),
      assetPath: 'assets/images/elements/raio.png',
    ),
    DeckElementOption(
      name: 'Gelo',
      dotColor: Color(0xFF8CE0FF),
      assetPath: 'assets/images/elements/gelo.png',
    ),
    DeckElementOption(
      name: 'Mágico',
      dotColor: Color(0xFFE35BC0),
      assetPath: 'assets/images/elements/magico.png',
    ),
    DeckElementOption(
      name: 'Arcano',
      dotColor: Color(0xFFB35CFF),
      assetPath: 'assets/images/elements/arcano.png',
    ),
    DeckElementOption(
      name: 'Luz',
      dotColor: Color(0xFFFFFFFF),
      assetPath: 'assets/images/elements/luz.png',
    ),
    DeckElementOption(
      name: 'Noturno',
      dotColor: Color(0xFF8B6BC4),
      assetPath: 'assets/images/elements/noturno.png',
    ),
    DeckElementOption(
      name: 'Cura',
      dotColor: Color(0xFF4DFFBE),
      assetPath: 'assets/images/elements/cura.png',
    ),
    DeckElementOption(
      name: 'Combate',
      dotColor: Color(0xFFFF788B),
      assetPath: 'assets/images/elements/combate.png',
    ),
    DeckElementOption(
      name: 'Montaria',
      dotColor: Color(0xFFE09A6A),
      assetPath: 'assets/images/elements/montaria.png',
    ),
    DeckElementOption(
      name: 'Defensivo',
      dotColor: Color(0xFF4ECDC4),
      assetPath: 'assets/images/elements/defensivo.png',
    ),
    DeckElementOption(
      name: 'Abismo',
      dotColor: Color(0xFF7B2CBF),
      assetPath: 'assets/images/elements/abismo.png',
    ),
    DeckElementOption(
      name: 'Tempo',
      dotColor: Color(0xFF24E5B2),
      assetPath: 'assets/images/elements/tempo.png',
    ),
    DeckElementOption(
      name: 'Infinito',
      dotColor: Color(0xFF72EFDD),
      assetPath: 'assets/images/elements/infinito.png',
    ),
    DeckElementOption(
      name: 'Primordial',
      dotColor: Color(0xFFC7C0DA),
      assetPath: 'assets/images/elements/primordial.png',
    ),
  ];
}

/// Carta Arquétipo equipável no slot dedicado do deck.
class DeckArchetypeOption {
  final String id;
  final String name;
  final String shortLabel;
  final String description;
  final Color accentColor;

  const DeckArchetypeOption({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.description,
    required this.accentColor,
  });

  static const List<DeckArchetypeOption> all = [
    DeckArchetypeOption(
      id: 'biblia',
      name: 'Bíblia',
      shortLabel: 'Bíblia',
      description: 'Restaura 1 PV ao ativar bênçãos e sinergias de Luz/Cura.',
      accentColor: Color(0xFFFFE169),
    ),
    DeckArchetypeOption(
      id: 'cajado_profecia',
      name: 'Cajado Profecia',
      shortLabel: 'Profecia',
      description: 'Revela o topo do baralho e amplia a cadência do Ciclo.',
      accentColor: Color(0xFF54C2FF),
    ),
    DeckArchetypeOption(
      id: 'bota_manilyon',
      name: 'Bota de Manilyon',
      shortLabel: 'Manilyon',
      description: 'Concede avanço rápido às tropas invocadas no 1º turno.',
      accentColor: Color(0xFF33E8B2),
    ),
  ];
}

/// Representação imutável de uma carta no catálogo do jogador.
class DeckCatalogCard {
  final String id;
  final String name;
  final int manaCost;
  final int cycleTurns;
  final int waitTurns;
  final String damageText;
  final String lifeText;
  final String statChipText;
  final Color statChipColor;
  final DeckCardRank rank;
  final DeckCardType cardType;
  final String element;
  final List<String> elementAssetPaths;
  final String edition;
  final bool isReaction;
  final int ownedCopies;
  final int sellValueCoins;
  final String description;
  final List<CardKeywordBadge> keywords;

  const DeckCatalogCard({
    required this.id,
    required this.name,
    required this.manaCost,
    required this.cycleTurns,
    required this.waitTurns,
    required this.damageText,
    required this.lifeText,
    required this.statChipText,
    required this.statChipColor,
    required this.rank,
    required this.cardType,
    required this.element,
    required this.elementAssetPaths,
    required this.edition,
    required this.isReaction,
    required this.ownedCopies,
    required this.sellValueCoins,
    required this.description,
    required this.keywords,
  });

  bool get isOnePerBattle => cardType == DeckCardType.onePerBattle;

  DeckCatalogCard copyWith({int? ownedCopies}) {
    return DeckCatalogCard(
      id: id,
      name: name,
      manaCost: manaCost,
      cycleTurns: cycleTurns,
      waitTurns: waitTurns,
      damageText: damageText,
      lifeText: lifeText,
      statChipText: statChipText,
      statChipColor: statChipColor,
      rank: rank,
      cardType: cardType,
      element: element,
      elementAssetPaths: elementAssetPaths,
      edition: edition,
      isReaction: isReaction,
      ownedCopies: ownedCopies ?? this.ownedCopies,
      sellValueCoins: sellValueCoins,
      description: description,
      keywords: keywords,
    );
  }

  /// Converte os dados da carta para o modal compartilhado [CardZoomModal].
  CardZoomData toZoomData() {
    final hasDamage = damageText.isNotEmpty && damageText != '—';
    final fallbackStat = (statChipText.isNotEmpty && statChipText != '—')
        ? statChipText
        : (isReaction
            ? 'REAC'
            : (cardType == DeckCardType.field ? 'FIELD' : 'MAGIC'));
    return CardZoomData(
      name: name.toUpperCase(),
      subtitle: '${cardType.label} · Elemento $element',
      description: description,
      manaCost: manaCost,
      cycleLabel: '${cycleTurns}T',
      statLabel: hasDamage
          ? '$damageText · ${lifeText.isEmpty ? "V:—" : lifeText}'
          : fallbackStat,
      emblemIcon: isReaction ? AppIcons.shield : AppIcons.sparkles,
      emblemColor: statChipColor,
      keywords: keywords,
    );
  }
}

/// Deck salvo na lista lateral `Meus decks`.
class SavedDeckEntry {
  final String id;
  final String name;
  final DeckFormatMode mode;
  final GameMode gameMode;
  final List<String> cardIds;
  final String? archetypeId;
  final String elementAssetPath;

  const SavedDeckEntry({
    required this.id,
    required this.name,
    required this.mode,
    this.gameMode = GameMode.classic,
    required this.cardIds,
    this.archetypeId,
    this.elementAssetPath = ElementAssets.fogo,
  });

  SavedDeckEntry copyWith({
    String? name,
    DeckFormatMode? mode,
    GameMode? gameMode,
    List<String>? cardIds,
    String? archetypeId,
    String? elementAssetPath,
    bool clearArchetype = false,
  }) {
    return SavedDeckEntry(
      id: id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      gameMode: gameMode ?? this.gameMode,
      cardIds: cardIds ?? this.cardIds,
      archetypeId: clearArchetype ? null : (archetypeId ?? this.archetypeId),
      elementAssetPath: elementAssetPath ?? this.elementAssetPath,
    );
  }
}

/// Mensagem efêmera de feedback gerada por ações no Deck Composer.
class DeckActionFeedback {
  final String message;
  final bool isError;
  final int sequence;

  const DeckActionFeedback({
    required this.message,
    required this.isError,
    required this.sequence,
  });
}

/// Contrato explícito do módulo Deck Composer (baixo acoplamento + testabilidade).
abstract interface class IDeckComposerService implements Listenable {
  /// Quantidade padrão de cartas exibidas por página do Grimório (grade 2×4).
  static const int cardsPerPage = 8;

  //? Filtros ativos
  String get searchQuery;
  DeckCardRank? get selectedRank;
  String get manaFilter;
  String get tempoFilter;
  String get waitFilter;
  String get damageFilter;
  String get lifeFilter;
  bool get reactionOnly;
  DeckCardType? get selectedCardType;
  String? get selectedElement;
  String? get selectedEdition;
  DeckDropUpKind? get openDropUp;

  //? Edições vindas do servidor (mock assíncrono na Fase 1)
  bool get isLoadingEditions;
  List<String> get availableEditions;

  //? Paginação do Grimório
  int get pageSize;
  int get currentPage;
  int get totalPages;
  List<DeckCatalogCard> get currentPageCards;
  bool get canGoPreviousPage;
  bool get canGoNextPage;
  int get pageTurnDirection;

  //? Catálogo e deck em edição
  List<DeckCatalogCard> get filteredCatalog;
  List<SavedDeckEntry> get savedDecks;
  SavedDeckEntry get activeDeck;
  List<DeckCatalogCard> get activeDeckCards;
  DeckFormatMode get activeMode;
  GameMode get activeDeckGameMode;
  int get activeDeckCount;
  int get activeDeckCapacity;
  String get deckNameDraft;
  DeckCatalogCard? get selectedCard;
  DeckArchetypeOption? get selectedArchetype;
  int get playerCoins;
  DeckActionFeedback? get lastFeedback;

  /// Quantidade de cópias de [cardId] atualmente presentes no deck ativo.
  int copiesInActiveDeck(String cardId);

  /// Valida previamente se [cardId] pode ser adicionada ao deck ativo,
  /// retornando o motivo em caso de recusa.
  ({bool canAdd, String? reason}) canAddCardToDeck(String cardId);

  //? Comandos de filtragem
  void updateSearchQuery(String value);
  void toggleRank(DeckCardRank rank);
  void updateManaFilter(String value);
  void updateTempoFilter(String value);
  void updateWaitFilter(String value);
  void updateDamageFilter(String value);
  void updateLifeFilter(String value);
  void toggleReactionOnly();
  void selectCardType(DeckCardType? type);
  void selectElement(String? element);
  void selectEdition(String? edition);
  void toggleDropUp(DeckDropUpKind kind);
  void closeDropUp();
  Future<void> loadEditions();

  //? Comandos de paginação do Grimório
  void nextPage();
  void previousPage();
  void goToPage(int page);

  //? Comandos de edição do deck e coleção
  void selectSavedDeck(String deckId);
  void selectDeckMode(DeckFormatMode mode);
  void selectDeckGameMode(GameMode mode);
  void updateDeckNameDraft(String value);
  void saveCurrentDeck();
  void selectCatalogCard(String cardId);
  bool addCardToDeck(String cardId);
  void removeCardAtSlot(int slotIndex);
  void selectArchetype(String? archetypeId);
  bool sellSelectedCard();

  void dispose();
}

/// Implementação Fase 1 do serviço de estado e regras do Deck Composer.
class DeckComposerService extends ChangeNotifier
    implements IDeckComposerService {
  static const int _maxStandardCopies = 3;
  static const List<String> _officialEditions = [
    'Rosas de Ferro',
    'Piratas de Fycol',
    'Fênix',
    'The Staff',
    'Demon Lord',
    'Mecans',
    'The Stones',
  ];

  final Duration editionLoadDelay;
  final IWalletService _wallet;
  final IPlayerSessionService _session;

  String _searchQuery = '';
  DeckCardRank? _selectedRank;
  String _manaFilter = '';
  String _tempoFilter = '';
  String _waitFilter = '';
  String _damageFilter = '';
  String _lifeFilter = '';
  bool _reactionOnly = false;
  DeckCardType? _selectedCardType;
  String? _selectedElement;
  String? _selectedEdition;
  DeckDropUpKind? _openDropUp;

  bool _isLoadingEditions = false;
  List<String> _availableEditions = const [];

  int _currentPage = 0;
  int _pageTurnDirection = 0;

  //? Caches memoizados (P2.2) para evitar recomputar listas a cada rebuild
  bool _catalogDirty = true;
  bool _pageDirty = true;
  bool _deckDirty = true;
  List<DeckCatalogCard> _cachedFilteredCatalog = const [];
  List<DeckCatalogCard> _cachedPageCards = const [];
  List<DeckCatalogCard> _cachedActiveDeckCards = const [];
  Map<String, int> _cachedCopiesInDeck = const {};

  late final List<DeckCatalogCard> _catalog;
  late final List<SavedDeckEntry> _savedDecks;
  late String _activeDeckId;
  late String _deckNameDraft;
  String? _selectedCardId;
  int _feedbackSequence = 0;
  DeckActionFeedback? _lastFeedback;
  bool _isMutatingWallet = false;
  bool _walletListenerAttached = false;
  bool _isDisposed = false;

  DeckComposerService({
    this.editionLoadDelay = const Duration(milliseconds: 650),
    IWalletService? wallet,
    IPlayerSessionService? session,
  })  : _wallet = wallet ?? AppServices.instance.wallet,
        _session = session ?? AppServices.instance.session {
    _catalog = _buildInitialCatalog();
    _savedDecks = _buildInitialDecks();
    _activeDeckId = _savedDecks.first.id;
    _deckNameDraft = _savedDecks.first.name;
    _selectedCardId = _catalog.first.id;
    _wallet.addListener(_onWalletChanged);
    _walletListenerAttached = true;
  }

  void _onWalletChanged() {
    if (_isDisposed || _isMutatingWallet) return;
    notifyListeners();
  }

  @override
  String get searchQuery => _searchQuery;

  @override
  DeckCardRank? get selectedRank => _selectedRank;

  @override
  String get manaFilter => _manaFilter;

  @override
  String get tempoFilter => _tempoFilter;

  @override
  String get waitFilter => _waitFilter;

  @override
  String get damageFilter => _damageFilter;

  @override
  String get lifeFilter => _lifeFilter;

  @override
  bool get reactionOnly => _reactionOnly;

  @override
  DeckCardType? get selectedCardType => _selectedCardType;

  @override
  String? get selectedElement => _selectedElement;

  @override
  String? get selectedEdition => _selectedEdition;

  @override
  DeckDropUpKind? get openDropUp => _openDropUp;

  @override
  bool get isLoadingEditions => _isLoadingEditions;

  @override
  List<String> get availableEditions => List.unmodifiable(_availableEditions);

  @override
  int get pageSize => IDeckComposerService.cardsPerPage;

  @override
  int get totalPages {
    final total = filteredCatalog.length;
    if (total <= 0) return 1;
    return (total / pageSize).ceil();
  }

  @override
  int get currentPage => _currentPage;

  @override
  bool get canGoPreviousPage => currentPage > 0;

  @override
  bool get canGoNextPage => currentPage < totalPages - 1;

  @override
  int get pageTurnDirection => _pageTurnDirection;

  @override
  List<DeckCatalogCard> get currentPageCards {
    final catalog = filteredCatalog;
    final page = currentPage;
    if (!_pageDirty) return _cachedPageCards;

    final start = page * pageSize;
    if (start >= catalog.length) {
      _cachedPageCards = const [];
    } else {
      final end = math.min(start + pageSize, catalog.length);
      _cachedPageCards = List<DeckCatalogCard>.unmodifiable(
        catalog.sublist(start, end),
      );
    }
    _pageDirty = false;
    return _cachedPageCards;
  }

  @override
  List<SavedDeckEntry> get savedDecks => List.unmodifiable(_savedDecks);

  @override
  SavedDeckEntry get activeDeck =>
      _savedDecks.firstWhere((deck) => deck.id == _activeDeckId);

  @override
  DeckFormatMode get activeMode => activeDeck.mode;

  @override
  GameMode get activeDeckGameMode => activeDeck.gameMode;

  @override
  int get activeDeckCount => activeDeck.cardIds.length;

  @override
  int get activeDeckCapacity => activeDeck.mode.maxCards;

  @override
  String get deckNameDraft => _deckNameDraft;

  @override
  int get playerCoins => _wallet.coins;

  @override
  DeckActionFeedback? get lastFeedback => _lastFeedback;

  @override
  DeckCatalogCard? get selectedCard {
    if (_selectedCardId == null) return null;
    final found = _findCardById(_selectedCardId!);
    if (found != null && found.ownedCopies > 0) return found;
    return null;
  }

  @override
  DeckArchetypeOption? get selectedArchetype {
    final id = activeDeck.archetypeId;
    if (id == null) return null;
    for (final option in DeckArchetypeOption.all) {
      if (option.id == id) return option;
    }
    return null;
  }

  @override
  List<DeckCatalogCard> get activeDeckCards {
    if (_deckDirty) {
      _rebuildDeckCache();
    }
    return _cachedActiveDeckCards;
  }

  @override
  List<DeckCatalogCard> get filteredCatalog {
    if (!_catalogDirty) return _cachedFilteredCatalog;

    final query = _searchQuery.trim().toLowerCase();
    final manaBounds = _parseNumericRange(_manaFilter);
    final tempoBounds = _parseNumericRange(_tempoFilter);
    final waitBounds = _parseNumericRange(_waitFilter);
    final damageNeedle = _damageFilter.trim().toLowerCase();
    final lifeNeedle = _lifeFilter.trim().toLowerCase();

    _cachedFilteredCatalog = List<DeckCatalogCard>.unmodifiable(
      _catalog.where((card) {
        if (card.ownedCopies <= 0) return false;

        if (query.isNotEmpty) {
          final matchesQuery = card.name.toLowerCase().contains(query) ||
              card.element.toLowerCase().contains(query) ||
              card.edition.toLowerCase().contains(query) ||
              card.statChipText.toLowerCase().contains(query);
          if (!matchesQuery) return false;
        }

        if (_selectedRank != null && card.rank != _selectedRank) {
          return false;
        }

        if (manaBounds != null &&
            (card.manaCost < manaBounds.$1 || card.manaCost > manaBounds.$2)) {
          return false;
        }

        if (tempoBounds != null &&
            (card.cycleTurns < tempoBounds.$1 ||
                card.cycleTurns > tempoBounds.$2)) {
          return false;
        }

        if (waitBounds != null &&
            (card.waitTurns < waitBounds.$1 ||
                card.waitTurns > waitBounds.$2)) {
          return false;
        }

        if (damageNeedle.isNotEmpty) {
          final matchesDamage =
              card.damageText.toLowerCase().contains(damageNeedle) ||
                  card.statChipText.toLowerCase().contains(damageNeedle);
          if (!matchesDamage) return false;
        }

        if (lifeNeedle.isNotEmpty) {
          final matchesLife =
              card.lifeText.toLowerCase().contains(lifeNeedle) ||
                  card.statChipText.toLowerCase().contains(lifeNeedle);
          if (!matchesLife) return false;
        }

        if (_reactionOnly && !card.isReaction) return false;

        if (_selectedCardType != null && card.cardType != _selectedCardType) {
          return false;
        }

        if (_selectedElement != null && card.element != _selectedElement) {
          return false;
        }

        if (_selectedEdition != null && card.edition != _selectedEdition) {
          return false;
        }

        return true;
      }),
    );
    _catalogDirty = false;
    _pageDirty = true;
    return _cachedFilteredCatalog;
  }

  @override
  int copiesInActiveDeck(String cardId) {
    if (_deckDirty) {
      _rebuildDeckCache();
    }
    return _cachedCopiesInDeck[cardId] ?? 0;
  }

  @override
  ({bool canAdd, String? reason}) canAddCardToDeck(String cardId) {
    final card = _findCardById(cardId);
    if (card == null || card.ownedCopies <= 0) {
      return (canAdd: false, reason: 'Sem cópias disponíveis');
    }

    final deck = activeDeck;
    if (deck.cardIds.length >= deck.mode.maxCards) {
      return (
        canAdd: false,
        reason: 'Deck cheio (${deck.cardIds.length}/${deck.mode.maxCards})',
      );
    }

    final currentCopies = copiesInActiveDeck(cardId);
    if (card.isOnePerBattle && currentCopies >= 1) {
      return (canAdd: false, reason: 'Máximo de 1 cópia (1VB)');
    }

    if (currentCopies >= _maxStandardCopies) {
      return (
        canAdd: false,
        reason: 'Máximo de $_maxStandardCopies cópias atingido',
      );
    }

    if (currentCopies >= card.ownedCopies) {
      return (canAdd: false, reason: 'Sem cópias disponíveis');
    }

    return (canAdd: true, reason: null);
  }

  @override
  void updateSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void toggleRank(DeckCardRank rank) {
    _selectedRank = _selectedRank == rank ? null : rank;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void updateManaFilter(String value) {
    if (_manaFilter == value) return;
    _manaFilter = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void updateTempoFilter(String value) {
    if (_tempoFilter == value) return;
    _tempoFilter = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void updateWaitFilter(String value) {
    if (_waitFilter == value) return;
    _waitFilter = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void updateDamageFilter(String value) {
    if (_damageFilter == value) return;
    _damageFilter = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void updateLifeFilter(String value) {
    if (_lifeFilter == value) return;
    _lifeFilter = value;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void toggleReactionOnly() {
    _reactionOnly = !_reactionOnly;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void selectCardType(DeckCardType? type) {
    _selectedCardType = _selectedCardType == type ? null : type;
    _openDropUp = null;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void selectElement(String? element) {
    _selectedElement = _selectedElement == element ? null : element;
    _openDropUp = null;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void selectEdition(String? edition) {
    _selectedEdition = _selectedEdition == edition ? null : edition;
    _openDropUp = null;
    _resetPaginationForFilterChange();
    notifyListeners();
  }

  @override
  void toggleDropUp(DeckDropUpKind kind) {
    if (_openDropUp == kind) {
      _openDropUp = null;
      notifyListeners();
      return;
    }

    _openDropUp = kind;
    notifyListeners();

    if (kind == DeckDropUpKind.edition &&
        _availableEditions.isEmpty &&
        !_isLoadingEditions) {
      loadEditions();
    }
  }

  @override
  void closeDropUp() {
    if (_openDropUp == null) return;
    _openDropUp = null;
    notifyListeners();
  }

  @override
  Future<void> loadEditions() async {
    if (_isDisposed || _availableEditions.isNotEmpty || _isLoadingEditions) {
      return;
    }
    _isLoadingEditions = true;
    notifyListeners();

    await Future<void>.delayed(editionLoadDelay);
    if (_isDisposed) return;

    _availableEditions = _officialEditions;
    _isLoadingEditions = false;
    notifyListeners();
  }

  @override
  void nextPage() {
    if (!canGoNextPage) return;
    goToPage(currentPage + 1);
  }

  @override
  void previousPage() {
    if (!canGoPreviousPage) return;
    goToPage(currentPage - 1);
  }

  @override
  void goToPage(int page) {
    final clamped = math.max(0, math.min(page, math.max(0, totalPages - 1)));
    if (clamped == _currentPage) return;
    _pageTurnDirection = clamped > _currentPage ? 1 : -1;
    _currentPage = clamped;
    _pageDirty = true;
    notifyListeners();
  }

  @override
  void selectSavedDeck(String deckId) {
    if (_activeDeckId == deckId) return;
    final index = _savedDecks.indexWhere((deck) => deck.id == deckId);
    if (index == -1) return;

    _activeDeckId = deckId;
    _deckNameDraft = _savedDecks[index].name;
    _openDropUp = null;
    _markDeckDirty();
    notifyListeners();
  }

  @override
  void selectDeckMode(DeckFormatMode mode) {
    final index = _activeDeckIndex;
    if (_savedDecks[index].mode == mode) return;

    final updated = _savedDecks[index].copyWith(mode: mode);
    _savedDecks[index] = updated;
    _syncDeckToSession(updated);
    notifyListeners();
  }

  @override
  void selectDeckGameMode(GameMode mode) {
    final index = _activeDeckIndex;
    if (_savedDecks[index].gameMode == mode) return;

    final updated = _savedDecks[index].copyWith(gameMode: mode);
    _savedDecks[index] = updated;
    _syncDeckToSession(updated);
    notifyListeners();
  }

  @override
  void updateDeckNameDraft(String value) {
    if (_deckNameDraft == value) return;
    _deckNameDraft = value;
    notifyListeners();
  }

  @override
  void saveCurrentDeck() {
    final index = _activeDeckIndex;
    final cleaned = _deckNameDraft.trim();
    final finalName = cleaned.isEmpty ? _savedDecks[index].name : cleaned;

    final updated = _savedDecks[index].copyWith(name: finalName);
    _savedDecks[index] = updated;
    _deckNameDraft = finalName;
    _syncDeckToSession(updated);
    _emitFeedback('Deck "$finalName" salvo!', isError: false);
    notifyListeners();
  }

  @override
  void selectCatalogCard(String cardId) {
    if (_selectedCardId == cardId) return;
    if (_findCardById(cardId) == null) return;
    _selectedCardId = cardId;
    notifyListeners();
  }

  @override
  bool addCardToDeck(String cardId) {
    final card = _findCardById(cardId);
    if (card == null || card.ownedCopies <= 0) return false;

    _selectedCardId = cardId;
    final check = canAddCardToDeck(cardId);
    if (!check.canAdd) {
      _emitFeedback(
        check.reason ?? 'Não foi possível adicionar ${card.name}.',
        isError: true,
      );
      notifyListeners();
      return false;
    }

    final index = _activeDeckIndex;
    final deck = _savedDecks[index];
    final updated = List<String>.from(deck.cardIds)..add(cardId);
    final saved = deck.copyWith(cardIds: updated);
    _savedDecks[index] = saved;
    _markDeckDirty();
    _syncDeckToSession(saved);
    _emitFeedback('${card.name} adicionada ao deck.', isError: false);
    notifyListeners();
    return true;
  }

  @override
  void removeCardAtSlot(int slotIndex) {
    final index = _activeDeckIndex;
    final deck = _savedDecks[index];
    if (slotIndex < 0 || slotIndex >= deck.cardIds.length) return;

    final removedId = deck.cardIds[slotIndex];
    final updated = List<String>.from(deck.cardIds)..removeAt(slotIndex);
    final saved = deck.copyWith(cardIds: updated);
    _savedDecks[index] = saved;
    _markDeckDirty();
    _syncDeckToSession(saved);

    final card = _findCardById(removedId);
    if (card != null) {
      _emitFeedback('${card.name} removida do deck.', isError: false);
    }
    notifyListeners();
  }

  @override
  void selectArchetype(String? archetypeId) {
    final index = _activeDeckIndex;
    final updated = archetypeId == null
        ? _savedDecks[index].copyWith(clearArchetype: true)
        : _savedDecks[index].copyWith(archetypeId: archetypeId);
    _savedDecks[index] = updated;
    _syncDeckToSession(updated);
    notifyListeners();
  }

  @override
  bool sellSelectedCard() {
    final card = selectedCard;
    if (card == null || card.ownedCopies <= 0) return false;

    final catalogIndex = _catalog.indexWhere((item) => item.id == card.id);
    if (catalogIndex == -1) return false;

    final remainingOwned = card.ownedCopies - 1;
    _catalog[catalogIndex] = card.copyWith(ownedCopies: remainingOwned);
    _markCatalogDirty();

    //? Garante consistência: nenhum deck pode manter mais cópias do que a coleção
    for (var i = 0; i < _savedDecks.length; i++) {
      final deck = _savedDecks[i];
      var kept = 0;
      final trimmed = <String>[];
      for (final id in deck.cardIds) {
        if (id == card.id) {
          if (kept < remainingOwned) {
            trimmed.add(id);
            kept++;
          }
        } else {
          trimmed.add(id);
        }
      }
      if (trimmed.length != deck.cardIds.length) {
        final updatedDeck = deck.copyWith(cardIds: trimmed);
        _savedDecks[i] = updatedDeck;
        _syncDeckToSession(updatedDeck);
      }
    }
    _markDeckDirty();

    if (remainingOwned <= 0) {
      final visible = filteredCatalog;
      _selectedCardId = visible.isNotEmpty ? visible.first.id : null;
      _clampCurrentPage(turnBackOnClamp: true);
    }

    _emitFeedback(
      '+${card.sellValueCoins} moedas · ${card.name} vendida!',
      isError: false,
    );
    //? Credita moedas na carteira central (Regra A1) sem duplo notifyListeners
    _isMutatingWallet = true;
    try {
      _wallet.creditCoins(
        card.sellValueCoins,
        reason: 'Venda de carta: ${card.name}',
      );
    } finally {
      _isMutatingWallet = false;
    }
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_walletListenerAttached) {
      _wallet.removeListener(_onWalletChanged);
      _walletListenerAttached = false;
    }
    super.dispose();
  }

  int get _activeDeckIndex =>
      _savedDecks.indexWhere((deck) => deck.id == _activeDeckId);

  void _markCatalogDirty() {
    _catalogDirty = true;
    _pageDirty = true;
  }

  void _markDeckDirty() {
    _deckDirty = true;
  }

  void _clampCurrentPage({bool turnBackOnClamp = false}) {
    final maxIndex = math.max(0, totalPages - 1);
    final clamped = _currentPage.clamp(0, maxIndex);
    if (clamped != _currentPage) {
      if (turnBackOnClamp && clamped < _currentPage) {
        _pageTurnDirection = -1;
      }
      _currentPage = clamped;
      _pageDirty = true;
    }
  }

  void _resetPaginationForFilterChange() {
    _markCatalogDirty();
    _currentPage = 0;
    _pageTurnDirection = 0;
    _clampCurrentPage();
  }

  void _rebuildDeckCache() {
    final result = <DeckCatalogCard>[];
    final counts = <String, int>{};
    for (final cardId in activeDeck.cardIds) {
      counts[cardId] = (counts[cardId] ?? 0) + 1;
      final card = _findCardById(cardId);
      if (card != null) result.add(card);
    }
    _cachedActiveDeckCards = List<DeckCatalogCard>.unmodifiable(result);
    _cachedCopiesInDeck = Map<String, int>.unmodifiable(counts);
    _deckDirty = false;
  }

  void _syncDeckToSession(SavedDeckEntry deck) {
    final archetypeName = _resolveArchetypeName(deck.archetypeId) ??
        '${deck.mode.label} · ${deck.cardIds.length}c';
    final elementPaths = <String>{deck.elementAssetPath};
    for (final cardId in deck.cardIds) {
      final card = _findCardById(cardId);
      if (card != null && card.elementAssetPaths.isNotEmpty) {
        elementPaths.add(card.elementAssetPaths.first);
        if (elementPaths.length >= 3) break;
      }
    }

    _session.upsertDeck(
      PlayerDeckRecord(
        id: deck.id,
        name: deck.name,
        archetype: archetypeName,
        mode: deck.gameMode,
        format: deck.mode.matchFormat,
        cardCount: deck.cardIds.length,
        hasSubdeck: deck.archetypeId != null,
        elementAssetPaths: List<String>.unmodifiable(elementPaths),
      ),
    );
  }

  String? _resolveArchetypeName(String? archetypeId) {
    if (archetypeId == null) return null;
    for (final option in DeckArchetypeOption.all) {
      if (option.id == archetypeId) return option.name;
    }
    return null;
  }

  DeckCatalogCard? _findCardById(String cardId) {
    for (final card in _catalog) {
      if (card.id == cardId) return card;
    }
    return null;
  }

  void _emitFeedback(String message, {required bool isError}) {
    _feedbackSequence++;
    _lastFeedback = DeckActionFeedback(
      message: message,
      isError: isError,
      sequence: _feedbackSequence,
    );
  }

  /// Interpreta filtros numéricos como `"3"` ou `"1 - 5"` (retorna `null` se vazio/inválido).
  static (int, int)? _parseNumericRange(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final matches = RegExp(r'\d+').allMatches(trimmed).toList();
    if (matches.isEmpty) return null;

    final first = int.tryParse(matches.first.group(0) ?? '');
    if (first == null) return null;

    if (matches.length == 1) return (first, first);
    final second = int.tryParse(matches[1].group(0) ?? '');
    if (second == null) return (first, first);

    return first <= second ? (first, second) : (second, first);
  }

  static List<DeckCatalogCard> _buildInitialCatalog() {
    return [
      const DeckCatalogCard(
        id: 'fenix_solar',
        name: 'Fênix Solar',
        manaCost: 3,
        cycleTurns: 2,
        waitTurns: 1,
        damageText: '2d6',
        lifeText: '2 PV',
        statChipText: '2d6',
        statChipColor: Color(0xFFFF788B),
        rank: DeckCardRank.gold,
        cardType: DeckCardType.tropaInvocada,
        element: 'Fogo',
        elementAssetPaths: [
          ElementAssets.fogo,
          ElementAssets.luz,
          ElementAssets.vento,
        ],
        edition: 'Fênix',
        isReaction: false,
        ownedCopies: 3,
        sellValueCoins: 50,
        description:
            'Renascida das chamas estelares. Ao ser invocada, causa 2d6 de dano flamejante e pode ativar DUB com cartas de Fogo.',
        keywords: [
          CardKeywordBadge(label: 'DUB', accentColor: Color(0xFF54C2FF)),
          CardKeywordBadge(label: 'Fogo', accentColor: Color(0xFFFF6B81)),
          CardKeywordBadge(label: 'Fênix', accentColor: Color(0xFFFFE169)),
        ],
      ),
      const DeckCatalogCard(
        id: 'guardiao',
        name: 'Guardião',
        manaCost: 3,
        cycleTurns: 2,
        waitTurns: 1,
        damageText: '2d6',
        lifeText: '3 PV',
        statChipText: '2d6',
        statChipColor: Color(0xFF33E8B2),
        rank: DeckCardRank.silver,
        cardType: DeckCardType.tropaInvocada,
        element: 'Tempo',
        elementAssetPaths: [
          ElementAssets.defensivo,
          ElementAssets.terra,
        ],
        edition: 'The Staff',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 45,
        description:
            'Sentinela do Ciclo Temporal. Ao entrar em campo, avança imediatamente e fortalece aliados com +1d6 no próximo Dado.',
        keywords: [
          CardKeywordBadge(label: 'OPG', accentColor: Color(0xFF33E8B2)),
          CardKeywordBadge(label: 'Tempo', accentColor: Color(0xFF24E5B2)),
          CardKeywordBadge(label: 'The Staff', accentColor: Color(0xFFFFE169)),
        ],
      ),
      const DeckCatalogCard(
        id: 'muralha_jade',
        name: 'Muralha Jade',
        manaCost: 4,
        cycleTurns: 3,
        waitTurns: 2,
        damageText: '1d6',
        lifeText: '4d6',
        statChipText: '4d6',
        statChipColor: Color(0xFF54C2FF),
        rank: DeckCardRank.platinum,
        cardType: DeckCardType.build,
        element: 'Terra',
        elementAssetPaths: [
          ElementAssets.defensivo,
          ElementAssets.natureza,
          ElementAssets.cura,
        ],
        edition: 'The Stones',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 60,
        description:
            'Construção de jade inabalável. Absorve 4d6 de impacto inimigo antes de ruir na linha de frente.',
        keywords: [
          CardKeywordBadge(label: 'BUILD', accentColor: Color(0xFF54C2FF)),
          CardKeywordBadge(label: 'Terra', accentColor: Color(0xFFC48A5A)),
          CardKeywordBadge(label: 'The Stones', accentColor: Color(0xFFB8A6E8)),
        ],
      ),
      const DeckCatalogCard(
        id: 'cajado_real',
        name: 'Cajado Real',
        manaCost: 5,
        cycleTurns: 3,
        waitTurns: 1,
        damageText: '3d6',
        lifeText: '—',
        statChipText: '1VB',
        statChipColor: Color(0xFFDF9EFF),
        rank: DeckCardRank.rainbow,
        cardType: DeckCardType.onePerBattle,
        element: 'Arcano',
        elementAssetPaths: [
          ElementAssets.arcano,
          ElementAssets.magico,
          ElementAssets.tempo,
        ],
        edition: 'The Staff',
        isReaction: false,
        ownedCopies: 1,
        sellValueCoins: 120,
        description:
            'Relíquia 1VB (uma vez por batalha). Desencadeia rajada arcana de 3d6 e concede +2 de Mana no Ciclo seguinte.',
        keywords: [
          CardKeywordBadge(label: '1VB', accentColor: Color(0xFFDF9EFF)),
          CardKeywordBadge(label: 'Arcano', accentColor: Color(0xFFB35CFF)),
          CardKeywordBadge(label: 'The Staff', accentColor: Color(0xFFFFE169)),
        ],
      ),
      const DeckCatalogCard(
        id: 'rosa_ferro',
        name: 'Rosa Ferro',
        manaCost: 2,
        cycleTurns: 1,
        waitTurns: 1,
        damageText: '+1d6',
        lifeText: '2 PV',
        statChipText: '+1d6',
        statChipColor: Color(0xFFE35BC0),
        rank: DeckCardRank.gold,
        cardType: DeckCardType.equip,
        element: 'Natureza',
        elementAssetPaths: [
          ElementAssets.natureza,
          ElementAssets.combate,
        ],
        edition: 'Rosas de Ferro',
        isReaction: false,
        ownedCopies: 3,
        sellValueCoins: 40,
        description:
            'Equipamento metálico com espinhos. Concede +1d6 permanente à tropa equipada e devolve 1 de dano ao atacante.',
        keywords: [
          CardKeywordBadge(label: 'EQUIP', accentColor: Color(0xFFE35BC0)),
          CardKeywordBadge(label: 'Planta', accentColor: Color(0xFF33E8B2)),
          CardKeywordBadge(
            label: 'Rosas de Ferro',
            accentColor: Color(0xFFFF8599),
          ),
        ],
      ),
      const DeckCatalogCard(
        id: 'escudo_reacao',
        name: 'Escudo Reação',
        manaCost: 1,
        cycleTurns: 1,
        waitTurns: 0,
        damageText: '—',
        lifeText: '2 PV',
        statChipText: 'REAC',
        statChipColor: Color(0xFF54C2FF),
        rank: DeckCardRank.bronze,
        cardType: DeckCardType.spell,
        element: 'Luz',
        elementAssetPaths: [
          ElementAssets.defensivo,
          ElementAssets.raio,
          ElementAssets.agua,
        ],
        edition: 'Piratas de Fycol',
        isReaction: true,
        ownedCopies: 4,
        sellValueCoins: 30,
        description:
            'Feitiço de Reação instantânea. Ative durante o turno adversário para anular até 2d6 de dano direto.',
        keywords: [
          CardKeywordBadge(label: 'REACTION', accentColor: Color(0xFF54C2FF)),
          CardKeywordBadge(label: 'Luz', accentColor: Color(0xFFFFFFFF)),
          CardKeywordBadge(
            label: 'Piratas de Fycol',
            accentColor: Color(0xFF8CE0FF),
          ),
        ],
      ),
      const DeckCatalogCard(
        id: 'torre_estrela',
        name: 'Torre Estrela',
        manaCost: 4,
        cycleTurns: 2,
        waitTurns: 2,
        damageText: '—',
        lifeText: '5 PV',
        statChipText: 'FIELD',
        statChipColor: Color(0xFFB8A6E8),
        rank: DeckCardRank.platinum,
        cardType: DeckCardType.field,
        element: 'Mágico',
        elementAssetPaths: [
          ElementAssets.noturno,
          ElementAssets.infinito,
          ElementAssets.abismo,
        ],
        edition: 'Demon Lord',
        isReaction: false,
        ownedCopies: 1,
        sellValueCoins: 80,
        description:
            'Carta de Campo. Enquanto ativa, reduz em 1 o Wait (W) de todas as magias e tropas arcanas.',
        keywords: [
          CardKeywordBadge(label: 'FIELD', accentColor: Color(0xFFB8A6E8)),
          CardKeywordBadge(label: 'Magia', accentColor: Color(0xFFE35BC0)),
          CardKeywordBadge(label: 'Demon Lord', accentColor: Color(0xFFFF6B81)),
        ],
      ),
      const DeckCatalogCard(
        id: 'peca_mecanica',
        name: 'Peça Mecânica',
        manaCost: 1,
        cycleTurns: 1,
        waitTurns: 1,
        damageText: '1d6',
        lifeText: '1 PV',
        statChipText: '1d6',
        statChipColor: Color(0xFF33E8B2),
        rank: DeckCardRank.bronze,
        cardType: DeckCardType.tropaEnviada,
        element: 'Raio',
        elementAssetPaths: [
          ElementAssets.tempo,
          ElementAssets.raio,
          ElementAssets.gelo,
        ],
        edition: 'Mecans',
        isReaction: false,
        ownedCopies: 3,
        sellValueCoins: 25,
        description:
            'Tropa Enviada ágil de baixo custo. Ideal para pressionar cedo e engatilhar combinações de Mecans.',
        keywords: [
          CardKeywordBadge(label: 'ENVIADA', accentColor: Color(0xFF33E8B2)),
          CardKeywordBadge(label: 'Raio', accentColor: Color(0xFFD6B85A)),
          CardKeywordBadge(label: 'Mecans', accentColor: Color(0xFF54C2FF)),
        ],
      ),
      //? Página 2 do Grimório — 8 cartas variadas adicionais (total: 16 cartas)
      const DeckCatalogCard(
        id: 'corsario_fycol',
        name: 'Corsário Fycol',
        manaCost: 2,
        cycleTurns: 1,
        waitTurns: 1,
        damageText: '2d6',
        lifeText: '2 PV',
        statChipText: '2d6',
        statChipColor: Color(0xFF54C2FF),
        rank: DeckCardRank.silver,
        cardType: DeckCardType.tropaEnviada,
        element: 'Água',
        elementAssetPaths: [
          ElementAssets.agua,
          ElementAssets.vento,
        ],
        edition: 'Piratas de Fycol',
        isReaction: false,
        ownedCopies: 3,
        sellValueCoins: 35,
        description:
            'Navegador veloz dos mares estelares. Ao entrar na frente de batalha, compra 1 carta caso haja aliado de Água.',
        keywords: [
          CardKeywordBadge(label: 'ENVIADA', accentColor: Color(0xFF54C2FF)),
          CardKeywordBadge(label: 'Água', accentColor: Color(0xFF8CE0FF)),
          CardKeywordBadge(
            label: 'Piratas de Fycol',
            accentColor: Color(0xFFFFE169),
          ),
        ],
      ),
      const DeckCatalogCard(
        id: 'vento_celeste',
        name: 'Vento Celeste',
        manaCost: 2,
        cycleTurns: 1,
        waitTurns: 0,
        damageText: '—',
        lifeText: '+2 PV',
        statChipText: 'REAC',
        statChipColor: Color(0xFFA8E6FF),
        rank: DeckCardRank.bronze,
        cardType: DeckCardType.spell,
        element: 'Vento',
        elementAssetPaths: [
          ElementAssets.vento,
          ElementAssets.cura,
        ],
        edition: 'Fênix',
        isReaction: true,
        ownedCopies: 3,
        sellValueCoins: 30,
        description:
            'Feitiço de Reação aéreo. Reposiciona uma tropa aliada e restaura 2 PV no instante do ataque inimigo.',
        keywords: [
          CardKeywordBadge(label: 'REACTION', accentColor: Color(0xFFA8E6FF)),
          CardKeywordBadge(label: 'Vento', accentColor: Color(0xFF8CE0FF)),
          CardKeywordBadge(label: 'Fênix', accentColor: Color(0xFFFFE169)),
        ],
      ),
      const DeckCatalogCard(
        id: 'lanca_glacial',
        name: 'Lança Glacial',
        manaCost: 3,
        cycleTurns: 2,
        waitTurns: 1,
        damageText: '2d6+1',
        lifeText: '2 PV',
        statChipText: '+2d6',
        statChipColor: Color(0xFF8CE0FF),
        rank: DeckCardRank.gold,
        cardType: DeckCardType.equip,
        element: 'Gelo',
        elementAssetPaths: [
          ElementAssets.gelo,
          ElementAssets.combate,
        ],
        edition: 'The Stones',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 55,
        description:
            'Arma cristalina de geada eterna. Concede +2d6 ao portador e atrasa em +1 Wait (W) a tropa atingida.',
        keywords: [
          CardKeywordBadge(label: 'EQUIP', accentColor: Color(0xFF8CE0FF)),
          CardKeywordBadge(label: 'Gelo', accentColor: Color(0xFF54C2FF)),
          CardKeywordBadge(label: 'The Stones', accentColor: Color(0xFFB8A6E8)),
        ],
      ),
      const DeckCatalogCard(
        id: 'paladino_aurora',
        name: 'Paladino Aurora',
        manaCost: 4,
        cycleTurns: 2,
        waitTurns: 1,
        damageText: '2d6',
        lifeText: '4 PV',
        statChipText: '4 PV',
        statChipColor: Color(0xFF4DFFBE),
        rank: DeckCardRank.platinum,
        cardType: DeckCardType.tropaInvocada,
        element: 'Cura',
        elementAssetPaths: [
          ElementAssets.cura,
          ElementAssets.luz,
          ElementAssets.defensivo,
        ],
        edition: 'The Staff',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 65,
        description:
            'Defensor radiante da aurora. Restaura 1 PV ao jogador no início de cada Ciclo enquanto estiver em campo.',
        keywords: [
          CardKeywordBadge(label: 'CURA', accentColor: Color(0xFF4DFFBE)),
          CardKeywordBadge(label: 'Luz', accentColor: Color(0xFFFFFFFF)),
          CardKeywordBadge(label: 'The Staff', accentColor: Color(0xFFFFE169)),
        ],
      ),
      const DeckCatalogCard(
        id: 'senhor_abismo',
        name: 'Senhor Abismo',
        manaCost: 6,
        cycleTurns: 3,
        waitTurns: 2,
        damageText: '4d6',
        lifeText: '5 PV',
        statChipText: '1VB',
        statChipColor: Color(0xFFE35BC0),
        rank: DeckCardRank.rainbow,
        cardType: DeckCardType.onePerBattle,
        element: 'Abismo',
        elementAssetPaths: [
          ElementAssets.abismo,
          ElementAssets.noturno,
          ElementAssets.primordial,
        ],
        edition: 'Demon Lord',
        isReaction: false,
        ownedCopies: 1,
        sellValueCoins: 140,
        description:
            'Entidade suprema 1VB. Ao ser invocado, consome sombras do tabuleiro para causar 4d6 de dano abissal em área.',
        keywords: [
          CardKeywordBadge(label: '1VB', accentColor: Color(0xFFE35BC0)),
          CardKeywordBadge(label: 'Abismo', accentColor: Color(0xFF9D4EDD)),
          CardKeywordBadge(label: 'Demon Lord', accentColor: Color(0xFFFF6B81)),
        ],
      ),
      const DeckCatalogCard(
        id: 'cavaleiro_noturno',
        name: 'Cavaleiro Noturno',
        manaCost: 3,
        cycleTurns: 2,
        waitTurns: 1,
        damageText: '2d6',
        lifeText: '3 PV',
        statChipText: '2d6',
        statChipColor: Color(0xFFE09A6A),
        rank: DeckCardRank.gold,
        cardType: DeckCardType.tropaInvocada,
        element: 'Montaria',
        elementAssetPaths: [
          ElementAssets.montaria,
          ElementAssets.noturno,
        ],
        edition: 'Rosas de Ferro',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 50,
        description:
            'Ginete de armadura lunar. Avança duas casas no turno de invocação e ignora penalidades de terreno.',
        keywords: [
          CardKeywordBadge(label: 'MONTARIA', accentColor: Color(0xFFE09A6A)),
          CardKeywordBadge(label: 'Noturno', accentColor: Color(0xFF8B6BC4)),
          CardKeywordBadge(
            label: 'Rosas de Ferro',
            accentColor: Color(0xFFFF8599),
          ),
        ],
      ),
      const DeckCatalogCard(
        id: 'relogio_infinito',
        name: 'Relógio Infinito',
        manaCost: 5,
        cycleTurns: 3,
        waitTurns: 2,
        damageText: '—',
        lifeText: '4 PV',
        statChipText: 'FIELD',
        statChipColor: Color(0xFF72EFDD),
        rank: DeckCardRank.platinum,
        cardType: DeckCardType.field,
        element: 'Infinito',
        elementAssetPaths: [
          ElementAssets.infinito,
          ElementAssets.tempo,
          ElementAssets.arcano,
        ],
        edition: 'Mecans',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 75,
        description:
            'Campo cronomântico. Permite repetir uma rolagem de Dado por Ciclo quando o jogador ativa DUB.',
        keywords: [
          CardKeywordBadge(label: 'FIELD', accentColor: Color(0xFF72EFDD)),
          CardKeywordBadge(label: 'Infinito', accentColor: Color(0xFF24E5B2)),
          CardKeywordBadge(label: 'Mecans', accentColor: Color(0xFF54C2FF)),
        ],
      ),
      const DeckCatalogCard(
        id: 'colosso_primordial',
        name: 'Colosso Primordial',
        manaCost: 5,
        cycleTurns: 3,
        waitTurns: 2,
        damageText: '3d6',
        lifeText: '6 PV',
        statChipText: '6 PV',
        statChipColor: Color(0xFFC7C0DA),
        rank: DeckCardRank.silver,
        cardType: DeckCardType.build,
        element: 'Primordial',
        elementAssetPaths: [
          ElementAssets.primordial,
          ElementAssets.terra,
          ElementAssets.defensivo,
        ],
        edition: 'The Stones',
        isReaction: false,
        ownedCopies: 2,
        sellValueCoins: 60,
        description:
            'Monólito ancestral de pedra viva. Bloqueia avanço inimigo e contra-ataca com 3d6 quando sofre dano.',
        keywords: [
          CardKeywordBadge(label: 'BUILD', accentColor: Color(0xFFC7C0DA)),
          CardKeywordBadge(label: 'Primordial', accentColor: Color(0xFFB8A6E8)),
          CardKeywordBadge(label: 'The Stones', accentColor: Color(0xFF54C2FF)),
        ],
      ),
    ];
  }

  static List<SavedDeckEntry> _buildInitialDecks() {
    return [
      const SavedDeckEntry(
        id: 'temporal-control',
        name: 'Controle Temporal',
        mode: DeckFormatMode.bullet,
        gameMode: GameMode.classic,
        elementAssetPath: ElementAssets.tempo,
        cardIds: [
          'fenix_solar',
          'fenix_solar',
          'fenix_solar',
          'guardiao',
          'guardiao',
          'muralha_jade',
          'muralha_jade',
          'cajado_real',
          'rosa_ferro',
          'rosa_ferro',
          'escudo_reacao',
          'escudo_reacao',
        ],
      ),
      const SavedDeckEntry(
        id: 'solar-phoenix',
        name: 'Fênix Veloz',
        mode: DeckFormatMode.rapid,
        gameMode: GameMode.ranked,
        elementAssetPath: ElementAssets.fogo,
        cardIds: [
          'fenix_solar',
          'fenix_solar',
          'fenix_solar',
          'guardiao',
          'guardiao',
          'muralha_jade',
          'muralha_jade',
          'cajado_real',
          'rosa_ferro',
          'rosa_ferro',
          'rosa_ferro',
          'escudo_reacao',
          'escudo_reacao',
          'escudo_reacao',
          'torre_estrela',
          'peca_mecanica',
          'peca_mecanica',
          'peca_mecanica',
          'vento_celeste',
          'vento_celeste',
        ],
        archetypeId: 'cajado_profecia',
      ),
      const SavedDeckEntry(
        id: 'abyss-dub',
        name: 'Abismo DUB',
        mode: DeckFormatMode.custom,
        gameMode: GameMode.custom,
        elementAssetPath: ElementAssets.abismo,
        cardIds: [
          'senhor_abismo',
          'torre_estrela',
          'cavaleiro_noturno',
          'cavaleiro_noturno',
          'relogio_infinito',
          'relogio_infinito',
          'colosso_primordial',
          'colosso_primordial',
          'corsario_fycol',
          'corsario_fycol',
          'escudo_reacao',
          'escudo_reacao',
          'escudo_reacao',
          'rosa_ferro',
          'rosa_ferro',
          'rosa_ferro',
          'lanca_glacial',
          'lanca_glacial',
          'paladino_aurora',
          'paladino_aurora',
        ],
        archetypeId: 'bota_manilyon',
      ),
    ];
  }
}
