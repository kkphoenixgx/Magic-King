import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/performance/image_cache_policy.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/field/field_screen.dart';
import 'package:magic_king/screens/field/partials/field_arena_stage_partial.dart';
import 'package:magic_king/screens/field/partials/field_loading_partial.dart';
import 'package:magic_king/screens/field/services/enemy_asset_cache.dart';
import 'package:magic_king/screens/field/services/field_orientation_controller.dart';
import 'package:magic_king/screens/field/services/field_service.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/postMatch/post_match_screen.dart';
import 'package:magic_king/screens/welcome/welcome_screen.dart';
import 'package:magic_king/widgets/mystic_eye_widget.dart';
import 'package:magic_king/widgets/mystic_pointer_scope.dart';

class _SpyImageCachePolicy implements IImageCachePolicy {
  int applyLobbyCalls = 0;
  int applyBattleCalls = 0;
  final List<List<String>> evictedBatches = <List<String>>[];

  @override
  void applyLobbyBudget() {
    applyLobbyCalls++;
  }

  @override
  void applyBattleBudget() {
    applyBattleCalls++;
  }

  @override
  void evictAssetPaths(Iterable<String> assetPaths) {
    evictedBatches.add(List<String>.of(assetPaths));
  }

  @override
  int bucketDimension(double logicalPixels, double devicePixelRatio) => 256;

  @override
  ImageProvider<Object> resizedAssetProvider(
    String assetPath, {
    required double logicalWidth,
    required double devicePixelRatio,
  }) {
    return ResizeImage.resizeIfNeeded(256, null, AssetImage(assetPath));
  }
}

Widget _buildLandscapeApp(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(home: home),
  );
}

