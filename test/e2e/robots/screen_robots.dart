import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/screens/field/partials/field_arena_stage_partial.dart';
import 'package:magic_king/widgets/starry_switch.dart';

import 'app_e2e_driver.dart';

/// Robot coeso para interações na `WelcomeScreen`.
class WelcomeRobot {
  final IAppE2EDriver _driver;

  const WelcomeRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('Magic King');
    _driver.expectTextVisible('PLAY');
    _driver.expectTextVisible('CONFIGURATIONS');
    _driver.expectTextVisible('ACHIEVEMENTS');
  }

  Future<void> tapPlay() => _driver.tapText('PLAY');
  Future<void> tapConfigurations() => _driver.tapText('CONFIGURATIONS');
  Future<void> tapAchievements() => _driver.tapText('ACHIEVEMENTS');
}

/// Robot coeso para interações na `HomeScreen`.
class HomeRobot {
  final IAppE2EDriver _driver;

  const HomeRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('MAGIC KING');
    _driver.expectTextVisible('Aethelgard');
    _driver.expectTextVisible('Classic');
    _driver.expectTextVisible('Story');
    _driver.expectTextVisible('Rank');
    _driver.expectTextVisible('Custom');
  }

  Future<void> selectClassic() => _driver.tapText('Classic');
  Future<void> selectStory() => _driver.tapText('Story');
  Future<void> selectRanked() => _driver.tapText('Rank');
  Future<void> selectCustom() => _driver.tapText('Custom');

  Future<void> selectBullet() => _driver.tapText('Bullet');
  Future<void> selectRapid() => _driver.tapText('Rapid');
  Future<void> selectNormal() => _driver.tapText('Normal');

  Future<void> openProfile() => _driver.tapText('Aethelgard');
  Future<void> openDeckComposer() => _driver.tapText('Deck');
  Future<void> openShop() => _driver.tapText('Loja');
  Future<void> openFriends() => _driver.tapTooltip('Amigos');
  Future<void> openAchievements() => _driver.tapTooltip('Missões');
  Future<void> openConfigurations() => _driver.tapTooltip('Configurações');
  Future<void> openDeckPicker() => _driver.tapIcon(AppIcons.chevronDown);
  Future<void> openRanking() => _driver.tapText('RANKING');
  Future<void> tapPlayCta() => _driver.tapText('JOGAR');
  Future<void> tapCreateCustomRoom() => _driver.tapText('CRIAR SALA');
}

/// Robot coeso para interações na `PerfilScreen`.
class PerfilRobot {
  final IAppE2EDriver _driver;

  const PerfilRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('PERFIL DO DUELISTA');
    _driver.expectTextVisible('MAIN DECK');
    _driver.expectTextVisible('LAST PLAYS (HISTÓRICO)');
    _driver.expectTextVisible('vs Lyra_99');
  }

  Future<void> copyPlayerId() async {
    await _driver.tapText('ID #0482');
    _driver.expectTextVisible('ID COPIADO!');
  }

  Future<void> editBio(String newBio) async {
    await _driver.tapText('BIO');
    _driver.expectTextVisible('EDITAR BIO');
    await _driver.enterText(find.byType(TextField), newBio);
    await _driver.tapText('SALVAR BIO');
    _driver.expectTextVisible('"$newBio"');
  }

  Future<void> inspectMainDeckCard() async {
    await _driver.tapText('Rei Temporal');
    _driver.expectTextVisible('GUARDIÃO TEMPORAL');
    await _driver.tapFinder(find.byType(StarryCloseButton));
    _driver.expectTextAbsent('GUARDIÃO TEMPORAL');
  }

  Future<void> openPayment() => _driver.tapText('PAYMENT / COMPRAS');
  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot coeso para interações na `ConfigurationsScreen`.
class ConfigurationsRobot {
  final IAppE2EDriver _driver;

