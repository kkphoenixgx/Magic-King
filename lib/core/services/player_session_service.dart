import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';

/// Registro imutável de um deck do jogador com vínculo explícito de modo e formato.
@immutable
class PlayerDeckRecord {
  final String id;
  final String name;
  final String archetype;
  final GameMode mode;
  final MatchFormat format;
  final int cardCount;
  final bool hasSubdeck;
  final List<String> _elementAssetPaths;

  /// Lista imutável de caminhos dos assets de elementos associados ao deck.
  ///
  /// Para instâncias `const`, recomenda-se fornecer também uma lista `const`.
  List<String> get elementAssetPaths =>
      List<String>.unmodifiable(_elementAssetPaths);

  const PlayerDeckRecord({
    required this.id,
    required this.name,
    required this.archetype,
    required this.mode,
    required this.format,
    required this.cardCount,
    this.hasSubdeck = false,
    this._elementAssetPaths = const [
      'assets/images/elements/tempo.png',
      'assets/images/elements/arcano.png',
      'assets/images/elements/magico.png',
    ],
  });

  /// Selo curto de quantidade de cartas (ex.: `×12`).
  String get countBadge => '×$cardCount';

  /// Cria uma cópia imutável alterando apenas os campos informados.
  PlayerDeckRecord copyWith({
    String? id,
    String? name,
    String? archetype,
    GameMode? mode,
    MatchFormat? format,
    int? cardCount,
    bool? hasSubdeck,
    List<String>? elementAssetPaths,
  }) {
    return PlayerDeckRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      archetype: archetype ?? this.archetype,
      mode: mode ?? this.mode,
      format: format ?? this.format,
      cardCount: cardCount ?? this.cardCount,
      hasSubdeck: hasSubdeck ?? this.hasSubdeck,
      elementAssetPaths: List<String>.unmodifiable(
        elementAssetPaths ?? _elementAssetPaths,
      ),
    );
  }
}

/// Contrato explícito da sessão compartilhada de modo, formato e decks do jogador.
abstract interface class IPlayerSessionService implements Listenable {
  GameMode get selectedMode;
  MatchFormat get selectedFormat;
  String get selectedDeckId;
  List<PlayerDeckRecord> get decks;
  PlayerDeckRecord get selectedDeck;

  void selectMode(GameMode mode);
  void selectFormat(MatchFormat format);
  void selectDeckById(String deckId);
  void upsertDeck(PlayerDeckRecord deck);
  void dispose();
}

