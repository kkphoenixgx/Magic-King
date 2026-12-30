import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/achievements/achievements_screen.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/configurations/partials/audio_settings_panel_partial.dart';
import 'package:magic_king/screens/configurations/partials/general_settings_panel_partial.dart';
import 'package:magic_king/screens/configurations/services/configurations_service.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/screens/perfil/components/edit_bio_dialog.dart';
import 'package:magic_king/screens/perfil/perfil_screen.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';
import 'package:magic_king/screens/report/report_screen.dart';
import 'package:magic_king/screens/report/services/report_service.dart';
import 'package:magic_king/widgets/popUps/cardZoom/card_zoom_modal.dart';
import 'package:magic_king/widgets/popUps/confirm/starry_confirm_modal.dart';
import 'package:magic_king/widgets/popUps/customRoom/custom_room_modal.dart';
import 'package:magic_king/widgets/popUps/customRoom/services/custom_room_modal_service.dart';
import 'package:magic_king/widgets/popUps/friends/friends_pop_up.dart';
import 'package:magic_king/widgets/popUps/friends/services/friends_pop_up_service.dart';
import 'package:magic_king/widgets/popUps/ranking/ranking_pop_up.dart';
import 'package:magic_king/widgets/popUps/ranking/services/ranking_pop_up_service.dart';
import 'package:magic_king/widgets/popUps/selectMode/select_mode_pop_up.dart';
import 'package:magic_king/widgets/popUps/selectMode/services/select_mode_pop_up_service.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';
import 'package:magic_king/widgets/starry_switch.dart';

Widget _landscapeApp(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(home: home),
  );
}

