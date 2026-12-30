import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/performance/image_cache_policy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ImageCachePolicy', () {
    late ImageCache fakeCache;
    late ImageCachePolicy policy;

    setUp(() {
      fakeCache = ImageCache();
      policy = ImageCachePolicy(cacheResolver: () => fakeCache);
    });

    test('applyLobbyBudget aplica teto de 120 entradas e 48 MiB', () {
      policy.applyLobbyBudget();

      expect(fakeCache.maximumSize, ImageCachePolicy.lobbyMaximumSize);
      expect(
        fakeCache.maximumSizeBytes,
        ImageCachePolicy.lobbyMaximumSizeBytes,
      );
    });

    test('applyBattleBudget aplica teto enxuto de 48 entradas e 16 MiB', () {
      policy.applyLobbyBudget();
      policy.applyBattleBudget();

      expect(fakeCache.maximumSize, ImageCachePolicy.battleMaximumSize);
      expect(
        fakeCache.maximumSizeBytes,
        ImageCachePolicy.battleMaximumSizeBytes,
      );
      expect(fakeCache.currentSize, 0);
    });

    test('bucketDimension trata 0, negativos, NaN, Infinity e limites com segurança',
        () {
      final minBucket = ImageCachePolicy.dimensionBuckets.first;
      final maxBucket = ImageCachePolicy.dimensionBuckets.last;

      expect(policy.bucketDimension(0, 2.0), minBucket);
      expect(policy.bucketDimension(-1, 2.0), minBucket);
      expect(policy.bucketDimension(100, 0), minBucket);
      expect(policy.bucketDimension(100, -2.0), minBucket);
      expect(policy.bucketDimension(double.nan, 2.0), minBucket);
      expect(policy.bucketDimension(100, double.nan), minBucket);
      expect(policy.bucketDimension(double.negativeInfinity, 2.0), minBucket);
      expect(policy.bucketDimension(100, double.negativeInfinity), minBucket);

      expect(policy.bucketDimension(double.infinity, 2.0), maxBucket);
      expect(policy.bucketDimension(100, double.infinity), maxBucket);
      expect(policy.bucketDimension(double.maxFinite, 2.0), maxBucket);
      expect(policy.bucketDimension(2000, 2.0), maxBucket);

      expect(policy.bucketDimension(1, 1.0), 64);
      expect(policy.bucketDimension(64, 1.0), 64);
      expect(policy.bucketDimension(64.1, 1.0), 128);
      expect(policy.bucketDimension(128, 1.0), 128);
      expect(policy.bucketDimension(128, 2.0), 256);
      expect(policy.bucketDimension(384, 1.0), 384);
      expect(policy.bucketDimension(512, 1.0), 512);
      expect(policy.bucketDimension(768, 1.0), 768);
      expect(policy.bucketDimension(1024, 1.0), 1024);
      expect(policy.bucketDimension(1376, 1.0), 1376);
    });

    test('resizedAssetProvider usa o bucket correto envolvendo AssetImage', () {
      final provider = policy.resizedAssetProvider(
        'assets/images/elements/tempo.png',
        logicalWidth: 100,
        devicePixelRatio: 2.0,
      );

      expect(provider, isA<ResizeImage>());
      final resized = provider as ResizeImage;
      expect(resized.width, 256);
      expect(resized.height, isNull);
      expect(resized.imageProvider, isA<AssetImage>());
      expect(
        (resized.imageProvider as AssetImage).assetName,
        'assets/images/elements/tempo.png',
      );
    });

    test('evictAssetPaths ignora strings vazias/whitespace sem lançar exceção',
        () {
      expect(
        () => policy.evictAssetPaths(const [
          '',
          '   ',
          '\t\n',
          'assets/images/elements/fogo.png',
        ]),
        returnsNormally,
      );
    });
  });
}
