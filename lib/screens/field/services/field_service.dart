import 'package:flutter/foundation.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/performance/image_cache_policy.dart';
import 'package:magic_king/screens/field/services/enemy_asset_cache.dart';

/// Estados selados da sequência isolada de inicialização da `FieldScreen`.
sealed class FieldLoadState {
  const FieldLoadState();

  /// Progresso normalizado (`0.0..1.0`) da etapa atual.
  double get progress;

  /// Mensagem amigável exibida no partial de carregamento da arena.
  String get label;
}

/// Etapa 1: limpa cache de lobby e reduz o orçamento de memória para batalha.
final class FieldUnloadingLobby extends FieldLoadState {
  const FieldUnloadingLobby();

  @override
  double get progress => 0.15;

  @override
  String get label => 'Liberando memória do lobby...';
}

/// Etapa 2: inicializa e pré-carrega os assets visuais do campo `D × B × Q`.
final class FieldLoadingArena extends FieldLoadState {
  const FieldLoadingArena();

  @override
  double get progress => 0.42;

  @override
  String get label => 'Inicializando tabuleiro D × B × Q...';
}

/// Etapa 3: prepara os assets do deck do jogador e do Ciclo Temporal.
final class FieldLoadingPlayerDeck extends FieldLoadState {
  const FieldLoadingPlayerDeck();

  @override
  double get progress => 0.68;

  @override
  String get label => 'Preparando deck e Ciclo Temporal...';
}

/// Etapa 4: popula o cache dedicado dos assets do adversário da partida.
final class FieldLoadingEnemyAssets extends FieldLoadState {
  const FieldLoadingEnemyAssets();

  @override
  double get progress => 0.88;

  @override
  String get label => 'Cacheando assets do adversário...';
}

/// Etapa 5: arena totalmente carregada e pronta para renderizar o combate.
final class FieldReady extends FieldLoadState {
  const FieldReady();

  @override
  double get progress => 1.0;

  @override
  String get label => 'Arena pronta!';
}

/// Estado de erro caso ocorra falha irrecuperável na carga da partida.
final class FieldLoadError extends FieldLoadState {
  final String message;

  const FieldLoadError(this.message);

  @override
  double get progress => 0.0;

  @override
  String get label => message;
}

/// Contrato explícito do service responsável pelo ciclo de vida isolado e
/// cache de batalha da `FieldScreen`.
abstract interface class IFieldService implements Listenable {
  GameMode get mode;
  String get opponentName;
  FieldLoadState get loadState;
  double get progress;
  String get statusMessage;
  bool get isReady;
  bool get hasReleasedResources;
  EnemyAssetManifest get enemyManifest;
  IEnemyAssetCache get enemyCache;
  IImageCachePolicy get imageCachePolicy;
  List<String> get arenaAssetPaths;

  Future<void> initializeMatch({
    required Future<void> Function(String assetPath) precacheAsset,
  });
  void releaseMatchResources({bool notify = true});
  void dispose();
}

/// Implementação padrão de [IFieldService] que isola a arena do lobby:
/// 1. Reduz o orçamento de `ImageCache` e limpa telas do lobby;
/// 2. Pré-carrega assets da arena, deck do jogador e bundle do adversário;
/// 3. Ao sair da arena, evicta o cache do inimigo e restaura o orçamento de lobby.
class FieldService extends ChangeNotifier implements IFieldService {
  /// Arena oficial para partidas Rankeadas (Pergaminho Limpo sem props chumbados).
  static const String rankedArenaAssetPath =
      'assets/images/battlefield_arena_bg_clean.jpg';

  /// Arena oficial para partidas Clássicas, História e Custom (Observatório limpo).
  static const String classicArenaAssetPath =
      'assets/images/battlefield_arena_observatory_clean.jpg';

  /// Arte padrão de fallback da frente de cartas.
  static const String cardFrontPlaceholderAssetPath =
      'assets/images/cards/frente/placeholder.png';

  /// Arte padrão de fallback do verso de cartas.
  static const String cardBackPlaceholderAssetPath =
      'assets/images/cards/fundo/placeholder_fundo.png';

  static const List<String> _defaultPlayerDeckAssetPaths = [
    'assets/images/welcome_card.png',
    'assets/images/elements/tempo.png',
    'assets/images/elements/luz.png',
  ];

