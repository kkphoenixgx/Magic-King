import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/main.dart';

import '../robots/app_e2e_driver.dart';
import '../robots/screen_robots.dart';

/// Executa a jornada E2E completa por todas as telas e overlays do Magic King
/// a partir do ponto de entrada real [MagicKingApp].
///
/// Telas cobertas:
/// 1. `WelcomeScreen`
/// 2. `HomeScreen` (modos Classic, Story, Ranked, Custom + formatos)
/// 3. `PerfilScreen` (+ `CardZoomModal` + modal editar Bio)
/// 4. `ConfigurationsScreen` (+ `StarryOptionSelectDialog` + Créditos + `StarryConfirmModal`)
/// 5. `ReportScreen`
/// 6. `AchievementsScreen`
/// 7. `DeckComposerScreen`
/// 8. `ShopSceen`
/// 9. `StoryScreen`
/// 10. `FieldScreen` (Classic, Ranked e via `CustomRoomModal`)
/// 11. Pop-ups/Selects na Home: `FriendsPopUp`, `RankingPopUp`, `StarryDeckSelectDialog`, `CustomRoomModal`.
Future<void> runFullMagicKingE2EJourney(WidgetTester tester) async {
  final IAppE2EDriver driver = FlutterAppE2EDriver(tester);
  final welcome = WelcomeRobot(driver);
  final home = HomeRobot(driver);
  final perfil = PerfilRobot(driver);
  final config = ConfigurationsRobot(driver);
  final achievements = AchievementsRobot(driver);
  final report = ReportRobot(driver);
  final deckComposer = DeckComposerRobot(driver);
  final shop = ShopRobot(driver);
  final popUps = PopUpsRobot(driver);
  final destination = PhaseOneDestinationRobot(driver);

  //? 1. Boot real do aplicativo (WelcomeScreen)
  await tester.pumpWidget(const MagicKingApp());
  await driver.settleFrames(steps: 10);
  welcome.expectLoaded();

  // Atalho direto Welcome -> Configurations -> Voltar
  await welcome.tapConfigurations();
  config.expectLoaded();
  await config.goBack();
  welcome.expectLoaded();

  // Atalho direto Welcome -> Achievements -> Voltar
  await welcome.tapAchievements();
  achievements.expectLoaded();
  await achievements.goBack();
  welcome.expectLoaded();

  //? 2. Welcome -> PLAY -> HomeScreen (todos os 4 modos + formatos)
  await welcome.tapPlay();
  home.expectLoaded();
  driver.expectTextVisible('DUELO CLÁSSICO');
  driver.expectTextVisible('CLÁSSICO · BULLET');

  await home.selectRapid();
  driver.expectTextVisible('CLÁSSICO · RAPID');
  await home.selectNormal();
  driver.expectTextVisible('CLÁSSICO · NORMAL');
  await home.selectBullet();
  driver.expectTextVisible('CLÁSSICO · BULLET');

  // Alterna Story (sem seletor de formato), Rank e Custom conferindo banners e CTAs
  await home.selectStory();
  driver.expectTextVisible('A TORRE DO TEMPO');
  driver.expectTextVisible('CHEFE: GUARDIÃO');
  driver.expectTextAbsent('Bullet');

  await home.selectRanked();
  driver.expectTextVisible('ARENA RANQUEADA');
  driver.expectTextVisible('OURO II');

  await home.selectCustom();
  driver.expectTextVisible('SALA CUSTOMIZADA');
  driver.expectTextVisible('CRIAR SALA');

  await home.selectClassic();
  driver.expectTextVisible('DUELO CLÁSSICO');

  //? 3. Overlays da Home: Deck Picker (Regra A3: troca modo + formato), Ranking e Amigos
  await home.openDeckPicker();
  await popUps.selectDeckFromDropdown('Fênix Veloz');
  driver.expectTextVisible('Fênix Veloz');
  driver.expectTextVisible('ARENA RANQUEADA');
  await home.selectClassic();

  await home.openRanking();
  await popUps.verifyRankingAndClose();

  await home.openFriends();
  await popUps.completeFriendsFlowAndClose();

  //? 4. Home -> PerfilScreen (ID, Bio, CardZoomModal, Payment -> Shop) -> Voltar
  await home.openProfile();
  perfil.expectLoaded();
  await perfil.copyPlayerId();
  await perfil.editBio('Duelista E2E dos 5 Dados');
  await perfil.inspectMainDeckCard();
  await perfil.openPayment();
  shop.expectDimasLoaded();
  await shop.goBack();
  perfil.expectLoaded();
  await perfil.goBack();
  home.expectLoaded();

  //? 5. Home -> MissionsHubScreen (Diárias + aba Conquistas) -> Voltar
  await home.openAchievements();
  achievements.expectMissionsLoaded();
  await achievements.claimAllDailyMissions();
  await achievements.openConquistasTab();
  driver.expectTextVisible('18 / 40 Concluídas');
  await achievements.claimReward('RESGATAR +150');
  driver.expectTextVisible('19 / 40 Concluídas');
  await achievements.claimReward('RESGATAR +40 💎');
  driver.expectTextVisible('20 / 40 Concluídas');
  await achievements.goBack();
  home.expectLoaded();

  //? 6. Home -> ConfigurationsScreen -> ReportScreen -> Voltar
  await home.openConfigurations();
  config.expectLoaded();
  await config.toggleFirstSwitch();
  await config.changeLanguage('Português (Brasil)', 'English (US)');
  await config.openAndCloseCredits();

  await config.openReport();
  report.expectLoaded();
  await report.toggleReason('Bug de Regra / Carta');
  await report.writeDescription('Teste E2E de envio de reporte.');
  await report.submit();
  await report.goBack();
  config.expectLoaded();
  await config.goBack();
  home.expectLoaded();

  //? 7. Navegação para todas as telas de destino (Deck Composer, Loja, Story, Field, Custom)
  await home.openDeckComposer();
  deckComposer.expectLoaded();
  await deckComposer.toggleReactionFilter();
  await deckComposer.switchDeckModeToRapidAndAddCard();
  await deckComposer.openElementDropUpAndFilterFogo();
  await deckComposer.openSellModalAndCancel();
  await deckComposer.goBack();
  home.expectLoaded();

  await home.openShop();
  shop.expectLoaded();
  await shop.rotateAndPurchaseFeaturedItem();
  await shop.goBack();
  home.expectLoaded();

  await home.selectStory();
  await home.tapPlayCta();
  await destination.verifyAndPop('StoryScreen works!');
  home.expectLoaded();

  await home.selectClassic();
  await home.tapPlayCta();
  await popUps.acceptMatchFound();
  await popUps.startPreMatchDuel();
  await destination.verifyFieldLoadedAndExit();
  home.expectLoaded();

  await home.selectRanked();
  await home.tapPlayCta();
  await popUps.acceptMatchFound();
  await popUps.startPreMatchDuel();
  await destination.verifyFieldLoadedAndExit();
  home.expectLoaded();

  await home.selectCustom();
  await home.tapCreateCustomRoom();
  await popUps.configureCustomRoomAndStart();
  await popUps.startPreMatchDuel();
  await destination.verifyFieldLoadedAndExit();
  home.expectLoaded();

  //? 8. Jornada final: Home -> Configurações -> Sair -> ConfirmModal -> Welcome
  await home.openConfigurations();
  config.expectLoaded();
  await config.logoutAndConfirm();
  welcome.expectLoaded();

  // Drena eventuais timers de transição curtos antes de encerrar o teste
  await driver.settleFrames(steps: 4);
}