  const ConfigurationsRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('CONFIGURAÇÕES');
    _driver.expectTextVisible('ÁUDIO & SOM');
    _driver.expectTextVisible('GRÁFICOS, IDIOMA & CONTA');
  }

  Future<void> toggleFirstSwitch() async {
    await _driver.tapFinder(find.byType(StarrySwitch));
  }

  Future<void> changeLanguage(String currentLabel, String targetLanguage) async {
    await _driver.tapText('Idioma: $currentLabel');
    _driver.expectTextVisible('SELECIONAR IDIOMA');
    await _driver.tapText(targetLanguage);
    _driver.expectTextVisible('Idioma: $targetLanguage');
  }

  Future<void> openAndCloseCredits() async {
    await _driver.tapText('Créditos & Regras');
    _driver.expectTextVisible('CRÉDITOS & REGRAS');
    await _driver.tapFinder(find.byType(StarryCloseButton));
    _driver.expectTextAbsent('CRÉDITOS & REGRAS');
  }

  Future<void> openReport() => _driver.tapText('REPORTAR BUG / JOGADOR');

  Future<void> logoutAndConfirm() async {
    await _driver.tapText('Sair');
    _driver.expectTextVisible('SAIR DA CONTA?');
    await _driver.tapText('SAIR');
  }

  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot coeso para interações no `MissionsHubScreen` (incluindo aba `Conquistas`).
class AchievementsRobot {
  final IAppE2EDriver _driver;

  const AchievementsRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('Missões');
    _driver.expectTextVisible('Primeiro Duelo');
    _driver.expectTextVisible('Mestre do DUB');
    _driver.expectTextVisible('Poder 1VB');
  }

  void expectMissionsLoaded() {
    _driver.expectTextVisible('Missões');
    _driver.expectTextVisible('Trilha Diária do Reino');
    _driver.expectTextVisible('RESGATAR TUDO (3)');
  }

  Future<void> claimAllDailyMissions() async {
    await _driver.tapText('RESGATAR TUDO (3)');
    _driver.expectTextVisible('TUDO RESGATADO');
  }

  Future<void> openConquistasTab() async {
    await _driver.tapText('Conquistas');
    expectLoaded();
  }

  Future<void> claimReward(String buttonLabel) async {
    await _driver.tapText(buttonLabel);
  }

  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot coeso para interações na `ReportScreen`.
class ReportRobot {
  final IAppE2EDriver _driver;

  const ReportRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('REPORTAR PROBLEMA OU JOGADOR');
    _driver.expectTextVisible('Trapaça / Hack');
    _driver.expectTextVisible('Bug Visual / UI');
  }

  Future<void> toggleReason(String label) => _driver.tapText(label);

  Future<void> writeDescription(String text) =>
      _driver.enterText(find.byType(TextField), text);

  Future<void> submit() async {
    await _driver.tapText('REPORTAR');
    _driver.expectTextVisible('ENVIADO ✓');
  }

  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot coeso para fluxos de Pop-ups, Modais & Selects.
class PopUpsRobot {
  final IAppE2EDriver _driver;

  const PopUpsRobot(this._driver);

  Future<void> completeFriendsFlowAndClose() async {
    _driver.expectTextVisible('Kaelen');
    _driver.expectTextVisible('4 ONLINE');
    await _driver.tapText('Pedidos');
    _driver.expectTextVisible('ReiSolaris');
    await _driver.tapIcon(AppIcons.check);
    await _driver.tapText('Online (5)');
    _driver.expectTextVisible('ReiSolaris');
    await _driver.tapText('Copiar ID');
    _driver.expectTextVisible('Copiado!');
    await _driver.tapTooltip('Fechar Drawer');
  }

  Future<void> acceptMatchFound() async {
    _driver.expectTextVisible('PARTIDA ENCONTRADA!');
    await _driver.tapText('ACEITAR DUELO');
  }

  Future<void> startPreMatchDuel() async {
    _driver.expectTextVisible('Sala de Duelo');
    await _driver.tapText('Pronto!');
    _driver.expectTextVisible('TODOS PRONTOS!');
    await _driver.tapText('INICIAR DUELO');
  }

  Future<void> verifyRankingAndClose() async {
    _driver.expectTextVisible('RANKING GLOBAL');
    _driver.expectTextVisible('ReiSolaris');
    _driver.expectTextVisible('Aethelgard (Você)');
    await _driver.tapFinder(find.byType(StarryCloseButton));
    _driver.expectTextAbsent('RANKING GLOBAL');
  }

  Future<void> selectDeckFromDropdown(String deckName) async {
    _driver.expectTextVisible('CRIAR NOVO DECK');
    await _driver.tapText(deckName);
    _driver.expectTextAbsent('CRIAR NOVO DECK');
  }

  Future<void> configureCustomRoomAndStart() async {
    _driver.expectTextVisible('SALA CUSTOMIZADA');
    await _driver.tapText('CÓD: MK-8492');
    _driver.expectTextVisible('COPIADO!');
    await _driver.tapText('Convidar');
    _driver.expectTextVisible('Lyra_Estrelar');
    await _driver.tapText('INICIAR SALA');
  }
}

