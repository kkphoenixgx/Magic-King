import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/screens/field/components/field_arena_vfx_layer.dart';
import 'package:magic_king/screens/field/components/field_card_tile.dart';
import 'package:magic_king/screens/field/components/field_d3_magic_lane_backdrop.dart';
import 'package:magic_king/screens/field/components/field_die_widget.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_mk_life_plate.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/field_screen.dart';
import 'package:magic_king/screens/field/models/arena_hotspot_models.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/partials/field_arena_stage_partial.dart';
import 'package:magic_king/screens/field/partials/field_cycle_drawer_partial.dart';
import 'package:magic_king/screens/field/partials/field_one_vb_drawer_partial.dart';
import 'package:magic_king/screens/field/partials/field_overlays_partial.dart';
import 'package:magic_king/screens/field/services/arena_interaction_service.dart';
import 'package:magic_king/screens/field/services/arena_vfx_asset_resolver.dart';
import 'package:magic_king/screens/field/services/card_metadata_cache_service.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/screens/field/services/field_card_scale_calculator.dart';
import 'package:magic_king/screens/field/services/field_orientation_controller.dart';
import 'package:magic_king/screens/field/services/field_service.dart';
import 'package:magic_king/screens/postMatch/post_match_screen.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';

Widget _buildTestApp(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: home,
    ),
  );
}

void _configureViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _pumpFrames(
  WidgetTester tester, {
  int steps = 6,
  Duration step = const Duration(milliseconds: 60),
}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(step);
  }
}

