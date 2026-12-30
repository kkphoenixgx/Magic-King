import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/services/payment_gateway.dart';
import 'package:magic_king/main.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/popUps/selectMode/select_mode_pop_up.dart';
import 'package:magic_king/widgets/popUps/selectMode/services/select_mode_pop_up_service.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';

import 'journeys/all_screens_e2e_journeys.dart';
import 'robots/app_e2e_driver.dart';
import 'robots/screen_robots.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    AppServices.resetForTesting();
  });

  group('E2E Completo — Todas as Telas do Magic King (915×412)', () {
    testWidgets(
      'percorre Welcome, Home, Perfil, Config, Conquistas, Report, Deck, Loja, Story, Field e Pop-ups',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await runFullMagicKingE2EJourney(tester);
      },
    );

    testWidgets(
      'valida fluxo interativo de SelectModePopUp e StarryElementFilterDialog',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final IAppE2EDriver driver = FlutterAppE2EDriver(tester);
        SelectModeResult? confirmedResult;
        String? selectedElement = 'Tempo';

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(915, 412),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (_, _) => MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (_) => SelectModePopUp(
                                onConfirm: (result) => confirmedResult = result,
                              ),
                            );
                          },
                          child: const Text('OPEN_SELECT_MODE'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (dialogContext) =>
                                  StarryElementFilterDialog(
                                selectedElement: selectedElement,
                                onSelected: (value) {
                                  selectedElement = value;
                                  Navigator.of(dialogContext).pop();
                                },
                              ),
                            );
                          },
                          child: const Text('OPEN_ELEMENT_FILTER'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await driver.settleFrames();

        // Fluxo SelectModePopUp
        await driver.tapText('OPEN_SELECT_MODE');
        driver.expectTextVisible('SELECIONAR MODO & DECK');
        await driver.tapText('RANKED');
        await driver.tapFinder(find.textContaining('Rapid · 20c'));
        await driver.tapText('Fênix Veloz');
        await driver.tapText('CONFIRMAR MODO');
        expect(confirmedResult?.mode, GameMode.ranked);
        expect(confirmedResult?.format, HomeMatchFormat.rapid);
        expect(confirmedResult?.deck.name, 'Fênix Veloz');

        // Fluxo StarryElementFilterDialog
        await driver.tapText('OPEN_ELEMENT_FILTER');
        driver.expectTextVisible('ELEMENTO (19)');
        await driver.tapText('Fogo');
        expect(selectedElement, 'Fogo');

        await driver.tapText('OPEN_ELEMENT_FILTER');
        await driver.tapText('Limpar Filtros');
        expect(selectedElement, isNull);
      },
    );

    testWidgets(
      'R2 E2E: economia integrada (Pix + Dimas→Moedas), anti-duplicação de Missões, Recusar partida e Field → PostMatch',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        AppServices.resetForTesting(
          paymentGateway: SimulatedPaymentGateway(
            simulatedLatency: Duration.zero,
          ),
        );

        final IAppE2EDriver driver = FlutterAppE2EDriver(tester);
        final welcome = WelcomeRobot(driver);
        final home = HomeRobot(driver);
        final shop = ShopRobot(driver);
        final achievements = AchievementsRobot(driver);
        final popUps = PopUpsRobot(driver);
        final destination = PhaseOneDestinationRobot(driver);

        //? 1. Welcome -> Home
        await tester.pumpWidget(const MagicKingApp());
        await driver.settleFrames(steps: 10);
        await welcome.tapPlay();
        home.expectLoaded();
        driver.expectTextVisible('340');
        driver.expectTextVisible('4,850');

        //? 2. Home -> Loja -> Dimas -> Checkout Pix -> Conversão Dimas→Moedas -> Home
        await home.openShop();
        shop.expectLoaded();
        await driver.tapText('Dimas');
        shop.expectDimasLoaded();
        await driver.tapText('100 Dimas');
        await driver.tapText('COMPRAR');
        driver.expectTextVisible('CONFIRMAR PIX');
        await driver.tapText('CONFIRMAR PIX');
        driver.expectTextVisible('Pagamento aprovado!');
        await driver.tapText('CONCLUIR');

        await driver.tapText('Bolsa de 1.000 Moedas');
        await driver.tapText('CONVERTER');
        await shop.goBack();
        home.expectLoaded();
        // 340 + 100 - 50 = 390 Dimas | 4850 + 1000 = 5850 Moedas
        driver.expectTextVisible('390');
        driver.expectTextVisible('5,850');

        //? 3. Anti-duplicação de Missões (reabrir mantém TUDO RESGATADO)
        await home.openAchievements();
        achievements.expectMissionsLoaded();
        await achievements.claimAllDailyMissions();
        await achievements.goBack();
        home.expectLoaded();

        await home.openAchievements();
        driver.expectTextVisible('TUDO RESGATADO');
        await achievements.goBack();
        home.expectLoaded();

        //? 4. MatchFound Recusar permanece na Home; Aceitar -> PreMatch -> Field -> PostMatch -> Home
        await home.selectClassic();
        await home.tapPlayCta();
        driver.expectTextVisible('PARTIDA ENCONTRADA!');
        await driver.tapText('Recusar');
        home.expectLoaded();

        await home.tapPlayCta();
        await popUps.acceptMatchFound();
        await popUps.startPreMatchDuel();
        await destination.verifyFieldLoadedAndFinishVictory();
        driver.expectTextVisible('VITÓRIA!');
        driver.expectTextVisible('Fênix Solar');
        await driver.tapText('Voltar à Home');
        home.expectLoaded();

        await driver.settleFrames(steps: 4);
      },
    );
  });
}
