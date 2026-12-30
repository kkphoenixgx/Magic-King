import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Resultado confirmado pelo usuário no pop-up de seleção de modo e deck.
class SelectModeResult {
  final GameMode mode;
  final HomeMatchFormat format;
  final HomeDeckSummary deck;

  const SelectModeResult({
    required this.mode,
    required this.format,
    required this.deck,
  });
}

/// Contrato explícito do service do pop-up `SelectModePopUp`.
abstract interface class ISelectModePopUpService implements Listenable {
  GameMode get selectedMode;
  HomeMatchFormat get selectedFormat;
  List<HomeDeckSummary> get decks;
  HomeDeckSummary get selectedDeck;
  String get rankedDivisionLabel;
  String get rankedLpLabel;

  void selectMode(GameMode mode);
  void selectFormat(HomeMatchFormat format);
  void selectDeckById(String deckId);
  SelectModeResult buildResult();
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [ISelectModePopUpService].
class SelectModePopUpService extends ChangeNotifier
    implements ISelectModePopUpService {
  final List<HomeDeckSummary> _decks;
  @override
  final String rankedDivisionLabel;
  @override
  final String rankedLpLabel;

  GameMode _selectedMode;
  HomeMatchFormat _selectedFormat;
  int _selectedDeckIndex;

  SelectModePopUpService({
    GameMode initialMode = GameMode.classic,
    HomeMatchFormat initialFormat = HomeMatchFormat.bullet,
    List<HomeDeckSummary>? decks,
    int initialDeckIndex = 0,
    this.rankedDivisionLabel = 'OURO II',
    this.rankedLpLabel = '1,420 / 1,600 LP',
  })  : _selectedMode =
            initialMode == GameMode.ranked ? GameMode.ranked : GameMode.classic,
        _selectedFormat = initialFormat,
        _decks = List<HomeDeckSummary>.unmodifiable(decks ?? _defaultDecks),
        _selectedDeckIndex = initialDeckIndex;

  static const List<HomeDeckSummary> _defaultDecks = [
    HomeDeckSummary(
      id: 'rei-temporal',
      name: 'Rei Temporal',
      archetype: 'Cajado Profecia',
      cardCount: 12,
    ),
    HomeDeckSummary(
      id: 'fenix-veloz',
      name: 'Fênix Veloz',
      archetype: 'Fogo / Tempo',
      cardCount: 12,
    ),
    HomeDeckSummary(
      id: 'rosas-ferro',
      name: 'Rosas Ferro',
      archetype: 'Rapid · Controle',
      cardCount: 20,
    ),
  ];

  @override
  GameMode get selectedMode => _selectedMode;

  @override
  HomeMatchFormat get selectedFormat => _selectedFormat;

  @override
  List<HomeDeckSummary> get decks => _decks;

  @override
  HomeDeckSummary get selectedDeck => _decks[_selectedDeckIndex];

  @override
  void selectMode(GameMode mode) {
    if (mode != GameMode.classic && mode != GameMode.ranked) return;
    if (_selectedMode == mode) return;
    _selectedMode = mode;
    notifyListeners();
  }

  @override
  void selectFormat(HomeMatchFormat format) {
    if (_selectedFormat == format) return;
    _selectedFormat = format;
    notifyListeners();
  }

  @override
  void selectDeckById(String deckId) {
    final index = _decks.indexWhere((deck) => deck.id == deckId);
    if (index == -1 || index == _selectedDeckIndex) return;
    _selectedDeckIndex = index;
    notifyListeners();
  }

  @override
  SelectModeResult buildResult() {
    return SelectModeResult(
      mode: _selectedMode,
      format: _selectedFormat,
      deck: selectedDeck,
    );
  }
}