Future<FieldBattleService> _mountReadyFieldScreen(
  WidgetTester tester, {
  required Size viewport,
  required GameMode mode,
  bool crowded = false,
  String opponentName = 'Kaelen',
}) async {
  _configureViewport(tester, viewport);

  final fieldService = FieldService(
    mode: mode,
    opponentName: opponentName,
    stepDelay: Duration.zero,
  );
  addTearDown(fieldService.dispose);

  final battleService = crowded
      ? FieldBattleService.crowdedSample(
          mode: mode,
          opponentName: opponentName,
        )
      : FieldBattleService(
          mode: mode,
          opponentName: opponentName,
        );
  addTearDown(battleService.dispose);

  final arenaService = ArenaInteractionService(
    theme: ArenaTheme.fromGameMode(mode),
  );
  addTearDown(arenaService.dispose);

  final vfxResolver = ArenaVfxAssetResolver(
    manifestLoader: () async => const <String>[],
  );

  await tester.pumpWidget(
    _buildTestApp(
      FieldScreen(
        mode: mode,
        opponentName: opponentName,
        service: fieldService,
        battleService: battleService,
        arenaInteractionService: arenaService,
        vfxAssetResolver: vfxResolver,
        orientationController: const NoopFieldOrientationController(),
        precacheAsset: (_) async {},
      ),
    ),
  );

  await _pumpFrames(tester, steps: 8, step: const Duration(milliseconds: 40));

  expect(tester.takeException(), isNull);
  expect(fieldService.isReady, isTrue);
  expect(find.byType(FieldArenaStagePartial), findsOneWidget);

  return battleService;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    AppServices.resetForTesting();
  });

  // ===========================================================================
  // 1. TESTES UNITÁRIOS DOS NOVOS SERVIÇOS DE BATALHA
  // ===========================================================================
  group('CardMetadataCacheService', () {
    test(
      'retorna fenix_de_cura.png / fenix_de_cura_fundo.png para fenix_de_cura',
      () {
        final cache = CardMetadataCacheService();
        expect(cache.contains('fenix_de_cura'), isTrue);
        expect(cache.cachedCount, greaterThanOrEqualTo(8));

        final meta = cache.getMetadata('fenix_de_cura');
        expect(meta.cardId, 'fenix_de_cura');
        expect(meta.name, 'Fênix de Cura');
        expect(
          meta.frontAssetPath,
          'assets/images/cards/frente/fenix_de_cura.png',
        );
        expect(
          meta.backAssetPath,
          'assets/images/cards/fundo/fenix_de_cura_fundo.png',
        );
      },
    );

    test('retorna fallback placeholder.png / placeholder_fundo.png para ID desconhecido', () {
      final cache = CardMetadataCacheService();
      expect(cache.contains('carta_desconhecida_xyz'), isFalse);

      final fallback = cache.getMetadata('carta_desconhecida_xyz');
      expect(fallback.cardId, 'carta_desconhecida_xyz');
      expect(fallback.name, 'Carta Desconhecida Xyz');
      expect(
        fallback.frontAssetPath,
        ICardMetadataCacheService.fallbackFrontAsset,
      );
      expect(
        fallback.backAssetPath,
        ICardMetadataCacheService.fallbackBackAsset,
      );
      expect(fallback.frontAssetPath, endsWith('placeholder.png'));
      expect(fallback.backAssetPath, endsWith('placeholder_fundo.png'));
    });

    test('warmUpFromBackendPayload popula/higieniza entradas e clear limpa tudo', () {
      final cache = CardMetadataCacheService(seedDefaultCatalog: false);
      expect(cache.cachedCount, 0);

      cache.warmUpFromBackendPayload([
        const FieldCardMetadata(
          cardId: 'dragao_astral',
          name: 'Dragão Astral',
          frontAssetPath: 'assets/images/cards/frente/dragao_astral.png',
          backAssetPath: 'assets/images/cards/fundo/dragao_astral_fundo.png',
          typeLabel: 'Monstro',
          elementName: 'Luz',
          elementAssetPath: ElementAssets.luz,
          manaCost: 5,
          damageText: '3d6',
          lifeText: '9',
          effectTitle: 'Sopro Estelar',
          effectDescription: 'Causa dano em área na faixa D3.',
        ),
        const FieldCardMetadata(
          cardId: 'carta_sem_arte',
          name: 'Carta Sem Arte',
          frontAssetPath: '   ',
          backAssetPath: '',
          typeLabel: 'Feitiço',
          elementName: 'Arcano',
          elementAssetPath: ElementAssets.arcano,
          manaCost: 1,
          damageText: '1d6',
          lifeText: '—',
          effectTitle: 'Pulso',
          effectDescription: 'Teste de fallback.',
        ),
      ]);

      expect(cache.cachedCount, 2);
      expect(cache.contains('dragao_astral'), isTrue);
      expect(
        cache.getMetadata('dragao_astral').frontAssetPath,
        'assets/images/cards/frente/dragao_astral.png',
      );
      expect(
        cache.getMetadata('carta_sem_arte').frontAssetPath,
        ICardMetadataCacheService.fallbackFrontAsset,
      );
      expect(
        cache.getMetadata('carta_sem_arte').backAssetPath,
        ICardMetadataCacheService.fallbackBackAsset,
      );

      cache.clear();
      expect(cache.cachedCount, 0);
      expect(cache.contains('dragao_astral'), isFalse);
      expect(
        cache.getMetadata('dragao_astral').frontAssetPath,
        ICardMetadataCacheService.fallbackFrontAsset,
      );
    });
  });

  group('FieldCardScaleCalculator (RF-UI-04)', () {
    const calculator = FieldCardScaleCalculator();

    test('agrupa cópias idênticas (cardId, owner) em montinhos ×N preservando ordem', () {
      const cards = <FieldCardInstance>[
        FieldCardInstance(
          instanceId: 'c1',
          cardId: 'fenix_de_cura',
          owner: CardOwner.player,
          highlight: FieldCardHighlight.player,
        ),
        FieldCardInstance(
          instanceId: 'c2',
          cardId: 'selo_abismo',
          owner: CardOwner.opponent,
          highlight: FieldCardHighlight.opponent,
        ),
        FieldCardInstance(
          instanceId: 'c3',
          cardId: 'fenix_de_cura',
          owner: CardOwner.player,
          highlight: FieldCardHighlight.selected,
        ),
        FieldCardInstance(
          instanceId: 'c4',
          cardId: 'fenix_de_cura',
          owner: CardOwner.opponent,
          highlight: FieldCardHighlight.opponent,
        ),
        FieldCardInstance(
          instanceId: 'c5',
          cardId: 'fenix_de_cura',
          owner: CardOwner.player,
          highlight: FieldCardHighlight.player,
        ),
      ];

      final stacks = calculator.groupLaneIntoStacks(cards);
      expect(stacks.length, 3);

      // Preserva ordem de primeira aparição:
      // 1) (fenix_de_cura, player) ×3
      expect(stacks[0].cardId, 'fenix_de_cura');
      expect(stacks[0].owner, CardOwner.player);
      expect(stacks[0].count, 3);
      expect(stacks[0].isStack, isTrue);
      expect(stacks[0].highlight, FieldCardHighlight.selected);
      expect(stacks[0].instances.map((c) => c.instanceId), ['c1', 'c3', 'c5']);

      // 2) (selo_abismo, opponent) ×1
      expect(stacks[1].cardId, 'selo_abismo');
      expect(stacks[1].owner, CardOwner.opponent);
      expect(stacks[1].count, 1);
      expect(stacks[1].isStack, isFalse);

      // 3) (fenix_de_cura, opponent) ×1 (mesmo cardId, owner diferente não agrupa)
      expect(stacks[2].cardId, 'fenix_de_cura');
      expect(stacks[2].owner, CardOwner.opponent);
      expect(stacks[2].count, 1);
    });

    test('em campo leve retorna hasAnyOverflow == false e tamanho generoso', () {
      final lightService = FieldBattleService(mode: GameMode.classic);
      addTearDown(lightService.dispose);

      final result = calculator.computeGlobalLayout(
        lanes: lightService.lanes,
        availableLaneWidth: 500.0,
        availableLaneHeight: 70.0,
        isPortrait: false,
      );

      expect(result.hasAnyOverflow, isFalse);
      expect(result.overflowCountByLane, everyElement(0));
      expect(result.maxSlotsInAnyLane, 2);
      expect(result.cardWidth, closeTo(49.0, 0.5));
      expect(result.cardHeight, closeTo(70.0, 0.5));
    });

    test('em campo cheio reduz escala global das 5 faixas a partir da linha mais cheia', () {
      final lanes = List<FieldLaneState>.generate(5, (laneIndex) {
        if (laneIndex == 2) {
          // 12 cartas distintas na faixa D3: cabe reduzindo escala acima de minCardWidth (24)
          return FieldLaneState(
            laneIndex: laneIndex,
            diceValueB: 1,
            cards: List<FieldCardInstance>.generate(
              12,
              (i) => FieldCardInstance(
                instanceId: 'd3_$i',
                cardId: 'card_$i',
                owner: CardOwner.player,
              ),
            ),
          );
        }
        return FieldLaneState(
          laneIndex: laneIndex,
          diceValueB: 1,
          cards: [
            FieldCardInstance(
              instanceId: 'd${laneIndex}_0',
              cardId: 'fenix_de_cura',
              owner: CardOwner.player,
            ),
          ],
        );
      });

      final lightLayout = calculator.computeGlobalLayout(
        lanes: [
          for (var i = 0; i < 5; i++)
            FieldLaneState(
              laneIndex: i,
              cards: [
                FieldCardInstance(
                  instanceId: 'l_$i',
                  cardId: 'fenix_de_cura',
                  owner: CardOwner.player,
                ),
              ],
            ),
        ],
        availableLaneWidth: 420.0,
        availableLaneHeight: 64.0,
        isPortrait: false,
      );

      final denseLayout = calculator.computeGlobalLayout(
        lanes: lanes,
        availableLaneWidth: 420.0,
        availableLaneHeight: 64.0,
        isPortrait: false,
      );

      expect(denseLayout.hasAnyOverflow, isFalse);
      expect(denseLayout.overflowCountByLane, everyElement(0));
      expect(denseLayout.maxSlotsInAnyLane, 12);
      expect(denseLayout.cardWidth, lessThan(lightLayout.cardWidth));
      expect(
        denseLayout.cardWidth,
        greaterThanOrEqualTo(calculator.landscapeMinCardWidth),
      );
      expect(denseLayout.visibleStacksByLane[2].length, 12);
    });

    test('somente em overflow real além de minCardWidth retorna overflowCountByLane[i] > 0', () {
      final crowdedService = FieldBattleService.crowdedSample(
        mode: GameMode.ranked,
      );
      addTearDown(crowdedService.dispose);

      final result = calculator.computeGlobalLayout(
        lanes: crowdedService.lanes,
        availableLaneWidth: 360.0,
        availableLaneHeight: 58.0,
        isPortrait: false,
      );

      expect(result.hasAnyOverflow, isTrue);
      expect(result.cardWidth, closeTo(calculator.landscapeMinCardWidth, 0.01));
      // Apenas D3 (índice 2) estoura a largura útil.
      expect(result.overflowCountByLane[2], greaterThan(0));
      expect(result.overflowCountByLane[0], 0);
      expect(result.overflowCountByLane[1], 0);
      expect(result.overflowCountByLane[3], 0);
      expect(result.overflowCountByLane[4], 0);
    });
  });

  group('FieldBattleService', () {
    test('inicia com 5 faixas (D1..D5) todas com diceValueB == 1', () {
      final service = FieldBattleService(mode: GameMode.classic);
      addTearDown(service.dispose);

      expect(service.lanes.length, 5);
      for (var i = 0; i < 5; i++) {
        expect(service.lanes[i].laneIndex, i);
        expect(service.lanes[i].laneLabel, 'D${i + 1}');
        expect(service.lanes[i].diceValueB, 1);
      }
      expect(service.lanes[2].isMagicCenterLane, isTrue);
    });

    test('playCardFromHandToLane move carta da mão para a faixa e retrai arrasto', () {
      final service = FieldBattleService(mode: GameMode.classic);
      addTearDown(service.dispose);

      service.setPlayerHandState(BattleHandState.expanded);
      expect(service.playerHandState, BattleHandState.expanded);

      service.setDraggingPlayerCard(true);
      expect(service.isDraggingPlayerCard, isTrue);
      expect(service.playerHandState, BattleHandState.collapsed);

      final initialHandCount = service.playerHand.length;
      final initialLaneCards = service.lanes[2].cards.length;
      final cardToPlay = service.playerHand.first;

      final played = service.playCardFromHandToLane(
        instanceId: cardToPlay.instanceId,
        laneIndex: 2,
      );

      expect(played, isTrue);
      expect(service.isDraggingPlayerCard, isFalse);
      expect(service.playerHand.length, initialHandCount - 1);
      expect(service.lanes[2].cards.length, initialLaneCards + 1);
      expect(service.lanes[2].cards.last.instanceId, cardToPlay.instanceId);

      // Tentativas inválidas retornam false.
      expect(
        service.playCardFromHandToLane(
          instanceId: 'inexistente',
          laneIndex: 2,
        ),
        isFalse,
      );
      expect(
        service.playCardFromHandToLane(
          instanceId: service.playerHand.first.instanceId,
          laneIndex: 9,
        ),
        isFalse,
      );
    });

    test('adjustLaneDieB incrementa/decrementa B mantendo >= 1', () {
      final service = FieldBattleService(mode: GameMode.classic);
      addTearDown(service.dispose);

      service.adjustLaneDieB(0, -5);
      expect(service.lanes[0].diceValueB, 1);

      service.adjustLaneDieB(0, 3);
      expect(service.lanes[0].diceValueB, 4);

      service.adjustLaneDieB(0, -2);
      expect(service.lanes[0].diceValueB, 2);

      service.adjustLaneDieB(0, -10);
      expect(service.lanes[0].diceValueB, 1);
    });

    test('dubCycleCard e dubAllPlayerCycle (1× por turno, cartas que zeram retornam à mão)', () {
      final service = FieldBattleService(mode: GameMode.classic);
      addTearDown(service.dispose);

      // 1. dubCycleCard em carta da coluna II move para coluna I com dubBonus +1.
      final col2Card = service.cycleColumns[1].playerCards.first;
      expect(service.dubCycleCard(col2Card.instanceId), isTrue);
      expect(
        service.cycleColumns[0].playerCards.any(
          (c) => c.instanceId == col2Card.instanceId && c.dubBonus == 1,
        ),
        isTrue,
      );

      // 2. dubCycleCard em carta da coluna I devolve à mão do jogador.
      final handBefore = service.playerHand.length;
      final col1Card = service.cycleColumns[0].playerCards.first;
      expect(service.dubCycleCard(col1Card.instanceId), isTrue);
      expect(service.playerHand.length, handBefore + 1);
      expect(
        service.playerHand.any((c) => c.instanceId == col1Card.instanceId),
        isTrue,
      );

      // 3. dubAllPlayerCycle funciona 1× por turno e retorna cartas da coluna I à mão.
      final col1BeforeDubAll = service.cycleColumns[0].playerCards.length;
      final handBeforeDubAll = service.playerHand.length;
      final overflowPlayerBefore = service.overflowCycleCards
          .where((c) => c.owner == CardOwner.player)
          .length;
      expect(overflowPlayerBefore, greaterThan(0));
      expect(service.dubAllUsedThisTurn, isFalse);

      expect(service.dubAllPlayerCycle(), isTrue);
      expect(service.dubAllUsedThisTurn, isTrue);
      expect(
        service.playerHand.length,
        handBeforeDubAll + col1BeforeDubAll,
      );
      // Cartas T>6 do jogador entraram na coluna VI.
      expect(
        service.cycleColumns[5].playerCards.length,
        overflowPlayerBefore,
      );
      expect(
        service.overflowCycleCards.where((c) => c.owner == CardOwner.player),
        isEmpty,
      );

      // Segunda tentativa no mesmo turno é bloqueada.
      expect(service.dubAllPlayerCycle(), isFalse);
    });

    test('sendChatMessage / markChatRead, mãos e drawers', () {
      final service = FieldBattleService(mode: GameMode.ranked);
      addTearDown(service.dispose);

      // Chat
      expect(service.unreadChatCount, 1);
      service.markChatRead();
      expect(service.unreadChatCount, 0);

      final countBefore = service.chatMessages.length;
      service.sendChatMessage('   '); // ignorado
      expect(service.chatMessages.length, countBefore);

      service.sendChatMessage('Excelente jogada!');
      expect(service.chatMessages.length, countBefore + 1);
      expect(service.latestChatMessage?.text, 'Excelente jogada!');
      expect(service.latestChatMessage?.isFromPlayer, isTrue);

      // Mãos
      expect(service.opponentHandState, BattleHandState.collapsed);
      expect(service.playerHandState, BattleHandState.collapsed);
      service.toggleOpponentHand();
      service.togglePlayerHand();
      expect(service.opponentHandState, BattleHandState.expanded);
      expect(service.playerHandState, BattleHandState.expanded);
      service.collapseBothHands();
      expect(service.opponentHandState, BattleHandState.collapsed);
      expect(service.playerHandState, BattleHandState.collapsed);

      // Drawers
      expect(service.isCycleDrawerOpen, isFalse);
      expect(service.isOneVsBDrawerOpen, isFalse);
      service.toggleCycleDrawer();
      service.toggleOneVsBDrawer();
      expect(service.isCycleDrawerOpen, isTrue);
      expect(service.isOneVsBDrawerOpen, isTrue);
      service.setCycleDrawerOpen(false);
      service.setOneVsBDrawerOpen(false);
      expect(service.isCycleDrawerOpen, isFalse);
      expect(service.isOneVsBDrawerOpen, isFalse);
    });
  });

  group('ArenaInteractionService (RF-UI-12)', () {
    test('catálogo possui 17 hotspots (O1..O17) no Observatório e 18 (P1..P18) no Pergaminho', () {
      final obs = ArenaInteractionService(theme: ArenaTheme.observatory);
      final par = ArenaInteractionService(theme: ArenaTheme.parchment);
      addTearDown(obs.dispose);
      addTearDown(par.dispose);

      expect(obs.hotspots.length, 17);
      expect(
        obs.hotspots.map((h) => h.id).toList(),
        List<String>.generate(17, (i) => 'O${i + 1}'),
      );

      expect(par.hotspots.length, 18);
      expect(
        par.hotspots.map((h) => h.id).toList(),
        List<String>.generate(18, (i) => 'P${i + 1}'),
      );
    });

    test('cooldown individual bloqueia spam dentro da janela e libera após cooldownMs', () {
      var now = 1000;
      final service = ArenaInteractionService(
        theme: ArenaTheme.observatory,
        clock: () => now,
      );
      addTearDown(service.dispose);

      // O1 possui cooldownMs == 650.
      final first = service.triggerHotspot('O1');
      expect(first, isNotNull);
      expect(service.triggerSequence, 1);

      now += 300;
      expect(service.triggerHotspot('O1'), isNull);
      expect(service.triggerSequence, 1);

      now += 349; // 649ms desde o primeiro disparo
      expect(service.triggerHotspot('O1'), isNull);

      now += 1; // exatamente 650ms
      final second = service.triggerHotspot('O1');
      expect(second, isNotNull);
      expect(service.triggerSequence, 2);
    });

    test('ciclo de 3 estados da Vela O17 (lit -> flared -> extinguished -> lit)', () {
      var now = 1000;
      final service = ArenaInteractionService(
        theme: ArenaTheme.observatory,
        clock: () => now,
      );
      addTearDown(service.dispose);

      expect(service.candleState, CandleState.lit);

      final e1 = service.triggerHotspot('O17');
      expect(e1?.candleStateAfter, CandleState.flared);
      expect(service.candleState, CandleState.flared);

      now += 600;
      final e2 = service.triggerHotspot('O17');
      expect(e2?.candleStateAfter, CandleState.extinguished);
      expect(service.candleState, CandleState.extinguished);

      now += 600;
      final e3 = service.triggerHotspot('O17');
      expect(e3?.candleStateAfter, CandleState.lit);
      expect(service.candleState, CandleState.lit);
    });

    test(
      'Combo 1 (Observatório): O1 + O6 + O16 em <= 3000ms dispara cosmicAlignment e respeita cooldown 8000ms',
      () {
        var now = 10000;
        final service = ArenaInteractionService(
          theme: ArenaTheme.observatory,
          clock: () => now,
        );
        addTearDown(service.dispose);

        expect(service.triggerHotspot('O1')?.secretCombo, isNull);
        now += 1200;
        expect(service.triggerHotspot('O6')?.secretCombo, isNull);
        now += 1500; // 2700ms <= 3000ms
        final comboEvent = service.triggerHotspot('O16');

        expect(comboEvent, isNotNull);
        expect(comboEvent!.secretCombo, ArenaSecretComboKind.cosmicAlignment);
        expect(service.secretComboCount, 1);
        expect(service.lastSecretCombo, ArenaSecretComboKind.cosmicAlignment);

        // Dentro do cooldown de 8000ms não dispara novamente.
        now += 2000;
        service.triggerHotspot('O1');
        now += 1000;
        service.triggerHotspot('O6');
        now += 1000; // 4000ms após o combo (< 8000ms)
        final blocked = service.triggerHotspot('O16');
        expect(blocked, isNotNull);
        expect(blocked!.secretCombo, isNull);
        expect(service.secretComboCount, 1);

        // Após 8000ms completos do primeiro combo, dispara novamente.
        now += 5000; // 9000ms após o combo
        service.triggerHotspot('O1');
        now += 900;
        service.triggerHotspot('O6');
        now += 900;
        final secondCombo = service.triggerHotspot('O16');
        expect(secondCombo?.secretCombo, ArenaSecretComboKind.cosmicAlignment);
        expect(service.secretComboCount, 2);
      },
    );

    test(
      'Combo 2 (Pergaminho): P8 + P9 + P10 em <= 3500ms dispara runicTriad e possuem fixedPitch == true',
      () {
        var now = 20000;
        final service = ArenaInteractionService(
          theme: ArenaTheme.parchment,
          clock: () => now,
        );
        addTearDown(service.dispose);

        for (final runeId in const ['P8', 'P9', 'P10']) {
          final spec = service.hotspots.firstWhere((h) => h.id == runeId);
          expect(spec.fixedPitch, isTrue, reason: '$runeId deve ter fixedPitch');
        }

        expect(service.triggerHotspot('P8')?.secretCombo, isNull);
        now += 1500;
        expect(service.triggerHotspot('P9')?.secretCombo, isNull);
        now += 1800; // 3300ms <= 3500ms
        final comboEvent = service.triggerHotspot('P10');

        expect(comboEvent, isNotNull);
        expect(comboEvent!.secretCombo, ArenaSecretComboKind.runicTriad);
        expect(service.secretComboCount, 1);
        expect(service.lastSecretCombo, ArenaSecretComboKind.runicTriad);
      },
    );

    test(
      'mapNormalizedRectToViewport + hitTestViewport em Landscape e Portrait ignorando faixas excluídas',
      () {
        final service = ArenaInteractionService(theme: ArenaTheme.observatory);
        addTearDown(service.dispose);

        final o1 = service.hotspots.firstWhere((h) => h.id == 'O1');

        // Landscape 915x412
        const landscapeViewport = Size(915, 412);
        final landscapeRect = service.mapNormalizedRectToViewport(
          o1.normalizedRect,
          viewportSize: landscapeViewport,
          isPortrait: false,
        );
        expect(landscapeRect.width, greaterThan(0));
        expect(landscapeRect.height, greaterThan(0));

        final hitLandscape = service.hitTestViewport(
          landscapeRect.center,
          viewportSize: landscapeViewport,
          isPortrait: false,
        );
        expect(hitLandscape?.id, 'O1');

        // Excluindo banda superior cobrindo o centro de O1 -> deve ignorar.
        final excludedHit = service.hitTestViewport(
          landscapeRect.center,
          viewportSize: landscapeViewport,
          isPortrait: false,
          excludedTopBand: Rect.fromLTWH(
            0,
            0,
            landscapeViewport.width,
            landscapeRect.bottom + 10,
          ),
        );
        expect(excludedHit, isNull);

        // Portrait 412x915 (rotação -90° anti-horária)
        const portraitViewport = Size(412, 915);
        final o10 = service.hotspots.firstWhere((h) => h.id == 'O10');
        final portraitRect = service.mapNormalizedRectToViewport(
          o10.normalizedRect,
          viewportSize: portraitViewport,
          isPortrait: true,
        );
        expect(portraitRect.width, greaterThan(0));
        expect(portraitRect.height, greaterThan(0));

        final hitPortrait = service.hitTestViewport(
          portraitRect.center,
          viewportSize: portraitViewport,
          isPortrait: true,
        );
        expect(hitPortrait?.id, 'O10');

        // Excluindo banda inferior cobrindo o centro em Portrait -> deve ignorar.
        final excludedPortraitHit = service.hitTestViewport(
          portraitRect.center,
          viewportSize: portraitViewport,
          isPortrait: true,
          excludedBottomBand: Rect.fromLTWH(
            0,
            portraitRect.top - 10,
            portraitViewport.width,
            portraitViewport.height,
          ),
        );
        expect(excludedPortraitHit, isNull);
      },
    );
  });

  // ===========================================================================
  // 2. TESTES WIDGET DA MATRIZ QA GATE (4 GEOMETRIAS OFICIAIS, ZERO OVERFLOW)
  // ===========================================================================
  group('QA Gate Widget Matrix — 4 Geometrias Oficiais', () {
    testWidgets(
      'Landscape 20:9 (915×412) — Clássico (Observatório): contrato visual completo + todas interações sem overflow',
      (tester) async {
        final battleService = await _mountReadyFieldScreen(
          tester,
          viewport: const Size(915, 412),
          mode: GameMode.classic,
        );

        // 1. Apenas 1 BackdropFilter em toda a tela, exclusivamente na D3, e ZERO texto "Zona Mágica".
        expect(find.byType(BackdropFilter), findsOneWidget);
        expect(find.byType(FieldD3MagicLaneBackdrop), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(FieldD3MagicLaneBackdrop),
            matching: find.byType(BackdropFilter),
          ),
          findsOneWidget,
        );
        expect(find.text('Zona Mágica'), findsNothing);
        expect(find.textContaining('Zona Mágica'), findsNothing);

        // 2. 5 FieldDieWidget todos com valueB == 1 e mesma dimensão, e 5 faixas D1..D5 de altura igual.
        final dieFinder = find.byType(FieldDieWidget);
        expect(dieFinder, findsNWidgets(5));
        final dieWidgets = tester.widgetList<FieldDieWidget>(dieFinder).toList();
        final expectedDieSize = tester.getSize(dieFinder.first);
        for (var i = 0; i < 5; i++) {
          expect(dieWidgets[i].valueB, 1);
          expect(dieWidgets[i].onTap, isNull);
          final size = tester.getSize(dieFinder.at(i));
          expect(size.width, closeTo(expectedDieSize.width, 0.01));
          expect(size.height, closeTo(expectedDieSize.height, 0.01));
        }

        // Regra funcional: tocar no dado nunca altera diceValueB (somente efeitos de cartas).
        await tester.tap(dieFinder.first);
        await _pumpFrames(tester, steps: 2);
        expect(battleService.lanes.first.diceValueB, 1);

        final laneHeights = <double>[];
        for (var i = 0; i < 5; i++) {
          final laneFinder = find.byKey(ValueKey('field_lane_$i'));
          expect(laneFinder, findsOneWidget);
          laneHeights.add(tester.getSize(laneFinder).height);
        }
        for (final h in laneHeights) {
          expect(h, closeTo(laneHeights.first, 0.5));
        }

        // Cartas em Landscape devem ser generosas (~51×73px em 915×412),
        // com altura idêntica entre D1 e D3, centralizadas junto à coluna dos
        // 5 dados e sem sobreposição com a HUD lateral.
        final firstBoardCard = battleService.lanes[0].cards.first;
        final d3BoardCard = battleService.lanes[2].cards.first;
        final firstLaneCard = find.byKey(
          ValueKey('lane_stack_${firstBoardCard.instanceId}'),
        );
        final d3LaneCard = find.byKey(
          ValueKey('lane_stack_${d3BoardCard.instanceId}'),
        );
        expect(firstLaneCard, findsOneWidget);
        expect(d3LaneCard, findsOneWidget);
        final landscapeCardSize = tester.getSize(firstLaneCard);
        final d3CardSize = tester.getSize(d3LaneCard);
        expect(landscapeCardSize.width, greaterThanOrEqualTo(48.0));
        expect(landscapeCardSize.height, greaterThanOrEqualTo(69.0));
        expect(d3CardSize.height, closeTo(landscapeCardSize.height, 0.5));

        // Verifica formação centralizada de cartas + dados alinhados em coluna.
        final d3Rect = tester.getRect(find.byKey(const ValueKey('field_lane_2')));
        final firstDieRect = tester.getRect(dieFinder.first);
        for (var i = 1; i < 5; i++) {
          expect(
            tester.getRect(dieFinder.at(i)).left,
            closeTo(firstDieRect.left, 0.5),
          );
        }
        final firstCardRect = tester.getRect(firstLaneCard);
        final formationCenterX = (firstCardRect.left + firstDieRect.right) * 0.5;
        expect(formationCenterX, closeTo(d3Rect.center.dx, 6.0));

        // Verifica zero sobreposição horizontal entre Placa MK/HUD esquerda e D3.
        final lifePlateRect = tester.getRect(find.byType(FieldMkLifePlate));
        expect(lifePlateRect.right, lessThan(d3Rect.left));

        // 3. FieldMkLifePlate: vida 20 visível, sem ícones de coração e sem 2/2 ou +/-.
        final lifePlate = find.byType(FieldMkLifePlate);
        expect(lifePlate, findsOneWidget);
        expect(
          find.descendant(of: lifePlate, matching: find.text('20')),
          findsNWidgets(2),
        );
        expect(
          find.descendant(of: lifePlate, matching: find.byIcon(Icons.favorite)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: lifePlate,
            matching: find.byIcon(Icons.favorite_border),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: lifePlate,
            matching: find.byIcon(LucideIcons.heart),
          ),
          findsNothing,
        );
        expect(
          find.descendant(of: lifePlate, matching: find.text('2/2')),
          findsNothing,
        );
        expect(
          find.descendant(of: lifePlate, matching: find.text('+')),
          findsNothing,
        );
        expect(
          find.descendant(of: lifePlate, matching: find.text('-')),
          findsNothing,
        );

        // 4. Abre InfiniteStatusPopover tocando no +N da placa MK -> exibe título, rola lista (12 status) e fecha.
        final plusPill = find
            .descendant(of: lifePlate, matching: find.text('+4'))
            .first;
        await tester.tap(plusPill);
        await _pumpFrames(tester, steps: 4);
        expect(tester.takeException(), isNull);
        expect(find.byType(InfiniteStatusPopover), findsOneWidget);
        expect(find.text('CONTADORES & STATUS ATIVOS'), findsOneWidget);
        expect(
          battleService.opponentStatuses.length +
              battleService.playerStatuses.length,
          greaterThanOrEqualTo(12),
        );

        final statusScroll = find.descendant(
          of: find.byType(InfiniteStatusPopover),
          matching: find.byType(SingleChildScrollView),
        );
        await tester.drag(statusScroll, const Offset(0, -160));
        await _pumpFrames(tester, steps: 4);
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.descendant(
            of: find.byType(InfiniteStatusPopover),
            matching: find.byIcon(AppIcons.close),
          ),
        );
        await _pumpFrames(tester, steps: 4);
        expect(find.byType(InfiniteStatusPopover), findsNothing);
        expect(tester.takeException(), isNull);

        // 5. Abre FieldCycleDrawerPartial tocando em < CICLO -> verifica romanos I..VI, T>6, executa dub all e fecha.
        await tester.tap(find.text('CICLO'));
        await _pumpFrames(tester, steps: 8);
        expect(tester.takeException(), isNull);
        expect(find.text('CICLO TEMPORAL (CEMITÉRIO)'), findsOneWidget);
        for (final roman in const ['I', 'II', 'III', 'IV', 'V', 'VI']) {
          expect(
            find.descendant(
              of: find.byType(FieldCycleDrawerPartial),
              matching: find.text(roman),
            ),
            findsNWidgets(2),
          );
        }
        expect(
          find.descendant(
            of: find.byType(FieldCycleDrawerPartial),
            matching: find.textContaining('T>6'),
          ),
          findsOneWidget,
        );

        expect(battleService.dubAllUsedThisTurn, isFalse);
        await tester.tap(find.text('dub all'));
        await _pumpFrames(tester, steps: 5);
        expect(battleService.dubAllUsedThisTurn, isTrue);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Fechar Ciclo Temporal'));
        await _pumpFrames(tester, steps: 8);
        expect(battleService.isCycleDrawerOpen, isFalse);
        expect(tester.takeException(), isNull);

        // 6. Abre BattleChatModal tocando no preview de chat -> verifica botão vermelho Reportar, envia mensagem e fecha.
        await tester.tap(find.byTooltip('Abrir Chat do Duelo'));
        await _pumpFrames(tester, steps: 5);
        expect(tester.takeException(), isNull);
        expect(find.byType(BattleChatModal), findsOneWidget);

        final reportText = find.text('Reportar');
        expect(reportText, findsOneWidget);
        final reportPanel = tester.widget<FieldSolidPanel>(
          find
              .ancestor(
                of: reportText,
                matching: find.byType(FieldSolidPanel),
              )
              .first,
        );
        expect(reportPanel.color, FieldColors.reportCrimson);

        final chatInput = find.descendant(
          of: find.byType(BattleChatModal),
          matching: find.byType(TextField),
        );
        await tester.enterText(chatInput, 'Bela defesa na D3!');
        await _pumpFrames(tester, steps: 2);
        await tester.tap(find.text('OK'));
        await _pumpFrames(tester, steps: 5);
        expect(find.text('Bela defesa na D3!'), findsOneWidget);
        expect(battleService.latestChatMessage?.text, 'Bela defesa na D3!');
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.descendant(
            of: find.byType(BattleChatModal),
            matching: find.byIcon(AppIcons.close),
          ),
        );
        await _pumpFrames(tester, steps: 4);
        expect(find.byType(BattleChatModal), findsNothing);
        expect(tester.takeException(), isNull);

        // 7. Verifica cartas da mão recolhidas coladas na borda e maiores em Landscape;
        //    expande mão do Oponente e recolhe (dica one-shot desaparece);
        //    expande mão do Jogador (dica one-shot desaparece) e arrasta carta para D3.
        final collapsedPlayerCardFinder = find.byKey(
          const ValueKey('player_hand_card_pl_hand_1'),
        );
        expect(collapsedPlayerCardFinder, findsOneWidget);
        final collapsedPlayerCard = tester.widget<FieldCardTile>(
          collapsedPlayerCardFinder,
        );
        expect(collapsedPlayerCard.edgeFlush, FieldCardEdgeFlush.bottom);
        expect(collapsedPlayerCard.width, greaterThanOrEqualTo(68.0));
        expect(
          tester.getRect(collapsedPlayerCardFinder).bottom,
          closeTo(412.0, 1.0),
        );

        await tester.tap(find.text('v toque / slide p/ ver'));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.opponentHandState, BattleHandState.expanded);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('^ recolher'));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.opponentHandState, BattleHandState.collapsed);
        // Dica one-shot não volta a aparecer após a primeira abertura.
        expect(find.text('v toque / slide p/ ver'), findsNothing);

        await tester.tap(find.text('^ toque / slide p/ subir'));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.playerHandState, BattleHandState.expanded);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('v recolher'));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.playerHandState, BattleHandState.collapsed);
        expect(find.text('^ toque / slide p/ subir'), findsNothing);

        // Reabre tocando diretamente na carta colada na borda inferior.
        await tester.tap(collapsedPlayerCardFinder);
        await _pumpFrames(tester, steps: 6);
        expect(battleService.playerHandState, BattleHandState.expanded);
        expect(tester.takeException(), isNull);

        final d3CardsBefore = battleService.lanes[2].cards.length;
        final handCardFinder = find.byKey(
          const ValueKey('player_hand_draggable_pl_hand_1'),
        );
        expect(handCardFinder, findsOneWidget);

        final startCenter = tester.getCenter(handCardFinder);
        final d3Center = tester.getCenter(
          find.byKey(const ValueKey('field_lane_2')),
        );
        final dragGesture = await tester.startGesture(startCenter);
        // Aguarda 180ms (> 140ms do LongPressDraggable) para levantar a carta.
        await tester.pump(const Duration(milliseconds: 180));
        await dragGesture.moveBy(const Offset(0, -30));
        await tester.pump(const Duration(milliseconds: 40));
        await dragGesture.moveTo(d3Center);
        await tester.pump(const Duration(milliseconds: 60));
        await dragGesture.up();
        await _pumpFrames(tester, steps: 6);

        expect(battleService.lanes[2].cards.length, d3CardsBefore + 1);
        expect(tester.takeException(), isNull);

        // 8. Abre MatchMenuModal -> testa Continuar Duelo e Concluir Duelo (Vitória) -> PostMatchScreen.
        await tester.tap(find.byTooltip('Menu da Partida'));
        await _pumpFrames(tester, steps: 4);
        expect(find.byType(MatchMenuModal), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Continuar Duelo'));
        await _pumpFrames(tester, steps: 4);
        expect(find.byType(MatchMenuModal), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Menu da Partida'));
        await _pumpFrames(tester, steps: 4);
        expect(find.byType(MatchMenuModal), findsOneWidget);

        await tester.tap(find.text('Concluir Duelo (Vitória)'));
        await _pumpFrames(tester, steps: 10, step: const Duration(milliseconds: 80));

        expect(tester.takeException(), isNull);
        expect(find.byType(PostMatchScreen), findsOneWidget);
        expect(find.text('VITÓRIA!'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);
      },
    );

    testWidgets(
      'Landscape 16:9 (800×450) — Rankeado (Pergaminho) com crowdedSample: montinhos ×3/×2, overflow •••, modal e BattleCardPeekOverlay sem overflow',
      (tester) async {
        await _mountReadyFieldScreen(
          tester,
          viewport: const Size(800, 450),
          mode: GameMode.ranked,
          crowded: true,
        );

        // Verifica montinhos ×3 e ×2 e pílula de overflow ••• na faixa lotada.
        expect(find.text('×3'), findsOneWidget);
        expect(find.text('×2'), findsWidgets);
        final overflowPill = find.textContaining('•••');
        expect(overflowPill, findsOneWidget);
        expect(tester.takeException(), isNull);

        // Abre LaneOverflowInspectorModal.
        await tester.tap(overflowPill);
        await _pumpFrames(tester, steps: 5);
        expect(tester.takeException(), isNull);
        expect(find.byType(LaneOverflowInspectorModal), findsOneWidget);
        expect(find.text('FAIXA D3 · TODAS AS CARTAS'), findsOneWidget);

        // Toca numa carta dentro do modal abrindo BattleCardPeekOverlay.
        final cardInModal = find.descendant(
          of: find.byType(LaneOverflowInspectorModal),
          matching: find.text('Fênix de Cura'),
        );
        expect(cardInModal, findsOneWidget);
        await tester.tap(cardInModal);
        await _pumpFrames(tester, steps: 6);
        expect(tester.takeException(), isNull);
        expect(find.byType(BattleCardPeekOverlay), findsOneWidget);

        // Fecha o peek overlay tocando no scrim (canto superior esquerdo).
        await tester.tapAt(const Offset(12, 12));
        await _pumpFrames(tester, steps: 5);
        expect(find.byType(BattleCardPeekOverlay), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Portrait 20:9 (412×915) — Clássico (Observatório): abre > 1vB, < CICLO, InfiniteStatusPopover e BattleChatModal sem overflow',
      (tester) async {
        final battleService = await _mountReadyFieldScreen(
          tester,
          viewport: const Size(412, 915),
          mode: GameMode.classic,
        );

        // 1. Abre aba > 1vB (FieldOneVsBDrawerPartial) e fecha.
        await tester.tap(find.byTooltip('Abrir 1vB'));
        await _pumpFrames(tester, steps: 8);
        expect(tester.takeException(), isNull);
        expect(battleService.isOneVsBDrawerOpen, isTrue);
        expect(find.byType(FieldOneVsBDrawerPartial), findsOneWidget);
        expect(find.text('EFEITOS 1vB & PILHA'), findsOneWidget);

        await tester.tap(find.byTooltip('Fechar 1vB'));
        await _pumpFrames(tester, steps: 8);
        expect(battleService.isOneVsBDrawerOpen, isFalse);
        expect(tester.takeException(), isNull);

        // 2. Abre < CICLO (FieldCycleDrawerPartial) e fecha.
        await tester.tap(find.text('CICLO'));
        await _pumpFrames(tester, steps: 8);
        expect(tester.takeException(), isNull);
        expect(battleService.isCycleDrawerOpen, isTrue);
        expect(find.text('CICLO TEMPORAL (CEMITÉRIO)'), findsOneWidget);

        await tester.tap(find.byTooltip('Fechar Ciclo Temporal'));
        await _pumpFrames(tester, steps: 8);
        expect(battleService.isCycleDrawerOpen, isFalse);
        expect(tester.takeException(), isNull);

        // 3. Abre InfiniteStatusPopover e fecha.
        final plusPillPortrait = find
            .descendant(
              of: find.byType(FieldMkLifePlate),
              matching: find.text('+3'),
            )
            .first;
        await tester.tap(plusPillPortrait);
        await _pumpFrames(tester, steps: 5);
        expect(tester.takeException(), isNull);
        expect(find.byType(InfiniteStatusPopover), findsOneWidget);
        expect(find.text('CONTADORES & STATUS ATIVOS'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(InfiniteStatusPopover),
            matching: find.byIcon(AppIcons.close),
          ),
        );
        await _pumpFrames(tester, steps: 5);
        expect(find.byType(InfiniteStatusPopover), findsNothing);
        expect(tester.takeException(), isNull);

        // 4. Abre BattleChatModal e fecha.
        await tester.tap(find.byTooltip('Abrir Chat do Duelo'));
        await _pumpFrames(tester, steps: 5);
        expect(tester.takeException(), isNull);
        expect(find.byType(BattleChatModal), findsOneWidget);
        expect(find.text('Chat do Duelo'), findsOneWidget);
        expect(find.text('Reportar'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(BattleChatModal),
            matching: find.byIcon(AppIcons.close),
          ),
        );
        await _pumpFrames(tester, steps: 5);
        expect(find.byType(BattleChatModal), findsNothing);
        expect(tester.takeException(), isNull);

        // 5. Expande mão do Jogador em Portrait -> deslizar para o lado rola horizontalmente sem iniciar arrasto; setinhas < / > clicáveis também rolam.
        await tester.tap(find.text('^ toque / slide p/ subir'));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.playerHandState, BattleHandState.expanded);

        final scrollRightBtn = find.byKey(
          const ValueKey('player_hand_scroll_right'),
        );
        final scrollLeftBtn = find.byKey(
          const ValueKey('player_hand_scroll_left'),
        );
        expect(scrollRightBtn, findsOneWidget);
        expect(scrollLeftBtn, findsOneWidget);

        final handCardPortrait = find.byKey(
          const ValueKey('player_hand_draggable_pl_hand_1'),
        );
        expect(handCardPortrait, findsOneWidget);
        final xBeforeSwipe = tester.getTopLeft(handCardPortrait).dx;

        // Swipe horizontal imediato sobre a própria carta deve rolar a mão (não arrastar).
        await tester.drag(handCardPortrait, const Offset(-110, 0));
        await _pumpFrames(tester, steps: 6);
        expect(battleService.isDraggingPlayerCard, isFalse);
        expect(tester.getTopLeft(handCardPortrait).dx, lessThan(xBeforeSwipe));
        expect(tester.takeException(), isNull);

        // Tocar na setinha esquerda volta o scroll suavemente.
        final xAfterSwipe = tester.getTopLeft(handCardPortrait).dx;
        await tester.tap(scrollLeftBtn);
        await _pumpFrames(tester, steps: 6);
        expect(tester.getTopLeft(handCardPortrait).dx, greaterThan(xAfterSwipe));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Portrait 16:9 (412×732) — Rankeado (Pergaminho) com crowdedSample: renderiza e abre BattleCardPeekOverlay sem overflow',
      (tester) async {
        await _mountReadyFieldScreen(
          tester,
          viewport: const Size(412, 732),
          mode: GameMode.ranked,
          crowded: true,
        );

        // Toca numa carta visível da faixa D3 para abrir BattleCardPeekOverlay em Portrait.
        final targetStack = find.byKey(
          const ValueKey('lane_stack_crowd_d3_fenix_1'),
        );
        expect(targetStack, findsOneWidget);
        await tester.tap(targetStack);
        await _pumpFrames(tester, steps: 6);

        expect(tester.takeException(), isNull);
        expect(find.byType(BattleCardPeekOverlay), findsOneWidget);
        expect(find.text('Fênix de Cura'), findsOneWidget);

        // Fecha tocando no scrim.
        await tester.tapAt(const Offset(10, 10));
        await _pumpFrames(tester, steps: 5);
        expect(find.byType(BattleCardPeekOverlay), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'InfiniteStatusPopover suporta 12+ status roláveis por jogador sem overflow',
      (tester) async {
        _configureViewport(tester, const Size(915, 412));
        final manyStatuses = List<PlayerStatusCounter>.generate(
          14,
          (i) => PlayerStatusCounter(
            id: 'st_$i',
            label: 'Status Arcano ${i + 1}',
            displayValue: '+${i + 1}',
            iconKind: StatusCounterIconKind
                .values[i % StatusCounterIconKind.values.length],
            accentColor: FieldColors.goldHighlight,
            priority: i,
          ),
        );

        var closed = false;
        await tester.pumpWidget(
          _buildTestApp(
            Scaffold(
              body: LayoutBuilder(
                builder: (_, constraints) => FieldMetrics.fromConstraints(
                  constraints: constraints,
                  child: InfiniteStatusPopover(
                    opponentName: 'Kaelen',
                    opponentLife: 20,
                    opponentStatuses: manyStatuses,
                    playerName: 'VOCÊ',
                    playerLife: 20,
                    playerStatuses: manyStatuses,
                    onClose: () => closed = true,
                  ),
                ),
              ),
            ),
          ),
        );
        await _pumpFrames(tester, steps: 4);
        expect(tester.takeException(), isNull);

        expect(find.text('CONTADORES & STATUS ATIVOS'), findsOneWidget);
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -400),
        );
        await _pumpFrames(tester, steps: 4);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byIcon(AppIcons.close));
        await _pumpFrames(tester, steps: 2);
        expect(closed, isTrue);
      },
    );
  });

  // ===========================================================================
  // 3. VFX LAYER (FieldArenaVfxLayer) — TOQUE LIMPO vs ARRASTE
  // ===========================================================================
  group('FieldArenaVfxLayer (RF-UI-12)', () {
    testWidgets(
      'toque limpo < 8px em hotspot dispara triggerSequence > 0; arraste > 16px NÃO dispara',
      (tester) async {
        const viewport = Size(915, 412);
        _configureViewport(tester, viewport);

        final arenaService = ArenaInteractionService(
          theme: ArenaTheme.observatory,
        );
        addTearDown(arenaService.dispose);

        final resolver = ArenaVfxAssetResolver(
          manifestLoader: () async => const <String>[],
        );

        await tester.pumpWidget(
          _buildTestApp(
            Scaffold(
              body: FieldArenaVfxLayer(
                service: arenaService,
                assetResolver: resolver,
                isPortrait: false,
              ),
            ),
          ),
        );
        await _pumpFrames(tester, steps: 4);
        expect(tester.takeException(), isNull);

        final o1 = arenaService.hotspots.firstWhere((h) => h.id == 'O1');
        final hotspotCenter = arenaService
            .mapNormalizedRectToViewport(
              o1.normalizedRect,
              viewportSize: viewport,
              isPortrait: false,
            )
            .center;

        // 1. Arraste > 16px começando sobre o hotspot NÃO deve disparar.
        final drag = await tester.startGesture(hotspotCenter);
        await tester.pump(const Duration(milliseconds: 20));
        await drag.moveBy(const Offset(24, 6));
        await tester.pump(const Duration(milliseconds: 20));
        await drag.up();
        await _pumpFrames(tester, steps: 4);

        expect(arenaService.triggerSequence, 0);
        expect(arenaService.lastEvent, isNull);
        expect(tester.takeException(), isNull);

        // 2. Toque limpo (< 8px de deslocamento) sobre o hotspot DEVE disparar.
        final cleanTap = await tester.startGesture(hotspotCenter);
        await tester.pump(const Duration(milliseconds: 20));
        await cleanTap.moveBy(const Offset(2, 1));
        await tester.pump(const Duration(milliseconds: 20));
        await cleanTap.up();
        await _pumpFrames(tester, steps: 6);

        expect(arenaService.triggerSequence, greaterThan(0));
        expect(arenaService.lastEvent?.hotspot.id, 'O1');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Zonas coloridas por efeito de carta (sombras, iluminado, molhado, pegando fogo e azul mágico) renderizam sem overflow em Landscape e Portrait',
      (tester) async {
        // 1. Valida aplicação automática ao jogar cartas elementais e via setLaneZoneEffect.
        final battle = FieldBattleService(mode: GameMode.classic);
        addTearDown(battle.dispose);

        expect(battle.lanes[2].effectiveZoneEffect, FieldLaneZoneEffect.magicBlue);
        expect(battle.lanes[0].effectiveZoneEffect, FieldLaneZoneEffect.none);

        // Carta de Fogo (fenix_de_cura) aplica burning na faixa D1.
        final fenix = battle.playerHand.firstWhere(
          (card) => card.cardId == 'fenix_de_cura',
        );
        expect(
          battle.playCardFromHandToLane(instanceId: fenix.instanceId, laneIndex: 0),
          isTrue,
        );
        expect(battle.lanes[0].effectiveZoneEffect, FieldLaneZoneEffect.burning);

        // Override explícito para sombras, iluminado e molhado nas demais faixas.
        battle.setLaneZoneEffect(1, FieldLaneZoneEffect.shadow);
        battle.setLaneZoneEffect(3, FieldLaneZoneEffect.illuminated);
        battle.setLaneZoneEffect(4, FieldLaneZoneEffect.wet);
        expect(battle.lanes[1].effectiveZoneEffect, FieldLaneZoneEffect.shadow);
        expect(battle.lanes[3].effectiveZoneEffect, FieldLaneZoneEffect.illuminated);
        expect(battle.lanes[4].effectiveZoneEffect, FieldLaneZoneEffect.wet);

        // 2. Renderiza todas as 5 zonas simultaneamente em Landscape (915×412).
        for (final viewport in const [Size(915, 412), Size(412, 915)]) {
          _configureViewport(tester, viewport);
          final sampleBattle = FieldBattleService.elementalZonesSample(
            mode: GameMode.classic,
          );
          final fieldService = FieldService(
            mode: GameMode.classic,
            stepDelay: Duration.zero,
          );
          addTearDown(sampleBattle.dispose);
          addTearDown(fieldService.dispose);

          await tester.pumpWidget(
            ScreenUtilInit(
              designSize: const Size(915, 412),
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (_, _) => MaterialApp(
                home: FieldScreen(
                  mode: GameMode.classic,
                  service: fieldService,
                  battleService: sampleBattle,
                  orientationController: const NoopFieldOrientationController(),
                  precacheAsset: (_) async {},
                ),
              ),
            ),
          );
          await _pumpFrames(tester, steps: 6);

          expect(tester.takeException(), isNull);
          expect(find.byType(FieldLaneZoneBackdrop), findsNWidgets(5));
          expect(find.textContaining('Zona Mágica'), findsNothing);
        }
      },
    );
  });
}