/// Implementação em memória (Fase 1) da sessão central do jogador.
///
/// Aplica a regra A3: cada deck grava seu [GameMode] e [MatchFormat],
/// sincronizando ambos automaticamente ao selecionar um deck.
class PlayerSessionService extends ChangeNotifier
    implements IPlayerSessionService {
  static const List<PlayerDeckRecord> defaultDecks = [
    PlayerDeckRecord(
      id: 'temporal-control',
      name: 'Controle Temporal',
      archetype: 'Cajado Profecia',
      mode: GameMode.classic,
      format: MatchFormat.bullet,
      cardCount: 12,
      hasSubdeck: true,
      elementAssetPaths: [
        'assets/images/elements/tempo.png',
        'assets/images/elements/arcano.png',
        'assets/images/elements/magico.png',
      ],
    ),
    PlayerDeckRecord(
      id: 'solar-phoenix',
      name: 'Fênix Veloz',
      archetype: 'Fogo / Velocidade',
      mode: GameMode.ranked,
      format: MatchFormat.rapid,
      cardCount: 20,
      elementAssetPaths: [
        'assets/images/elements/fogo.png',
        'assets/images/elements/luz.png',
        'assets/images/elements/vento.png',
      ],
    ),
    PlayerDeckRecord(
      id: 'abyss-dub',
      name: 'Abismo DUB',
      archetype: 'Abismo · Controle',
      mode: GameMode.custom,
      format: MatchFormat.custom,
      cardCount: 40,
      elementAssetPaths: [
        'assets/images/elements/abismo.png',
        'assets/images/elements/noturno.png',
        'assets/images/elements/primordial.png',
      ],
    ),
    PlayerDeckRecord(
      id: 'story-vanguard',
      name: 'Vanguarda do Tempo',
      archetype: 'Campanha · Equilíbrio',
      mode: GameMode.story,
      format: MatchFormat.normal,
      cardCount: 25,
      elementAssetPaths: [
        'assets/images/elements/tempo.png',
        'assets/images/elements/defensivo.png',
        'assets/images/elements/cura.png',
      ],
    ),
  ];

  final List<PlayerDeckRecord> _decks;
  late String _selectedDeckId;
  late GameMode _selectedMode;
  late MatchFormat _selectedFormat;
  bool _isDisposed = false;

  PlayerSessionService({
    List<PlayerDeckRecord>? initialDecks,
    GameMode? initialMode,
    MatchFormat? initialFormat,
    String? initialDeckId,
  }) : _decks = (initialDecks == null || initialDecks.isEmpty
                ? defaultDecks
                : initialDecks)
            .map(_freezeDeck)
            .toList() {
    final resolvedDeck = initialDeckId == null
        ? _decks.first
        : _decks.firstWhere(
            (deck) => deck.id == initialDeckId,
            orElse: () => _decks.first,
          );
    _selectedDeckId = resolvedDeck.id;
    _selectedMode = initialMode ?? resolvedDeck.mode;
    _selectedFormat = initialFormat ?? resolvedDeck.format;
  }

  static PlayerDeckRecord _freezeDeck(PlayerDeckRecord deck) {
    return deck.copyWith(
      elementAssetPaths: List<String>.unmodifiable(deck.elementAssetPaths),
    );
  }

  @override
  GameMode get selectedMode => _selectedMode;

  @override
  MatchFormat get selectedFormat => _selectedFormat;

  @override
  String get selectedDeckId => _selectedDeckId;

  @override
  List<PlayerDeckRecord> get decks => List<PlayerDeckRecord>.unmodifiable(_decks);

  @override
  PlayerDeckRecord get selectedDeck => _decks.firstWhere(
        (deck) => deck.id == _selectedDeckId,
        orElse: () => _decks.first,
      );

  /// Atualiza o modo de partida selecionado sem sobrescrever o catálogo de decks.
  ///
  /// Quando alterna para [GameMode.classic] ou [GameMode.ranked] vindo de
  /// [MatchFormat.custom], normaliza automaticamente para [MatchFormat.normal].
  @override
  void selectMode(GameMode mode) {
    if (_isDisposed) return;
    final normalizedFormat =
        (mode == GameMode.classic || mode == GameMode.ranked) &&
                _selectedFormat == MatchFormat.custom
            ? MatchFormat.normal
            : _selectedFormat;
    if (_selectedMode == mode && _selectedFormat == normalizedFormat) return;
    _selectedMode = mode;
    _selectedFormat = normalizedFormat;
    notifyListeners();
  }

  /// Atualiza o formato de partida selecionado.
  @override
  void selectFormat(MatchFormat format) {
    if (_isDisposed || _selectedFormat == format) return;
    _selectedFormat = format;
    notifyListeners();
  }

  /// Seleciona um deck pelo identificador e sincroniza automaticamente
  /// `selectedMode` e `selectedFormat` com os metadados do deck (Regra A3).
  @override
  void selectDeckById(String deckId) {
    if (_isDisposed) return;
    final index = _decks.indexWhere((deck) => deck.id == deckId);
    if (index == -1) return;

    final deck = _decks[index];
    final unchanged = _selectedDeckId == deck.id &&
        _selectedMode == deck.mode &&
        _selectedFormat == deck.format;
    if (unchanged) return;

    _selectedDeckId = deck.id;
    _selectedMode = deck.mode;
    _selectedFormat = deck.format;
    notifyListeners();
  }

  /// Insere um novo deck ou atualiza um existente pelo `id`.
  ///
  /// Ignora registros com `id` vazio ou contendo apenas espaços.
  /// Se o deck atualizado for o atualmente selecionado, sincroniza modo e formato.
  @override
  void upsertDeck(PlayerDeckRecord deck) {
    if (_isDisposed || deck.id.trim().isEmpty) return;
    final frozenDeck = _freezeDeck(deck);
    final index = _decks.indexWhere((existing) => existing.id == frozenDeck.id);
    if (index == -1) {
      _decks.add(frozenDeck);
    } else {
      _decks[index] = frozenDeck;
      if (_selectedDeckId == frozenDeck.id) {
        _selectedMode = frozenDeck.mode;
        _selectedFormat = frozenDeck.format;
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    super.dispose();
  }
}