void _configureLandscape(WidgetTester tester) {
  tester.view.physicalSize = const Size(915, 412);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _settleFrames(
  WidgetTester tester, {
  int steps = 6,
  Duration step = const Duration(milliseconds: 100),
}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(step);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    AppServices.resetForTesting();
  });

  group('EnemyAssetCache (IEnemyAssetCache)', () {
    test('deduplica manifesto, pré-carrega bundle do inimigo e evicta tudo',
        () async {
      final manifest = EnemyAssetManifest.sampleForMode(
        GameMode.ranked,
        opponentName: 'Mago Cronos',
      );
      expect(manifest.opponentName, 'Mago Cronos');
      expect(manifest.allAssetPaths.toSet().length, manifest.allAssetPaths.length);
      expect(manifest.allAssetPaths, contains('assets/images/welcome_card.png'));
      expect(
        manifest.allAssetPaths,
        contains('assets/images/elements/abismo.png'),
      );
      expect(
        manifest.allAssetPaths,
        contains('assets/images/elements/fogo.png'),
      );
      expect(
        manifest.allAssetPaths,
        contains('assets/images/elements/tempo.png'),
      );
      expect(
        manifest.allAssetPaths,
        contains('assets/images/magic_king_logo.png'),
      );

      final IEnemyAssetCache cache = EnemyAssetCache();
      expect(cache.isLoaded, isFalse);
      expect(cache.cachedAssetCount, 0);
      expect(cache.activeManifest, isNull);

      final loadedOrder = <String>[];
      await cache.preloadEnemyBundle(manifest, (path) async {
        loadedOrder.add(path);
      });

      expect(cache.isLoaded, isTrue);
      expect(cache.activeManifest, manifest);
      expect(cache.cachedAssetCount, manifest.allAssetPaths.length);
      expect(loadedOrder, manifest.allAssetPaths);
      for (final path in manifest.allAssetPaths) {
        expect(cache.hasAsset(path), isTrue);
      }
      expect(cache.hasAsset('assets/images/nao_existe.png'), isFalse);

      final evicted = <String>[];
      cache.evictAll(evicted.addAll);

      expect(cache.isLoaded, isFalse);
      expect(cache.cachedAssetCount, 0);
      expect(cache.cachedKeys, isEmpty);
      expect(cache.activeManifest, isNull);
      expect(evicted.toSet(), manifest.allAssetPaths.toSet());

      // Chamada repetida não re-evicta chaves já removidas.
      var secondEvictCalled = false;
      cache.evictAll((_) => secondEvictCalled = true);
      expect(secondEvictCalled, isFalse);
    });

    test(
      'evictAll durante preloadEnemyBundle em andamento (2x) impede futures tardios de repopular o cache',
      () async {
        final manifest = EnemyAssetManifest.sampleForMode(
          GameMode.classic,
          opponentName: 'Chronos',
        );
        final cache = EnemyAssetCache();
        final completers = <String, Completer<void>>{};
        final firstAsset = manifest.allAssetPaths.first;

        final preloadFuture = cache.preloadEnemyBundle(manifest, (path) {
          if (path == firstAsset) {
            return Future<void>.value();
          }
          final completer = Completer<void>();
          completers[path] = completer;
          return completer.future;
        });

        // Aguarda o primeiro asset concluir e ser registrado no cache.
        await Future<void>.delayed(Duration.zero);
        expect(cache.hasAsset(firstAsset), isTrue);
        expect(cache.isLoaded, isFalse);

        // Evicta 2x enquanto os demais assets ainda estão em voo.
        final evicted = <String>[];
        var evictCallCount = 0;
        cache.evictAll((keys) {
          evictCallCount++;
          evicted.addAll(keys);
        });
        cache.evictAll((keys) {
          evictCallCount++;
          evicted.addAll(keys);
        });

        expect(evictCallCount, 1);
        expect(evicted, equals([firstAsset]));
        expect(cache.cachedKeys, isEmpty);
        expect(cache.isLoaded, isFalse);
        expect(cache.activeManifest, isNull);

        // Conclui os futures que estavam em andamento após evictAll().
        for (final completer in completers.values) {
          completer.complete();
        }
        await preloadFuture;

        // Nenhum asset tardio pode repopular _cachedKeys ou marcar isLoaded = true.
        expect(cache.isLoaded, isFalse);
        expect(cache.cachedAssetCount, 0);
        expect(cache.cachedKeys, isEmpty);
        expect(cache.activeManifest, isNull);
      },
    );

    test(
      'exceção em preloadEnemyBundle limpa _cachedKeys parciais e mantém isLoaded false',
      () async {
        final manifest = EnemyAssetManifest.sampleForMode(GameMode.story);
        final cache = EnemyAssetCache();
        final failingAsset = manifest.allAssetPaths.last;

        await expectLater(
          () => cache.preloadEnemyBundle(manifest, (path) async {
            if (path == failingAsset) {
              throw StateError('Asset corrompido');
            }
          }),
          throwsA(isA<StateError>()),
        );

        expect(cache.isLoaded, isFalse);
        expect(cache.cachedAssetCount, 0);
        expect(cache.cachedKeys, isEmpty);
      },
    );
  });

  group('FieldService (IFieldService)', () {
    test(
      'transita pelas 5 etapas de FieldLoadState, aplica battle budget e libera recursos na saída',
      () async {
        final spyPolicy = _SpyImageCachePolicy();
        final enemyCache = EnemyAssetCache();
        final IFieldService service = FieldService(
          mode: GameMode.classic,
          opponentName: 'Kaelen',
          enemyCache: enemyCache,
          imageCachePolicy: spyPolicy,
          stepDelay: Duration.zero,
        );
        addTearDown(service.dispose);

        final observedStates = <Type>[];
        final observedProgress = <double>[];
        service.addListener(() {
          observedStates.add(service.loadState.runtimeType);
          observedProgress.add(service.progress);
        });

        final precachedPaths = <String>[];
        await service.initializeMatch(
          precacheAsset: (path) async {
            precachedPaths.add(path);
          },
        );

        expect(
          observedStates,
          equals([
            FieldUnloadingLobby,
            FieldLoadingArena,
            FieldLoadingPlayerDeck,
            FieldLoadingEnemyAssets,
            FieldReady,
          ]),
        );
        expect(observedProgress, equals([0.15, 0.42, 0.68, 0.88, 1.0]));
        expect(service.isReady, isTrue);
        expect(service.statusMessage, 'Arena pronta!');
        expect(spyPolicy.applyBattleCalls, 1);
        expect(spyPolicy.applyLobbyCalls, 0);
        expect(enemyCache.isLoaded, isTrue);
        expect(
          enemyCache.cachedAssetCount,
          service.enemyManifest.allAssetPaths.length,
        );
        expect(precachedPaths, containsAll(service.arenaAssetPaths));
        expect(precachedPaths, containsAll(service.enemyManifest.allAssetPaths));

        // Liberação ao sair da arena: limpa cache do inimigo e restaura lobby budget.
        service.releaseMatchResources();
        expect(service.hasReleasedResources, isTrue);
        expect(enemyCache.isLoaded, isFalse);
        expect(enemyCache.cachedAssetCount, 0);
        expect(spyPolicy.applyLobbyCalls, 1);
        expect(spyPolicy.evictedBatches.length, 1);
        expect(
          spyPolicy.evictedBatches.first.toSet(),
          service.enemyManifest.allAssetPaths.toSet(),
        );

        // Idempotência de releaseMatchResources().
        service.releaseMatchResources();
        expect(spyPolicy.applyLobbyCalls, 1);
        expect(spyPolicy.evictedBatches.length, 1);
      },
    );
  });

  group('FieldScreen isolada em landscape (915×412)', () {
    testWidgets(
      'renderiza FieldLoadingPartial com MysticEyeWidget, transita para FieldReady e limpa cache ao sair para a Home',
      (tester) async {
        _configureLandscape(tester);
        final spyPolicy = _SpyImageCachePolicy();
        AppServices.resetForTesting(imageCachePolicy: spyPolicy);

        final enemyCache = EnemyAssetCache();
        final service = FieldService(
          mode: GameMode.ranked,
          opponentName: 'Kaelen',
          enemyCache: enemyCache,
          imageCachePolicy: spyPolicy,
          stepDelay: const Duration(milliseconds: 120),
        );
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _buildLandscapeApp(
            FieldScreen(
              mode: GameMode.ranked,
              opponentName: 'Kaelen',
              service: service,
              orientationController: const NoopFieldOrientationController(),
            ),
          ),
        );
        await tester.pump();

        // Enquanto carrega, exibe exclusivamente o partial de loading + MysticEyeWidget.
        expect(find.byType(FieldLoadingPartial), findsOneWidget);
        expect(find.byType(MysticEyeWidget), findsOneWidget);
        expect(find.byType(MysticPointerScope), findsOneWidget);
        expect(find.text('Você vs Kaelen'), findsOneWidget);
        expect(find.text('Lobby liberado'), findsOneWidget);
        expect(find.text('Arena & Campo'), findsOneWidget);
        expect(find.text('Seu Deck'), findsOneWidget);
        expect(find.byType(FieldArenaStagePartial), findsNothing);
        expect(spyPolicy.applyBattleCalls, 1);

        // Avança todas as etapas de carregamento (4 × 120ms + 3 × 24ms + folga).
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump();

        expect(service.isReady, isTrue);
        expect(find.byType(FieldLoadingPartial), findsNothing);
        expect(find.byType(FieldArenaStagePartial), findsOneWidget);
        expect(find.text('CICLO'), findsOneWidget);
        expect(find.byTooltip('Menu da Partida'), findsOneWidget);
        expect(enemyCache.isLoaded, isTrue);
        expect(
          enemyCache.cachedAssetCount,
          service.enemyManifest.allAssetPaths.length,
        );

        // Abre Menu da Partida e sai da Arena: libera cache do inimigo, restaura lobby budget e abre a HomeScreen.
        await tester.tap(find.byTooltip('Menu da Partida'));
        await _settleFrames(tester, steps: 2);
        expect(find.text('Sair da Arena'), findsOneWidget);

        await tester.tap(find.text('Sair da Arena'));
        await _settleFrames(tester);

        expect(service.hasReleasedResources, isTrue);
        expect(enemyCache.isLoaded, isFalse);
        expect(enemyCache.cachedAssetCount, 0);
        expect(spyPolicy.applyLobbyCalls, greaterThanOrEqualTo(1));
        expect(spyPolicy.evictedBatches.length, 1);
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(FieldScreen), findsNothing);
      },
    );

    testWidgets(
      'WelcomeScreen sem MysticEyeWidget usa pushReplacement no PLAY e ConfigurationsScreen volta à Welcome no logout',
      (tester) async {
        _configureLandscape(tester);

        await tester.pumpWidget(_buildLandscapeApp(const WelcomeScreen()));
        await _settleFrames(tester, steps: 10);

        expect(find.byType(MysticEyeWidget), findsNothing);

        // PLAY desmonta a WelcomeScreen via pushReplacement.
        await tester.tap(find.text('PLAY'));
        await _settleFrames(tester);

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(WelcomeScreen), findsNothing);

        // Abre Configurações e confirma Logout -> reconstrói WelcomeScreen limpa.
        await tester.tap(find.byTooltip('Configurações'));
        await _settleFrames(tester);
        expect(find.byType(ConfigurationsScreen), findsOneWidget);

        await tester.tap(find.text('Sair'));
        await _settleFrames(tester, steps: 4);
        await tester.tap(find.text('SAIR'));
        await _settleFrames(tester);

        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
      },
    );

    testWidgets(
      'desmontar FieldScreen no meio de initializeMatch sem clicar em Sair da Arena não gera erro nem timer pendente',
      (tester) async {
        _configureLandscape(tester);
        final spyPolicy = _SpyImageCachePolicy();
        final enemyCache = EnemyAssetCache();
        final service = FieldService(
          mode: GameMode.classic,
          opponentName: 'Vesper',
          enemyCache: enemyCache,
          imageCachePolicy: spyPolicy,
          stepDelay: const Duration(milliseconds: 120),
        );
        addTearDown(service.dispose);

        final inFlightAsset = Completer<void>();

        await tester.pumpWidget(
          _buildLandscapeApp(
            FieldScreen(
              mode: GameMode.classic,
              opponentName: 'Vesper',
              service: service,
              orientationController: const NoopFieldOrientationController(),
              precacheAsset: (_) => inFlightAsset.future,
            ),
          ),
        );

        // Avança até entrar na etapa de carregamento de assets em andamento.
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.byType(FieldLoadingPartial), findsOneWidget);
        expect(service.isReady, isFalse);

        // Desmonta a tela bruscamente (sem clicar em Sair da Arena).
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);

        // Conclui o future pendente e avança o relógio para verificar ausência de timers órfãos.
        inFlightAsset.complete();
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        expect(service.hasReleasedResources, isTrue);
        expect(enemyCache.isLoaded, isFalse);
        expect(enemyCache.cachedAssetCount, 0);
        expect(spyPolicy.applyLobbyCalls, 1);
      },
    );

    testWidgets(
      'desmontar FieldScreen com service próprio no meio do loading não dispara setState pós-dispose',
      (tester) async {
        _configureLandscape(tester);
        final spyPolicy = _SpyImageCachePolicy();
        AppServices.resetForTesting(imageCachePolicy: spyPolicy);

        final gate = Completer<void>();

        await tester.pumpWidget(
          _buildLandscapeApp(
            FieldScreen(
              mode: GameMode.ranked,
              opponentName: 'Oráculo',
              orientationController: const NoopFieldOrientationController(),
              precacheAsset: (_) => gate.future,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.byType(FieldLoadingPartial), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);

        gate.complete();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(spyPolicy.applyLobbyCalls, greaterThanOrEqualTo(1));
      },
    );

    testWidgets(
      'precacheAsset lançando exceção exibe FieldLoadError com TENTAR NOVAMENTE (recupera para FieldReady) e VOLTAR AO LOBBY',
      (tester) async {
        _configureLandscape(tester);
        final spyPolicy = _SpyImageCachePolicy();
        final enemyCache = EnemyAssetCache();
        final service = FieldService(
          mode: GameMode.ranked,
          opponentName: 'Kaelen',
          enemyCache: enemyCache,
          imageCachePolicy: spyPolicy,
          stepDelay: const Duration(milliseconds: 40),
        );
        addTearDown(service.dispose);

        var shouldFail = true;

        await tester.pumpWidget(
          _buildLandscapeApp(
            FieldScreen(
              mode: GameMode.ranked,
              opponentName: 'Kaelen',
              service: service,
              orientationController: const NoopFieldOrientationController(),
              precacheAsset: (_) async {
                if (shouldFail) {
                  throw StateError('Falha ao decodificar asset crítico');
                }
              },
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(service.loadState, isA<FieldLoadError>());
        expect(find.text('TENTAR NOVAMENTE'), findsOneWidget);
        expect(find.text('VOLTAR AO LOBBY'), findsOneWidget);
        expect(find.textContaining('Falha ao decodificar'), findsOneWidget);

        // Recupera para FieldReady ao tocar em TENTAR NOVAMENTE.
        shouldFail = false;
        await tester.tap(find.text('TENTAR NOVAMENTE'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(service.isReady, isTrue);
        expect(find.byType(FieldArenaStagePartial), findsOneWidget);
        expect(find.text('CICLO'), findsOneWidget);
        expect(find.byTooltip('Menu da Partida'), findsOneWidget);
        expect(enemyCache.isLoaded, isTrue);

        // Abre Menu da Partida e conclui duelo com Vitória: limpa recursos e abre PostMatchScreen.
        await tester.tap(find.byTooltip('Menu da Partida'));
        await _settleFrames(tester, steps: 2);
        expect(find.text('Concluir Duelo (Vitória)'), findsOneWidget);

        await tester.tap(find.text('Concluir Duelo (Vitória)'));
        await _settleFrames(tester);

        expect(service.hasReleasedResources, isTrue);
        expect(enemyCache.isLoaded, isFalse);
        expect(spyPolicy.applyLobbyCalls, greaterThanOrEqualTo(1));
        expect(find.byType(PostMatchScreen), findsOneWidget);
        expect(find.byType(FieldScreen), findsNothing);
      },
    );

    testWidgets(
      'VOLTAR AO LOBBY em FieldLoadError retorna à HomeScreen com lobby budget restaurado',
      (tester) async {
        _configureLandscape(tester);
        final spyPolicy = _SpyImageCachePolicy();
        final enemyCache = EnemyAssetCache();
        final service = FieldService(
          mode: GameMode.classic,
          opponentName: 'Kaelen',
          enemyCache: enemyCache,
          imageCachePolicy: spyPolicy,
          stepDelay: const Duration(milliseconds: 40),
        );
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _buildLandscapeApp(
            FieldScreen(
              mode: GameMode.classic,
              opponentName: 'Kaelen',
              service: service,
              orientationController: const NoopFieldOrientationController(),
              precacheAsset: (_) async {
                throw StateError('Sem memória de textura');
              },
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();

        expect(service.loadState, isA<FieldLoadError>());
        expect(find.text('VOLTAR AO LOBBY'), findsOneWidget);

        await tester.tap(find.text('VOLTAR AO LOBBY'));
        await _settleFrames(tester);

        expect(tester.takeException(), isNull);
        expect(service.hasReleasedResources, isTrue);
        expect(enemyCache.isLoaded, isFalse);
        expect(spyPolicy.applyLobbyCalls, greaterThanOrEqualTo(1));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(FieldScreen), findsNothing);
      },
    );
  });
}