void _setLandscapeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(915, 412);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    AppServices.resetForTesting();
  });

  group('Services via Interfaces Explícitas', () {
    test('IProfileService atualiza bio, ignora espaços e aplica clamp em 90 chars', () {
      final IProfileService service = PerfilService();
      addTearDown(service.dispose);

      expect(service.identity.name, 'Aethelgard');
      expect(service.idCopied, isFalse);

      service.updateBio('Nova bio de teste');
      service.markIdCopied();

      expect(service.identity.bio, 'Nova bio de teste');
      expect(service.idCopied, isTrue);

      service.updateBio('     ');
      expect(service.identity.bio, 'Nova bio de teste');

      final oversizedBio = 'A' * 120;
      service.updateBio(oversizedBio);
      expect(service.identity.bio.length, 90);
      expect(service.identity.bio, 'A' * 90);
    });

    test('IConfigurationsService aplica clamps e alterna preferências', () {
      final IConfigurationsService service = ConfigurationsService();
      addTearDown(service.dispose);

      service.setMusicVolume(1.5);
      service.setEffectsVolume(-0.2);
      service.setConfirmDubAction(true);
      service.selectLanguage('English (US)');

      expect(service.musicVolume, 1.0);
      expect(service.effectsVolume, 0.0);
      expect(service.confirmDubAction, isTrue);
      expect(service.selectedLanguage, 'English (US)');
    });

    test('IAchievementsService resgata conquista elegível, incrementa total e credita carteira',
        () {
      final wallet = WalletService();
      final IAchievementsService service = AchievementsService(wallet: wallet);
      addTearDown(() {
        service.dispose();
        wallet.dispose();
      });

      final initialCoins = wallet.coins;
      final initialDiamonds = wallet.diamonds;

      expect(service.completedCount, 18);
      expect(service.claimAchievement('first-duel'), isTrue);
      expect(service.completedCount, 19);
      expect(wallet.coins, initialCoins + 150);
      expect(service.claimAchievement('first-duel'), isFalse);
      expect(wallet.coins, initialCoins + 150);
      expect(service.claimAchievement('power-1vb'), isTrue);
      expect(wallet.diamonds, initialDiamonds + 40);
      expect(service.claimAchievement('dub-master'), isFalse);
    });

    test('IReportService valida motivos múltiplos e bloqueia envio vazio', () {
      final IReportService service = ReportService();
      addTearDown(service.dispose);

      expect(service.canSubmit, isTrue);
      service.toggleReason(ReportReason.cheat);
      expect(service.canSubmit, isFalse);
      expect(service.submitReport(), isFalse);

      service.toggleReason(ReportReason.ruleBug);
      service.updateDescription('Carta travou no Dado 3.');
      expect(service.canSubmit, isTrue);
      expect(service.submitReport(), isTrue);
      expect(service.submitted, isTrue);
    });

    test('IFriendsPopUpService filtra amigos e aceita pedido pendente', () {
      final IFriendsPopUpService service = FriendsPopUpService();
      addTearDown(service.dispose);

      service.updateSearchQuery('Lyra');
      expect(service.visibleFriends.length, 1);

      service.updateSearchQuery('');
      final initialRequests = service.pendingCount;
      service.acceptRequest('req-solaris');
      expect(service.pendingCount, initialRequests - 1);
    });

    test('ISelectModePopUpService e ICustomRoomModalService mantêm estado', () {
      final ISelectModePopUpService selectService = SelectModePopUpService();
      final ICustomRoomModalService customService = CustomRoomModalService();
      addTearDown(() {
        selectService.dispose();
        customService.dispose();
      });

      selectService.selectMode(GameMode.ranked);
      selectService.selectFormat(HomeMatchFormat.normal);
      final result = selectService.buildResult();
      expect(result.mode, GameMode.ranked);
      expect(result.format, HomeMatchFormat.normal);

      customService.setDeckSize(40);
      customService.setTurnSeconds(60);
      final config = customService.buildConfig();
      expect(config.deckSize, 40);
      expect(config.turnSeconds, 60);
    });
  });

  group('Telas secundárias em Landscape (915×412)', () {
    testWidgets('PerfilScreen renderiza seções e abre zoom de carta no Main Deck',
        (tester) async {
      _setLandscapeSurface(tester);
      final service = PerfilService();
      addTearDown(service.dispose);

      await tester.pumpWidget(_landscapeApp(PerfilScreen(service: service)));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('PERFIL DO DUELISTA'), findsOneWidget);
      expect(find.text('Aethelgard'), findsOneWidget);
      expect(find.text('MAIN DECK'), findsOneWidget);
      expect(find.text('LAST PLAYS (HISTÓRICO)'), findsOneWidget);
      expect(find.text('vs Lyra_99'), findsOneWidget);

      await tester.tap(find.text('Rei Temporal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('GUARDIÃO TEMPORAL'), findsOneWidget);
    });

    testWidgets(
        'PerfilScreen modal de editar Bio adapta-se sem overflow com teclado aberto em landscape',
        (tester) async {
      _setLandscapeSurface(tester);
      final service = PerfilService();
      addTearDown(service.dispose);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(915, 412),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => MediaQuery(
            data: const MediaQueryData(
              size: Size(915, 412),
              viewInsets: EdgeInsets.only(bottom: 220),
            ),
            child: MaterialApp(home: PerfilScreen(service: service)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('BIO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('EDITAR BIO'), findsOneWidget);
      expect(find.text('SALVAR BIO'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Bio com teclado aberto');
      await tester.tap(find.text('SALVAR BIO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(service.identity.bio, 'Bio com teclado aberto');
    });

    testWidgets(
        'EditBioDialog preserva foco e EditableTextState quando viewInsets.bottom muda de 0 para > 0',
        (tester) async {
      _setLandscapeSurface(tester);
      final service = PerfilService();
      final keyboardInset = ValueNotifier<double>(0.0);
      addTearDown(() {
        service.dispose();
        keyboardInset.dispose();
      });

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(915, 412),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => ValueListenableBuilder<double>(
            valueListenable: keyboardInset,
            builder: (_, bottomInset, _) => MediaQuery(
              data: MediaQueryData(
                size: const Size(915, 412),
                viewInsets: EdgeInsets.only(bottom: bottomInset),
              ),
              child: MaterialApp(home: PerfilScreen(service: service)),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Abre o modal sem teclado (viewInsets.bottom == 0).
      await tester.tap(find.text('BIO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final initialEditableState =
          tester.state<EditableTextState>(find.byType(EditableText));
      expect(initialEditableState.widget.focusNode.hasFocus, isTrue);

      // Simula abertura do teclado virtual em landscape.
      keyboardInset.value = 220.0;
      await tester.pump();

      final afterKeyboardEditableState =
          tester.state<EditableTextState>(find.byType(EditableText));
      expect(identical(afterKeyboardEditableState, initialEditableState), isTrue);
      expect(afterKeyboardEditableState.widget.focusNode.hasFocus, isTrue);

      // Digita com o teclado aberto e salva a bio sem perder o foco.
      await tester.enterText(find.byType(TextField), 'Bio preservando foco');
      await tester.pump();
      expect(afterKeyboardEditableState.widget.focusNode.hasFocus, isTrue);

      await tester.tap(find.text('SALVAR BIO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(service.identity.bio, 'Bio preservando foco');
    });

    testWidgets(
      'EditBioDialog retorna null ao cancelar e exibe aviso sem fechar ao submeter só espaços',
      (tester) async {
        _setLandscapeSurface(tester);
        String? dialogResult = 'UNSET';

        await tester.pumpWidget(
          _landscapeApp(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      dialogResult = await showDialog<String>(
                        context: context,
                        builder: (_) =>
                            const EditBioDialog(initialBio: 'Bio inicial'),
                      );
                    },
                    child: const Text('OPEN_BIO'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_BIO'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        // Submeter só espaços exibe aviso e mantém o diálogo aberto.
        await tester.enterText(find.byType(TextField), '     ');
        await tester.tap(find.text('SALVAR BIO'));
        await tester.pump();
        expect(find.text('Digite ao menos 1 caractere.'), findsOneWidget);
        expect(find.text('EDITAR BIO'), findsOneWidget);

        // Cancelar pelo botão fechar retorna null.
        await tester.tap(find.byType(StarryCloseButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('EDITAR BIO'), findsNothing);
        expect(dialogResult, isNull);
      },
    );

    testWidgets('ConfigurationsScreen renderiza painéis e altera idioma',
        (tester) async {
      _setLandscapeSurface(tester);
      final service = ConfigurationsService();
      addTearDown(service.dispose);

      await tester.pumpWidget(
        _landscapeApp(ConfigurationsScreen(service: service)),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('CONFIGURAÇÕES'), findsOneWidget);
      expect(find.text('ÁUDIO & SOM'), findsOneWidget);
      expect(find.text('GRÁFICOS, IDIOMA & CONTA'), findsOneWidget);

      await tester.tap(find.text('Idioma: Português (Brasil)'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.text('English (US)'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Idioma: English (US)'), findsOneWidget);
    });

    testWidgets(
      'ConfigurationsScreen não reconstrói GeneralSettingsPanelPartial ao alterar musicVolume',
      (tester) async {
        _setLandscapeSurface(tester);
        final service = ConfigurationsService();
        addTearDown(service.dispose);

        await tester.pumpWidget(
          _landscapeApp(ConfigurationsScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 400));

        final audioBefore = tester.widget<AudioSettingsPanelPartial>(
          find.byType(AudioSettingsPanelPartial),
        );
        final generalBefore = tester.widget<GeneralSettingsPanelPartial>(
          find.byType(GeneralSettingsPanelPartial),
        );

        service.setMusicVolume(0.25);
        await tester.pump();

        final audioAfter = tester.widget<AudioSettingsPanelPartial>(
          find.byType(AudioSettingsPanelPartial),
        );
        final generalAfter = tester.widget<GeneralSettingsPanelPartial>(
          find.byType(GeneralSettingsPanelPartial),
        );

        expect(identical(audioBefore, audioAfter), isFalse);
        expect(identical(generalBefore, generalAfter), isTrue);
      },
    );

    testWidgets('AchievementsScreen resgata conquista e atualiza contador global',
        (tester) async {
      _setLandscapeSurface(tester);
      final service = AchievementsService();
      addTearDown(service.dispose);

      await tester.pumpWidget(
        _landscapeApp(AchievementsScreen(service: service)),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('CONQUISTAS'), findsOneWidget);
      expect(find.text('18 / 40 Concluídas'), findsOneWidget);

      await tester.tap(find.text('RESGATAR +150'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('19 / 40 Concluídas'), findsOneWidget);
    });

    testWidgets('ReportScreen seleciona motivos e envia reporte', (tester) async {
      _setLandscapeSurface(tester);
      final service = ReportService();
      addTearDown(service.dispose);

      await tester.pumpWidget(_landscapeApp(ReportScreen(service: service)));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('REPORTAR PROBLEMA OU JOGADOR'), findsOneWidget);
      expect(find.text('Trapaça / Hack'), findsOneWidget);

      await tester.tap(find.text('Bug Visual / UI'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(service.isReasonSelected(ReportReason.visualBug), isTrue);

      await tester.tap(find.text('REPORTAR'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('ENVIADO ✓'), findsOneWidget);
    });
  });

  group('Pop-ups, Modais & Selects em Landscape (915×412)', () {
    testWidgets('FriendsPopUp alterna abas e aceita pedido', (tester) async {
      _setLandscapeSurface(tester);
      final service = FriendsPopUpService();
      addTearDown(service.dispose);

      await tester.pumpWidget(
        _landscapeApp(Scaffold(body: FriendsPopUp(service: service))),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Lyra_Estrelar'), findsOneWidget);
      await tester.tap(find.text('Pedidos'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('ReiSolaris'), findsOneWidget);
    });

    testWidgets('SelectModePopUp, RankingPopUp e CustomRoomModal renderizam sem overflow',
        (tester) async {
      _setLandscapeSurface(tester);
      final selectService = SelectModePopUpService();
      final rankingService = RankingPopUpService();
      final customService = CustomRoomModalService();
      addTearDown(() {
        selectService.dispose();
        rankingService.dispose();
        customService.dispose();
      });

      await tester.pumpWidget(
        _landscapeApp(Scaffold(body: SelectModePopUp(service: selectService))),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('SELECIONAR MODO & DECK'), findsOneWidget);

      await tester.pumpWidget(
        _landscapeApp(Scaffold(body: RankingPopUp(service: rankingService))),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('RANKING GLOBAL'), findsOneWidget);
      expect(find.text('ReiSolaris'), findsOneWidget);

      await tester.pumpWidget(
        _landscapeApp(Scaffold(body: CustomRoomModal(service: customService))),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('SALA CUSTOMIZADA'), findsOneWidget);
      expect(find.text('CÓD: MK-8492'), findsOneWidget);
    });

    testWidgets('Selects, CardZoomModal e StarryConfirmModal renderizam limpos',
        (tester) async {
      _setLandscapeSurface(tester);
      final homeService = HomeService();
      addTearDown(homeService.dispose);

      await tester.pumpWidget(
        _landscapeApp(
          Scaffold(
            body: StarryDeckSelectDialog(
              decks: homeService.decks,
              selectedDeckId: homeService.selectedDeck.id,
              onDeckSelected: (_) {},
              onCreateDeckTap: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('CRIAR NOVO DECK'), findsOneWidget);

      await tester.pumpWidget(
        _landscapeApp(
          Scaffold(
            body: StarryElementFilterDialog(
              selectedElement: 'Tempo',
              onSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('ELEMENTO (19)'), findsOneWidget);
      expect(find.text('Limpar Filtros'), findsOneWidget);

      await tester.pumpWidget(
        _landscapeApp(
          const Scaffold(
            body: CardZoomModal(card: CardZoomData.guardianSample),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('GUARDIÃO TEMPORAL'), findsOneWidget);

      await tester.pumpWidget(
        _landscapeApp(
          Scaffold(
            body: StarryConfirmModal(
              title: 'CONFIRMAR COMPRA NA LOJA?',
              message:
                  'Deseja desbloquear "Skin Coroa Estrelada" por 180 Dimas?',
              onCancel: () {},
              onConfirm: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('CONFIRMAR COMPRA NA LOJA?'), findsOneWidget);
    });
  });
}