  @override
  final GameMode mode;

  @override
  final String opponentName;

  @override
  final EnemyAssetManifest enemyManifest;

  @override
  final IEnemyAssetCache enemyCache;

  final IImageCachePolicy _imageCachePolicy;
  final Duration stepDelay;

  FieldLoadState _loadState = const FieldUnloadingLobby();
  bool _hasReleasedResources = false;
  bool _isInitializing = false;
  bool _isDisposed = false;

  FieldService({
    required this.mode,
    this.opponentName = 'Kaelen',
    IEnemyAssetCache? enemyCache,
    IImageCachePolicy? imageCachePolicy,
    EnemyAssetManifest? enemyManifest,
    this.stepDelay = const Duration(milliseconds: 120),
  })  : enemyCache = enemyCache ?? EnemyAssetCache(),
        _imageCachePolicy =
            imageCachePolicy ?? AppServices.instance.imageCachePolicy,
        enemyManifest = enemyManifest ??
            EnemyAssetManifest.sampleForMode(
              mode,
              opponentName: opponentName,
            );

  @override
  FieldLoadState get loadState => _loadState;

  @override
  double get progress => _loadState.progress;

  @override
  String get statusMessage => _loadState.label;

  @override
  bool get isReady => _loadState is FieldReady;

  @override
  bool get hasReleasedResources => _hasReleasedResources;

  @override
  IImageCachePolicy get imageCachePolicy => _imageCachePolicy;

  @override
  List<String> get arenaAssetPaths => List<String>.unmodifiable([
        mode == GameMode.ranked
            ? rankedArenaAssetPath
            : classicArenaAssetPath,
        cardFrontPlaceholderAssetPath,
        cardBackPlaceholderAssetPath,
      ]);

  @override
  Future<void> initializeMatch({
    required Future<void> Function(String assetPath) precacheAsset,
  }) async {
    if (_isInitializing || _isDisposed || isReady) return;
    _isInitializing = true;
    _hasReleasedResources = false;

    try {
      // Etapa 1: Libera memória de lobby e aplica teto enxuto de batalha.
      _setLoadState(const FieldUnloadingLobby());
      _imageCachePolicy.applyBattleBudget();
      await _pauseStep();
      if (_shouldAbortLoad) return;

      // Etapa 2: Pré-carrega assets essenciais da arena D × B × Q.
      _setLoadState(const FieldLoadingArena());
      await Future.wait(arenaAssetPaths.map(precacheAsset));
      if (_shouldAbortLoad) return;
      await _pauseStep();
      if (_shouldAbortLoad) return;

      // Etapa 3: Pré-carrega assets do deck do jogador e Ciclo Temporal.
      _setLoadState(const FieldLoadingPlayerDeck());
      await Future.wait(_defaultPlayerDeckAssetPaths.map(precacheAsset));
      if (_shouldAbortLoad) return;
      await _pauseStep();
      if (_shouldAbortLoad) return;

      // Etapa 4: Popula o cache dedicado dos assets do adversário.
      _setLoadState(const FieldLoadingEnemyAssets());
      await enemyCache.preloadEnemyBundle(enemyManifest, precacheAsset);
      if (_shouldAbortLoad) return;
      await _pauseStep();
      if (_shouldAbortLoad) return;

      // Etapa 5: Arena pronta para o combate.
      _setLoadState(const FieldReady());
    } catch (error) {
      if (!_isDisposed && !_hasReleasedResources) {
        _setLoadState(FieldLoadError('Erro ao carregar a arena: $error'));
      }
    } finally {
      _isInitializing = false;
    }
  }

  @override
  void releaseMatchResources({bool notify = true}) {
    if (_hasReleasedResources) return;
    _hasReleasedResources = true;

    enemyCache.evictAll(_imageCachePolicy.evictAssetPaths);
    _imageCachePolicy.applyLobbyBudget();

    if (notify && !_isDisposed) {
      notifyListeners();
    }
  }

  bool get _shouldAbortLoad => _isDisposed || _hasReleasedResources;

  Future<void> _pauseStep() async {
    if (stepDelay > Duration.zero) {
      await Future<void>.delayed(stepDelay);
    }
  }

  void _setLoadState(FieldLoadState next) {
    if (_isDisposed) return;
    _loadState = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    releaseMatchResources(notify: false);
    super.dispose();
  }
}
