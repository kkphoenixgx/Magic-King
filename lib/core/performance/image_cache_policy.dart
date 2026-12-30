import 'dart:async';

import 'package:flutter/painting.dart';

/// Contrato explícito da política de cache e decodificação de imagens.
abstract interface class IImageCachePolicy {
  void applyLobbyBudget();
  void applyBattleBudget();
  void evictAssetPaths(Iterable<String> assetPaths);
  int bucketDimension(double logicalPixels, double devicePixelRatio);
  ImageProvider<Object> resizedAssetProvider(
    String assetPath, {
    required double logicalWidth,
    required double devicePixelRatio,
  });
}

/// Política padrão de orçamento de `ImageCache` e buckets de decodificação
/// para manter consumo de memória controlado entre Lobby e Batalha.
class ImageCachePolicy implements IImageCachePolicy {
  static const int lobbyMaximumSize = 120;
  static const int lobbyMaximumSizeBytes = 48 << 20;
  static const int battleMaximumSize = 48;
  static const int battleMaximumSizeBytes = 16 << 20;

  static const List<int> dimensionBuckets = [
    64,
    128,
    256,
    384,
    512,
    768,
    1024,
    1376,
  ];

  final ImageCache Function() _cacheResolver;

  ImageCachePolicy({
    ImageCache Function()? cacheResolver,
  }) : _cacheResolver = cacheResolver ?? _defaultCacheResolver;

  static ImageCache _defaultCacheResolver() => PaintingBinding.instance.imageCache;

  /// Aplica o orçamento de cache para telas de Lobby/Menus (120 entradas, 48 MiB).
  @override
  void applyLobbyBudget() {
    final cache = _cacheResolver();
    cache.maximumSize = lobbyMaximumSize;
    cache.maximumSizeBytes = lobbyMaximumSizeBytes;
  }

  /// Aplica o orçamento enxuto de Batalha (48 entradas, 16 MiB) e limpa caches.
  @override
  void applyBattleBudget() {
    final cache = _cacheResolver();
    cache.maximumSize = battleMaximumSize;
    cache.maximumSizeBytes = battleMaximumSizeBytes;
    cache.clear();
    cache.clearLiveImages();
  }

  /// Remove do cache as imagens originais e variações redimensionadas dos assets.
  @override
  void evictAssetPaths(Iterable<String> assetPaths) {
    final cache = _cacheResolver();
    for (final assetPath in assetPaths) {
      final normalizedPath = assetPath.trim();
      if (normalizedPath.isEmpty) continue;
      final baseProvider = AssetImage(normalizedPath);
      unawaited(baseProvider.evict(cache: cache).catchError((_) => false));
      for (final bucket in dimensionBuckets) {
        final resizedProvider = ResizeImage(baseProvider, width: bucket);
        unawaited(
          resizedProvider.evict(cache: cache).catchError((_) => false),
        );
      }
    }
  }

  /// Arredonda a dimensão física desejada para o menor bucket suportado.
  @override
  int bucketDimension(double logicalPixels, double devicePixelRatio) {
    if (logicalPixels.isNaN ||
        devicePixelRatio.isNaN ||
        logicalPixels <= 0 ||
        devicePixelRatio <= 0) {
      return dimensionBuckets.first;
    }

    if (logicalPixels.isInfinite || devicePixelRatio.isInfinite) {
      return dimensionBuckets.last;
    }

    final physicalRaw = logicalPixels * devicePixelRatio;
    if (!physicalRaw.isFinite || physicalRaw > dimensionBuckets.last) {
      return dimensionBuckets.last;
    }

    final physicalPixels = physicalRaw.ceil();
    for (final bucket in dimensionBuckets) {
      if (physicalPixels <= bucket) {
        return bucket;
      }
    }
    return dimensionBuckets.last;
  }

  /// Retorna um [ImageProvider] com decodificação limitada ao bucket da largura.
  @override
  ImageProvider<Object> resizedAssetProvider(
    String assetPath, {
    required double logicalWidth,
    required double devicePixelRatio,
  }) {
    final bucketWidth = bucketDimension(logicalWidth, devicePixelRatio);
    return ResizeImage.resizeIfNeeded(
      bucketWidth,
      null,
      AssetImage(assetPath),
    );
  }
}
