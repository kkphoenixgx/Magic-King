import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/services/player_session_service.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/components/missions_top_cta_button.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/excalidraw_heart_icon.dart';
import 'package:magic_king/widgets/mystic_eye_widget.dart';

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

  group('HomeService (IHomeService)', () {
    test(
      'inicia conectado à sessão e carteira no modo Classic, formato Bullet e primeiro deck',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IHomeService service = HomeService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        expect(service.selectedMode, GameMode.classic);
        expect(service.selectedFormat, HomeMatchFormat.bullet);
        expect(service.selectedMatchFormat, MatchFormat.bullet);
        expect(service.showsFormatSelector, isTrue);
        expect(service.pendingMissionsCount, 4);
        expect(service.selectedDeck.name, 'Controle Temporal');
        expect(service.selectedDeck.mode, GameMode.classic);
        expect(service.selectedDeck.format, MatchFormat.bullet);
        expect(service.activeModeContent.heroTitle, 'DUELO CLÁSSICO');
        expect(service.activeModeContent.ctaSubtitle, 'CLÁSSICO · BULLET');
        expect(service.formatStatNumber(4850), '4,850');

        // Reage a créditos na carteira compartilhada
        wallet.creditCoins(150, reason: 'Teste de carteira');
        wallet.creditDiamonds(25, reason: 'Teste de dimas');
        expect(service.profile.coins, 5000);
        expect(service.profile.diamonds, 365);
      },
    );

    test(
      'atualiza conteúdo, subtítulo, progresso e visibilidade de formato ao alternar modos',
      () {
        final IHomeService service = HomeService();
        addTearDown(service.dispose);

        service.selectFormat(HomeMatchFormat.rapid);
        expect(service.activeModeContent.ctaSubtitle, 'CLÁSSICO · RAPID');

        service.selectMode(GameMode.story);
        expect(service.showsFormatSelector, isFalse);
        expect(service.activeModeContent.heroTitle, 'A TORRE DO TEMPO');
        expect(
          service.activeModeContent.progressBanner?.title,
          'CHEFE: GUARDIÃO',
        );

        service.selectMode(GameMode.ranked);
        expect(service.showsFormatSelector, isTrue);
        expect(service.activeModeContent.heroTitle, 'ARENA RANQUEADA');
        expect(service.activeModeContent.ctaSubtitle, 'RANKED · RAPID');
        expect(service.activeModeContent.progressBanner?.title, 'OURO II');

        service.selectMode(GameMode.custom);
        expect(service.showsFormatSelector, isFalse);
        expect(service.activeModeContent.heroTitle, 'SALA CUSTOMIZADA');
        expect(service.activeModeContent.ctaTitle, 'CRIAR SALA');
        expect(service.activeModeContent.progressBanner, isNull);
      },
    );

    test(
      'dispose() remove listeners sem destruir singletons compartilhados em AppServices',
      () {
        final service = HomeService();
        service.dispose();

        // Singletons devem continuar operando sem erro de ChangeNotifier descartado.
        expect(
          () => AppServices.instance.wallet.creditCoins(
            50,
            reason: 'Crédito pós-dispose',
          ),
          returnsNormally,
        );
        expect(
          () => AppServices.instance.session.selectMode(GameMode.ranked),
          returnsNormally,
        );
        expect(
          () => AppServices.instance.missionsHub.claimMission('daily_fogo_luz'),
          returnsNormally,
        );

        final nextService = HomeService();
        addTearDown(nextService.dispose);
        expect(nextService.selectedMode, GameMode.ranked);
        expect(nextService.profile.coins, WalletService.defaultInitialCoins + 200);
      },
    );

    test(
      'MatchFormat.custom normaliza para MatchFormat.normal ao trocar para Classic ou Ranked',
      () {
        final session = PlayerSessionService();
        final service = HomeService(session: session);
        addTearDown(() {
          service.dispose();
          session.dispose();
        });

        service.selectDeckById('abyss-dub');
        expect(service.selectedMode, GameMode.custom);
        expect(service.selectedMatchFormat, MatchFormat.custom);
        expect(service.showsFormatSelector, isFalse);

        service.selectMode(GameMode.classic);
        expect(service.selectedMode, GameMode.classic);
        expect(service.selectedMatchFormat, MatchFormat.normal);
        expect(service.selectedFormat, HomeMatchFormat.normal);
        expect(service.showsFormatSelector, isTrue);
        expect(service.activeModeContent.ctaSubtitle, 'CLÁSSICO · NORMAL');

        service.selectDeckById('abyss-dub');
        expect(service.selectedMatchFormat, MatchFormat.custom);

        service.selectMode(GameMode.ranked);
        expect(service.selectedMode, GameMode.ranked);
        expect(service.selectedMatchFormat, MatchFormat.normal);
        expect(service.selectedFormat, HomeMatchFormat.normal);
        expect(service.activeModeContent.ctaSubtitle, 'RANKED · NORMAL');
      },
    );

    test('formatStatNumber formata valores positivos, zero e negativos corretamente', () {
      final service = HomeService();
      addTearDown(service.dispose);

      expect(service.formatStatNumber(0), '0');
      expect(service.formatStatNumber(4850), '4,850');
      expect(service.formatStatNumber(-100), '-100');
      expect(service.formatStatNumber(-1000), '-1,000');
      expect(service.formatStatNumber(-1234567), '-1,234,567');
    });

    test(
      'pendingMissionsCount atualiza dinamicamente via IMissionsHubService até zerar',
      () {
        final missionsHub = AppServices.instance.missionsHub;
        final service = HomeService(missionsHub: missionsHub);
        addTearDown(service.dispose);

        expect(service.pendingMissionsCount, 4);

        missionsHub.selectTab(MissionsHubTab.diarias);
        missionsHub.claimAllAvailable();
        expect(service.pendingMissionsCount, 1);

        missionsHub.selectTab(MissionsHubTab.semanais);
        missionsHub.claimAllAvailable();
        expect(service.pendingMissionsCount, 0);
      },
    );

    test(
      'Regra A3: selecionar deck de outro modo sincroniza modo e formato automaticamente',
      () {
        final session = PlayerSessionService();
        final IHomeService service = HomeService(session: session);
        addTearDown(() {
          service.dispose();
          session.dispose();
        });

        // Fênix Veloz = Ranked / Rapid (20c)
        service.selectDeckById('solar-phoenix');
        expect(service.selectedDeck.name, 'Fênix Veloz');
        expect(service.selectedDeck.countBadge, '×20');
        expect(service.selectedMode, GameMode.ranked);
        expect(service.selectedFormat, HomeMatchFormat.rapid);
        expect(service.selectedMatchFormat, MatchFormat.rapid);
        expect(service.activeModeContent.ctaSubtitle, 'RANKED · RAPID');

        // Abismo DUB = Custom / Custom (40c)
        service.selectDeckById('abyss-dub');
        expect(service.selectedDeck.name, 'Abismo DUB');
        expect(service.selectedDeck.countBadge, '×40');
        expect(service.selectedMode, GameMode.custom);
        expect(service.selectedMatchFormat, MatchFormat.custom);
        expect(service.activeModeContent.ctaTitle, 'CRIAR SALA');

        // Vanguarda do Tempo = Story / Normal (25c)
        service.selectDeckById('story-vanguard');
        expect(service.selectedMode, GameMode.story);
        expect(service.selectedFormat, HomeMatchFormat.normal);
        expect(service.showsFormatSelector, isFalse);
      },
    );
  });

  group('HomeScreen widget (landscape 915×412)', () {
    testWidgets(
      'renderiza Classic sem Olho Místico, botão Missões com bolinha vermelha e ExcalidrawHeartIcon sem ♥',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final service = HomeService();
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _buildLandscapeHarness(HomeScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('DUELO CLÁSSICO'), findsOneWidget);
        expect(find.text('Aethelgard'), findsOneWidget);
        expect(find.text('4,850'), findsOneWidget);
        expect(find.text('JOGAR'), findsOneWidget);
        expect(find.text('CLÁSSICO · BULLET'), findsOneWidget);

        // Olho Místico não deve aparecer na Home
        expect(find.byType(MysticEyeWidget), findsNothing);

        // Botão Missões com bolinha vermelha de atenção
        expect(find.text('Missões'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('missions_attention_dot')),
          findsOneWidget,
        );
        expect(find.byTooltip('Missões'), findsOneWidget);

        // ExcalidrawHeartIcon renderizado nas 3 pílulas de formato e zero emoji ♥
        expect(find.byType(ExcalidrawHeartIcon), findsNWidgets(3));
        expect(find.textContaining('♥'), findsNothing);

        // Alterna formato para Rapid
        await tester.tap(find.text('Rapid'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('CLÁSSICO · RAPID'), findsOneWidget);
      },
    );

    testWidgets(
      'oculta pílulas Bullet/Rapid/Normal no Modo História e restaura ao sair',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final service = HomeService();
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _buildLandscapeHarness(HomeScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('Bullet'), findsOneWidget);
        expect(find.text('Rapid'), findsOneWidget);
        expect(find.text('Normal'), findsOneWidget);

        // Alterna para Story: pílulas de formato desaparecem
        await tester.tap(find.text('Story'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('A TORRE DO TEMPO'), findsOneWidget);
        expect(find.text('CHEFE: GUARDIÃO'), findsOneWidget);
        expect(find.text('Bullet'), findsNothing);
        expect(find.text('Rapid'), findsNothing);
        expect(find.text('Normal'), findsNothing);

        // Alterna para Rank: pílulas reaparecem
        await tester.tap(find.text('Rank'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('ARENA RANQUEADA'), findsOneWidget);
        expect(find.text('OURO II'), findsOneWidget);
        expect(find.text('Bullet'), findsOneWidget);
        expect(find.text('Rapid'), findsOneWidget);
        expect(find.text('Normal'), findsOneWidget);

        // Alterna para Custom
        await tester.tap(find.text('Custom'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('SALA CUSTOMIZADA'), findsOneWidget);
        expect(find.text('CRIAR SALA'), findsOneWidget);
      },
    );

    testWidgets(
      'Regra A3 na UI: escolher deck de outro modo no dropdown troca modo e formato na Home',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final service = HomeService();
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _buildLandscapeHarness(HomeScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        // Abre dropdown de deck ativo
        await tester.tap(find.text('Controle Temporal'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));

        // Badges explícitos de modo visíveis no seletor
        expect(find.text('Fênix Veloz'), findsOneWidget);
        expect(find.text('Abismo DUB'), findsOneWidget);
        expect(find.text('Ranked'), findsOneWidget);

        // Seleciona Fênix Veloz (Ranked · Rapid)
        await tester.tap(find.text('Fênix Veloz'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));

        expect(service.selectedMode, GameMode.ranked);
        expect(service.selectedFormat, HomeMatchFormat.rapid);
        expect(find.text('ARENA RANQUEADA'), findsOneWidget);
        expect(find.text('RANKED · RAPID'), findsOneWidget);

        // Reabre e seleciona Abismo DUB (Custom · Custom)
        await tester.tap(find.text('Fênix Veloz'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));

        await tester.tap(find.text('Abismo DUB'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));

        expect(service.selectedMode, GameMode.custom);
        expect(service.selectedMatchFormat, MatchFormat.custom);
        expect(find.text('SALA CUSTOMIZADA'), findsOneWidget);
        expect(find.text('CRIAR SALA'), findsOneWidget);
      },
    );

    testWidgets(
      'MissionsTopCtaButton oculta bolinha vermelha quando pendingMissionsCount == 0',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildLandscapeHarness(
            Scaffold(
              body: Center(
                child: MissionsTopCtaButton(
                  pendingCount: 0,
                  onTap: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 120));

        expect(find.text('Missões'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('missions_attention_dot')),
          findsNothing,
        );

        // Também valida via HomeScreen quando todas as missões do singleton são resgatadas.
        final missionsHub = AppServices.instance.missionsHub;
        missionsHub.selectTab(MissionsHubTab.diarias);
        missionsHub.claimAllAvailable();
        missionsHub.selectTab(MissionsHubTab.semanais);
        missionsHub.claimAllAvailable();
        expect(missionsHub.totalClaimableAcrossAllTabs, 0);

        await tester.pumpWidget(_buildLandscapeHarness(const HomeScreen()));
        await tester.pump(const Duration(milliseconds: 450));

        expect(
          find.byKey(const ValueKey<String>('missions_attention_dot')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'JadeWaveWidget renderiza em Size(1, 1) sem loop infinito ou erro de pintura',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _buildLandscapeHarness(
            const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 1,
                  height: 1,
                  child: JadeWaveWidget(
                    style: AppModeStyle.classic,
                    width: 1,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Dispara transição de modo (surge) também em tamanho minúsculo.
        await tester.pumpWidget(
          _buildLandscapeHarness(
            const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 1,
                  height: 1,
                  child: JadeWaveWidget(
                    style: AppModeStyle.ranked,
                    width: 1,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 180));

        expect(find.byType(JadeWaveWidget), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Tocar na pílula de Diamantes na Home abre Loja Real diretamente na aba Dimas (pagamento e conversão)',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_buildLandscapeHarness(const HomeScreen()));
        await tester.pump(const Duration(milliseconds: 450));

        await tester.tap(find.text('340'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 420));

        expect(find.text('Loja Real'), findsOneWidget);
        expect(find.text('100 Dimas'), findsWidgets);
        expect(find.text('Bolsa de 1.000 Moedas'), findsWidgets);
      },
    );
  });
}