/// Robot coeso para interações na `DeckComposerScreen`.
class DeckComposerRobot {
  final IAppE2EDriver _driver;

  const DeckComposerRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('Deck Composer');
    _driver.expectTextVisible('Meus decks');
    _driver.expectTextVisible('Fênix Solar');
    _driver.expectTextVisible('Modo do Deck');
    _driver.expectTextVisible('12/12');
    _driver.expectTextVisible('Vender carta');
  }

  Future<void> toggleReactionFilter() async {
    await _driver.tapText('reaction');
    _driver.expectTextVisible('Escudo Reação');
    _driver.expectTextAbsent('Fênix Solar');
    await _driver.tapText('reaction');
    _driver.expectTextVisible('Fênix Solar');
  }

  Future<void> switchDeckModeToRapidAndAddCard() async {
    await _driver.tapText('Rapid');
    _driver.expectTextVisible('12/20');
    await _driver.tapTooltip('Próxima página');
    _driver.expectTextVisible('Pág. 2 / 2');
    await _driver.tapTooltip('Página anterior');
    _driver.expectTextVisible('Pág. 1 / 2');
    await _driver.longPressDrag(
      find.text('Peça Mecânica'),
      find.byType(DragTarget<DeckCatalogCard>),
    );
    _driver.expectTextVisible('13/20');
  }

  Future<void> openElementDropUpAndFilterFogo() async {
    await _driver.tapText('Elemento');
    _driver.expectTextVisible('Fogo');
    _driver.expectTextVisible('Primordial');
    await _driver.tapText('Fogo');
    _driver.expectTextVisible('Fênix Solar');
  }

  Future<void> openSellModalAndCancel() async {
    await _driver.tapTooltip('Selecionar carta');
    await _driver.tapText('Vender carta');
    _driver.expectTextVisible('VOCÊ TEM CERTEZA QUE DESEJA DELETAR ESSA CARTA?');
    _driver.expectTextVisible('sim (5s)');
    await _driver.tapText('não');
    _driver.expectTextAbsent('VOCÊ TEM CERTEZA QUE DESEJA DELETAR ESSA CARTA?');
  }

  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot coeso para interações na `ShopSceen` (`Loja Real`).
class ShopRobot {
  final IAppE2EDriver _driver;

  const ShopRobot(this._driver);

  void expectLoaded() {
    _driver.expectTextVisible('Loja Real');
    _driver.expectTextVisible('Verso Noite Real');
    _driver.expectTextVisible('Coroa Astral');
    _driver.expectTextVisible('COMPRAR');
  }

  void expectDimasLoaded() {
    _driver.expectTextVisible('Loja Real');
    _driver.expectTextVisible('100 Dimas');
    _driver.expectTextVisible('Bolsa de 1.000 Moedas');
  }

  Future<void> rotateAndPurchaseFeaturedItem() async {
    await _driver.tapText('Girar');
    await _driver.tapText('COMPRAR');
    _driver.expectTextVisible('EQUIPAR');
    await _driver.tapText('Wardrobe');
    _driver.expectTextVisible('Verso Noite Real');
  }

  Future<void> goBack() => _driver.tapIcon(AppIcons.arrowLeft);
}

/// Robot para telas ainda em estado base da Fase 1 (Story e Field),
/// validando abertura, loading isolado e retorno limpo na navegação E2E.
class PhaseOneDestinationRobot {
  final IAppE2EDriver _driver;

  const PhaseOneDestinationRobot(this._driver);

  Future<void> verifyAndPop(String expectedText) async {
    _driver.expectTextVisible(expectedText);
    await _driver.popCurrentRoute();
  }

  Future<void> verifyFieldLoadedAndExit() async {
    await _driver.settleFrames(
      steps: 8,
      stepDuration: const Duration(milliseconds: 120),
    );
    _driver.expectVisible(find.byType(FieldArenaStagePartial));
    _driver.expectTextVisible('CICLO');
    await _driver.tapTooltip('Menu da Partida');
    await _driver.tapText('Sair da Arena');
  }

  Future<void> verifyFieldLoadedAndFinishVictory() async {
    await _driver.settleFrames(
      steps: 8,
      stepDuration: const Duration(milliseconds: 120),
    );
    _driver.expectVisible(find.byType(FieldArenaStagePartial));
    _driver.expectTextVisible('CICLO');
    await _driver.tapTooltip('Menu da Partida');
    await _driver.tapText('Concluir Duelo (Vitória)');
  }
}
