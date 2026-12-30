import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/field/partials/field_arena_stage_partial.dart';
import 'package:magic_king/screens/missionsHub/missions_hub_screen.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/screens/postMatch/post_match_screen.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';
import 'package:magic_king/screens/preMatch/pre_match_screen.dart';
import 'package:magic_king/screens/preMatch/services/pre_match_service.dart';
import 'package:magic_king/widgets/popUps/battleCardPeek/battle_card_peek_overlay.dart';
import 'package:magic_king/widgets/popUps/friends/services/friends_pop_up_service.dart';
import 'package:magic_king/widgets/popUps/matchFound/match_found_modal.dart';
import 'package:magic_king/widgets/popUps/matchFound/services/match_found_service.dart';

Widget _buildLandscapeHarness(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(home: child),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    AppServices.resetForTesting();
  });

  group('Services do Fluxo MLBB (Interfaces Explícitas)', () {
    test('MatchFoundService decrementa timer, aceita e recusa partida', () {
      final IMatchFoundService service = MatchFoundService(
        mode: GameMode.ranked,
        modeBadgeLabel: 'RANKED · BULLET · 12c',
        totalSeconds: 12,
        autoStartTimer: false,
      );
      addTearDown(service.dispose);

      expect(service.remainingSeconds, 12);
      expect(service.outcome, MatchFoundOutcome.pending);
      service.tickSecond();
      service.tickSecond();
      service.tickSecond();
      expect(service.remainingSeconds, 9);
      expect(service.opponentAccepted, isTrue);

      service.accept();
      expect(service.outcome, MatchFoundOutcome.accepted);
    });

    test('PreMatchService troca deck, alterna pronto e envia chat rápido', () {
      final IPreMatchService service = PreMatchService(
        mode: GameMode.ranked,
        autoStartTimer: false,
      );
      addTearDown(service.dispose);

      expect(service.localDuelist.isReady, isTrue);
      expect(service.selectedDeck.name, 'Rei Temporal');

      service.selectDeckById('fenix-veloz');
      expect(service.selectedDeck.name, 'Fênix Veloz');
      expect(service.localDuelist.deckName, 'Fênix Veloz');

      service.sendQuickChat('Pronto!');
      expect(service.opponentDuelist.isReady, isTrue);
      expect(service.ctaSubtitle, 'TODOS PRONTOS!');
    });

    test('MissionsHubService resgata missões, marcos e RESGATAR TUDO', () {
      final IMissionsHubService service = MissionsHubService();
      addTearDown(service.dispose);

      expect(service.dailyPoints, 70);
      expect(service.totalClaimableCount, 3);

      final claimed = service.claimAllAvailable();
      expect(claimed, 4); // 2 missões + marcos 70 e 100 desbloqueado pelos pontos
      expect(service.dailyPoints, 100);
      expect(service.totalClaimableCount, 0);
      expect(service.coinsBalance, greaterThan(4850));
      expect(service.dimasBalance, greaterThan(340));
    });

    test(
      'MissionsHubService isola marcos diários nas abas Semanais e Temporada I',
      () {
        final wallet = WalletService();
        final IMissionsHubService service = MissionsHubService(wallet: wallet);
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        // Aba Semanais: não deve contar nem resgatar marcos diários nem somar dailyPoints.
        service.selectTab(MissionsHubTab.semanais);
        expect(service.claimableMilestonesCount, 0);
        expect(service.claimableMissionsCount, 1);
        expect(service.totalClaimableCount, 1);
        expect(service.claimableDailyBadgeCount, 3);

        final weeklyClaimed = service.claimAllAvailable();
        expect(weeklyClaimed, 1);
        expect(service.dailyPoints, 70);
        expect(
          service.milestones.firstWhere((m) => m.threshold == 70).isClaimed,
          isFalse,
        );

        // Aba Temporada I: nenhuma missão pronta e nenhum marco vazando.
        service.selectTab(MissionsHubTab.temporada);
        expect(service.claimableMilestonesCount, 0);
        expect(service.claimableMissionsCount, 0);
        expect(service.totalClaimableCount, 0);
        expect(service.claimAllAvailable(), 0);
        expect(
          service.milestones.firstWhere((m) => m.threshold == 70).isClaimed,
          isFalse,
        );
      },
    );

    test(
      'PreMatchService aceita decks vazio (fallback), para timer em 0 e cancela no dispose()',
      () async {
        final emptyDecksService = PreMatchService(
          mode: GameMode.classic,
          decks: const [],
          initialSeconds: 2,
          tickDuration: const Duration(milliseconds: 15),
          autoStartTimer: true,
        );

        expect(emptyDecksService.availableDecks, isNotEmpty);
        expect(emptyDecksService.selectedDeck.name, 'Rei Temporal');

        await Future<void>.delayed(const Duration(milliseconds: 70));
        expect(emptyDecksService.remainingSeconds, 0);
        expect(emptyDecksService.formattedTimer, '00:00');
        emptyDecksService.tickSecond();
        expect(emptyDecksService.remainingSeconds, 0);
        emptyDecksService.dispose();

        // Verifica que dispose() cancela timer ativo sem ticks póstumos.
        final disposableService = PreMatchService(
          mode: GameMode.ranked,
          initialSeconds: 5,
          tickDuration: const Duration(milliseconds: 15),
          autoStartTimer: true,
        );
        var listenerCalls = 0;
        disposableService.remainingSecondsListenable.addListener(() {
          listenerCalls++;
        });
        disposableService.dispose();
        await Future<void>.delayed(const Duration(milliseconds: 45));
        expect(listenerCalls, 0);
      },
    );

    test('FriendsPopUpService.mlbbDrawer expõe 4 online, recentes e copiar ID',
        () {
      final IFriendsPopUpService service = FriendsPopUpService.mlbbDrawer();
      addTearDown(service.dispose);

      expect(service.onlineCount, 4);
      expect(service.visibleFriends.first.name, 'Kaelen');
      expect(service.recentDuelists.length, 2);
      service.copyOwnCode();
      expect(service.ownCodeCopied, isTrue);
    });
  });

  group('Telas e Overlays do Fluxo MLBB (landscape 915×412)', () {
    testWidgets('MatchFoundModal renderiza sem overflow e retorna accepted',
        (tester) async {
      tester.view.physicalSize = const Size(915, 412);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      MatchFoundOutcome? result;
      await tester.pumpWidget(
        _buildLandscapeHarness(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showMatchFoundModal(
                      context: context,
                      mode: GameMode.ranked,
                      modeBadgeLabel: 'RANKED · BULLET · 12c',
                      service: MatchFoundService(
                        mode: GameMode.ranked,
                        modeBadgeLabel: 'RANKED · BULLET · 12c',
                        autoStartTimer: false,
                      ),
                    );
                  },
                  child: const Text('OPEN_MATCH'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_MATCH'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      expect(find.text('PARTIDA ENCONTRADA!'), findsOneWidget);
      expect(find.text('12s'), findsOneWidget);
      expect(find.text('ACEITAR DUELO'), findsOneWidget);

      await tester.tap(find.text('ACEITAR DUELO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(result, MatchFoundOutcome.accepted);
    });

    testWidgets('PreMatchScreen opera chat rápido, pronto e inicia duelo',
        (tester) async {
      tester.view.physicalSize = const Size(915, 412);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final service = PreMatchService(
        mode: GameMode.ranked,
        autoStartTimer: false,
      );
      addTearDown(service.dispose);

      await tester.pumpWidget(
        _buildLandscapeHarness(
          PreMatchScreen(mode: GameMode.ranked, service: service),
        ),
      );
      await tester.pump(const Duration(milliseconds: 420));

      expect(find.text('Sala de Duelo'), findsOneWidget);
      expect(find.text('Aethelgard'), findsOneWidget);
      expect(find.text('Kaelen'), findsOneWidget);
      expect(find.text('VS'), findsOneWidget);
      expect(find.text('INICIAR DUELO'), findsOneWidget);

      await tester.tap(find.text('Pronto!'));
      await tester.pump(const Duration(milliseconds: 180));
      expect(find.text('TODOS PRONTOS!'), findsOneWidget);

      await tester.tap(find.text('INICIAR DUELO'));
      for (var i = 0;
          i < 20 && find.byType(FieldArenaStagePartial).evaluate().isEmpty;
          i++) {
        await tester.pump(const Duration(milliseconds: 1300));
      }
      expect(find.byType(FieldArenaStagePartial), findsOneWidget);
      expect(find.text('CICLO'), findsOneWidget);
      expect(find.byTooltip('Menu da Partida'), findsOneWidget);
    });

    testWidgets(
      'PostMatchScreen renderiza vitória, abre BattleCardPeekOverlay no MVP e ReportScreen',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_buildLandscapeHarness(const PostMatchScreen()));
        await tester.pump(const Duration(milliseconds: 520));

        expect(find.text('VITÓRIA!'), findsOneWidget);
        expect(find.text('+32 LP'), findsOneWidget);
        expect(find.text('CARTA DESTAQUE · MVP'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);
        expect(find.text('Kaelen #1904'), findsOneWidget);
        expect(find.text('JOGAR NOVAMENTE'), findsOneWidget);

        // Toca na carta MVP para abrir BattleCardPeekOverlay
        await tester.tap(find.text('Fênix Solar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 240));
        expect(find.text('MONSTRO · OURO'), findsOneWidget);
        expect(find.text('Mana: 3'), findsOneWidget);
        expect(find.text('1VB Ativo'), findsOneWidget);

        // Fecha o peek e envia pedido de amizade
        await tester.tapAt(const Offset(10, 10));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('MONSTRO · OURO'), findsNothing);

        await tester.tap(find.text('Adicionar Amigo'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Convite Enviado'), findsOneWidget);

        // Abre ReportScreen direto do pós-partida
        await tester.tap(find.text('Reportar Jogador'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('REPORTAR PROBLEMA OU JOGADOR'), findsOneWidget);
      },
    );

    testWidgets(
      'MissionsHubScreen resgata tudo nas Diárias e exibe Conquistas na aba Conquistas',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildLandscapeHarness(const MissionsHubScreen()),
        );
        await tester.pump(const Duration(milliseconds: 420));

        expect(find.text('Missões'), findsOneWidget);
        expect(find.text('Trilha Diária do Reino'), findsOneWidget);
        expect(find.text('70 / 100 pts'), findsOneWidget);
        expect(find.text('RESGATAR TUDO (3)'), findsOneWidget);

        await tester.tap(find.text('RESGATAR TUDO (3)'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('100 / 100 pts'), findsOneWidget);
        expect(find.text('TUDO RESGATADO'), findsOneWidget);

        // Alterna para aba Conquistas (compondo AchievementsGridPartial)
        await tester.tap(find.text('Conquistas'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Primeiro Duelo'), findsOneWidget);
        expect(find.text('Mestre do DUB'), findsOneWidget);
      },
    );

    testWidgets('BattleCardPeekOverlay renderiza standalone sem overflow',
        (tester) async {
      tester.view.physicalSize = const Size(915, 412);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildLandscapeHarness(
          const Scaffold(
            body: BattleCardPeekOverlay(
              card: BattleCardPeekData.fenixSolarSample,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 240));

      expect(find.text('Fênix Solar'), findsOneWidget);
      expect(find.text('Dano: 2d6'), findsOneWidget);
      expect(find.text('Tempo: 2'), findsOneWidget);
      expect(find.text('Elementos: Fogo · Luz · Vento'), findsOneWidget);
    });

    testWidgets(
      'MissionsHubScreen preserva estado ao reabrir sem duplicar moedas/dimas',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = AppServices.instance.wallet;
        final initialCoins = wallet.coins;
        final initialDiamonds = wallet.diamonds;

        await tester.pumpWidget(
          _buildLandscapeHarness(const MissionsHubScreen()),
        );
        await tester.pump(const Duration(milliseconds: 420));

        await tester.tap(find.text('RESGATAR TUDO (3)'));
        await tester.pump(const Duration(milliseconds: 220));

        final coinsAfterClaim = wallet.coins;
        final diamondsAfterClaim = wallet.diamonds;
        expect(coinsAfterClaim, greaterThan(initialCoins));
        expect(diamondsAfterClaim, greaterThan(initialDiamonds));
        expect(find.text('TUDO RESGATADO'), findsOneWidget);

        // Desmonta e reabre uma nova instância de MissionsHubScreen.
        await tester.pumpWidget(_buildLandscapeHarness(const SizedBox.shrink()));
        await tester.pump();

        await tester.pumpWidget(
          _buildLandscapeHarness(const MissionsHubScreen()),
        );
        await tester.pump(const Duration(milliseconds: 420));

        expect(find.text('100 / 100 pts'), findsOneWidget);
        expect(find.text('TUDO RESGATADO'), findsOneWidget);
        expect(find.textContaining('RESGATAR TUDO'), findsNothing);
        expect(wallet.coins, coinsAfterClaim);
        expect(wallet.diamonds, diamondsAfterClaim);
      },
    );

    testWidgets(
      'MatchFoundModal trata botão Recusar e timeout retornando outcomes distintos',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        MatchFoundOutcome? declineResult;
        final declineService = MatchFoundService(
          mode: GameMode.ranked,
          modeBadgeLabel: 'RANKED · BULLET · 12c',
          autoStartTimer: false,
        );
        addTearDown(declineService.dispose);

        await tester.pumpWidget(
          _buildLandscapeHarness(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      declineResult = await showMatchFoundModal(
                        context: context,
                        mode: GameMode.ranked,
                        modeBadgeLabel: 'RANKED · BULLET · 12c',
                        service: declineService,
                      );
                    },
                    child: const Text('OPEN_DECLINE'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_DECLINE'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        await tester.tap(find.text('Recusar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(declineResult, MatchFoundOutcome.declined);

        MatchFoundOutcome? timeoutResult;
        final timeoutService = MatchFoundService(
          mode: GameMode.classic,
          modeBadgeLabel: 'CLÁSSICO · BULLET · 12c',
          totalSeconds: 2,
          autoStartTimer: false,
        );
        addTearDown(timeoutService.dispose);

        await tester.pumpWidget(
          _buildLandscapeHarness(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      timeoutResult = await showMatchFoundModal(
                        context: context,
                        mode: GameMode.classic,
                        modeBadgeLabel: 'CLÁSSICO · BULLET · 12c',
                        service: timeoutService,
                      );
                    },
                    child: const Text('OPEN_TIMEOUT'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_TIMEOUT'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));

        timeoutService.tickSecond();
        timeoutService.tickSecond();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(timeoutResult, MatchFoundOutcome.timedOut);
      },
    );

    testWidgets(
      'PostMatchScreen renderiza estado de Derrota em carmesim e credita carteira idempotentemente',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final service = PostMatchService(
          summary: PostMatchSummary.defeatSample,
          wallet: wallet,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        final coinsBefore = wallet.coins;
        final diamondsBefore = wallet.diamonds;

        await tester.pumpWidget(
          _buildLandscapeHarness(PostMatchScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 520));

        expect(find.text('DERROTA'), findsOneWidget);
        expect(find.text('-18 LP'), findsOneWidget);

        // Verifica estilo carmesim/rubi do badge de LP na derrota.
        final lpBadgeText = tester.widget<Text>(find.text('-18 LP'));
        expect(lpBadgeText.style?.color, const Color(0xFFFF9EB0));
        final lpBadgeContainer = tester.widget<Container>(
          find.ancestor(
            of: find.text('-18 LP'),
            matching: find.byType(Container),
          ).first,
        );
        final lpDecoration = lpBadgeContainer.decoration as BoxDecoration?;
        expect(lpDecoration?.color, const Color(0x44D93B58));

        // Crédito idempotente na carteira (exatamente 1x).
        expect(service.rewardsCredited, isTrue);
        expect(
          wallet.coins,
          coinsBefore + PostMatchSummary.defeatSample.earnedCoins,
        );
        expect(
          wallet.diamonds,
          diamondsBefore + PostMatchSummary.defeatSample.earnedDimas,
        );

        service.claimMatchRewardsOnce();
        expect(
          wallet.coins,
          coinsBefore + PostMatchSummary.defeatSample.earnedCoins,
        );
        expect(
          wallet.diamonds,
          diamondsBefore + PostMatchSummary.defeatSample.earnedDimas,
        );
      },
    );
  });
}
