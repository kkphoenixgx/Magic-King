import 'package:flutter/foundation.dart';
import 'package:magic_king/core/game_mode.dart';

/// Manifesto imutável dos assets visuais pertencentes ao adversário da partida.
///
/// Centraliza avatar, verso de carta, medalhões de elementos e artes de cartas
/// para pré-carregamento controlado na entrada da `FieldScreen` e evicção
/// imediata ao encerrar a batalha.
@immutable
class EnemyAssetManifest {
  final String opponentName;
  final String opponentDivision;
  final String avatarAssetPath;
  final String cardBackAssetPath;
  final List<String> elementAssetPaths;
  final List<String> cardArtAssetPaths;

  const EnemyAssetManifest({
    required this.opponentName,
    required this.opponentDivision,
    required this.avatarAssetPath,
    required this.cardBackAssetPath,
    required this.elementAssetPaths,
    required this.cardArtAssetPaths,
  });

  /// Retorna todos os caminhos de assets do inimigo sem duplicatas e preservando
  /// a ordem de declaração.
  List<String> get allAssetPaths {
    final seen = <String>{};
    final ordered = <String>[];

    void addIfValid(String path) {
      if (path.isNotEmpty && seen.add(path)) {
        ordered.add(path);
      }
    }

    addIfValid(avatarAssetPath);
    addIfValid(cardBackAssetPath);
    for (final path in elementAssetPaths) {
      addIfValid(path);
    }
    for (final path in cardArtAssetPaths) {
      addIfValid(path);
    }

    return List<String>.unmodifiable(ordered);
  }

  /// Cria um manifesto de demonstração com assets reais do projeto para o modo
  /// de jogo informado.
  factory EnemyAssetManifest.sampleForMode(
    GameMode mode, {
    String opponentName = 'Kaelen',
  }) {
    final division = switch (mode) {
      GameMode.classic => 'Duelista Prata I',
      GameMode.story => 'Guardião da Torre',
      GameMode.ranked => 'Ouro II · 1.480 LP',
      GameMode.custom => 'Sala Privada',
    };

    return EnemyAssetManifest(
      opponentName: opponentName,
      opponentDivision: division,
      avatarAssetPath: 'assets/images/magic_king_logo.png',
      cardBackAssetPath: 'assets/images/welcome_card.png',
      elementAssetPaths: const [
        'assets/images/elements/abismo.png',
        'assets/images/elements/fogo.png',
        'assets/images/elements/tempo.png',
      ],
      cardArtAssetPaths: const [
        'assets/images/welcome_card.png',
        'assets/images/elements/abismo.png',
        'assets/images/elements/tempo.png',
      ],
    );
  }
}

/// Contrato explícito do cache dedicado aos assets do adversário em batalha.
abstract interface class IEnemyAssetCache {
  bool get isLoaded;
  int get cachedAssetCount;
  Set<String> get cachedKeys;
  EnemyAssetManifest? get activeManifest;

  Future<void> preloadEnemyBundle(
    EnemyAssetManifest manifest,
    Future<void> Function(String assetPath) loader,
  );
  bool hasAsset(String assetPath);
  void evictAll(void Function(Iterable<String> keys) evictor);
}

/// Implementação em memória do contrato [IEnemyAssetCache] para rastrear e
/// limpar deterministicamente os assets do inimigo ao sair da arena.
class EnemyAssetCache implements IEnemyAssetCache {
  final Set<String> _cachedKeys = <String>{};
  EnemyAssetManifest? _activeManifest;
  bool _isLoaded = false;
  int _epoch = 0;

  @override
  bool get isLoaded => _isLoaded;

  @override
  int get cachedAssetCount => _cachedKeys.length;

  @override
  Set<String> get cachedKeys => Set<String>.unmodifiable(_cachedKeys);

  @override
  EnemyAssetManifest? get activeManifest => _activeManifest;

  @override
  Future<void> preloadEnemyBundle(
    EnemyAssetManifest manifest,
    Future<void> Function(String assetPath) loader,
  ) async {
    final runEpoch = ++_epoch;
    _cachedKeys.clear();
    _activeManifest = manifest;
    _isLoaded = false;

    try {
      await Future.wait(
        manifest.allAssetPaths.map((assetPath) async {
          await loader(assetPath);
          if (runEpoch != _epoch) return;
          _cachedKeys.add(assetPath);
        }),
      );

      if (runEpoch != _epoch) return;
      _isLoaded = true;
    } catch (_) {
      if (runEpoch == _epoch) {
        _cachedKeys.clear();
        _isLoaded = false;
      }
      rethrow;
    }
  }

  @override
  bool hasAsset(String assetPath) => _cachedKeys.contains(assetPath);

  @override
  void evictAll(void Function(Iterable<String> keys) evictor) {
    _epoch++;
    final keysToEvict = List<String>.of(_cachedKeys);
    _cachedKeys.clear();
    _activeManifest = null;
    _isLoaded = false;

    if (keysToEvict.isNotEmpty) {
      evictor(keysToEvict);
    }
  }
}
