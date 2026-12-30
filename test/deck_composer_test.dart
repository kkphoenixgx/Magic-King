import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/services/player_session_service.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/deckComposer/components/magic_book_page_turner.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/popUps/cardZoom/card_zoom_modal.dart';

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

  group('DeckComposerService (IDeckComposerService)', () {
    test(
      'inicia com 16 cartas (2 páginas de 8), 3 decks salvos alinhados à sessão e Controle Temporal (12/12 Bullet)',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        expect(service.filteredCatalog.length, 16);
        expect(service.pageSize, 8);
        expect(service.currentPage, 0);
        expect(service.totalPages, 2);
        expect(service.canGoPreviousPage, isFalse);
        expect(service.canGoNextPage, isTrue);
        expect(
          service.currentPageCards.map((c) => c.name).toList(),
          [
            'Fênix Solar',
            'Guardião',
            'Muralha Jade',
            'Cajado Real',
            'Rosa Ferro',
            'Escudo Reação',
            'Torre Estrela',
            'Peça Mecânica',
          ],
        );

        expect(service.savedDecks.length, 3);
        expect(
          service.savedDecks.map((d) => d.id).toList(),
          ['temporal-control', 'solar-phoenix', 'abyss-dub'],
        );
        expect(service.activeDeck.id, 'temporal-control');
        expect(service.activeDeck.name, 'Controle Temporal');
        expect(service.activeMode, DeckFormatMode.bullet);
        expect(service.activeDeckGameMode, GameMode.classic);
        expect(service.activeDeckCount, 12);
        expect(service.activeDeckCapacity, 12);

        // Memoização (P2.2): leituras consecutivas retornam a mesma referência
        expect(identical(service.filteredCatalog, service.filteredCatalog), isTrue);
        expect(identical(service.activeDeckCards, service.activeDeckCards), isTrue);
      },
    );

    test(
      'invariante dos decks iniciais (R2-1): toda carta respeita ownedCopies e limite (1VB=1, padrão=3)',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        final catalogById = {
          for (final card in service.filteredCatalog) card.id: card,
        };
        final sessionDeckIds = session.decks.map((d) => d.id).toSet();

        for (final deck in service.savedDecks) {
          expect(
            sessionDeckIds,
            contains(deck.id),
            reason: 'Deck ${deck.id} deve estar alinhado com PlayerSessionService',
          );
          expect(
            deck.cardIds.length,
            lessThanOrEqualTo(deck.mode.maxCards),
            reason: 'Deck ${deck.id} excede capacidade do formato ${deck.mode}',
          );

          final counts = <String, int>{};
          for (final cardId in deck.cardIds) {
            counts[cardId] = (counts[cardId] ?? 0) + 1;
          }
          for (final entry in counts.entries) {
            final card = catalogById[entry.key];
            expect(card, isNotNull, reason: 'Carta ${entry.key} inexistente');
            final maxByRule = card!.isOnePerBattle ? 1 : 3;
            expect(
              entry.value,
              lessThanOrEqualTo(card.ownedCopies),
              reason:
                  'Deck ${deck.id}: ${card.id} tem ${entry.value} > ownedCopies ${card.ownedCopies}',
            );
            expect(
              entry.value,
              lessThanOrEqualTo(maxByRule),
              reason:
                  'Deck ${deck.id}: ${card.id} tem ${entry.value} > limite $maxByRule',
            );
          }
        }
      },
    );

    test(
      'pagina o Grimório com direção correta e reseta página ao mudar qualquer filtro',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        service.nextPage();
        expect(service.currentPage, 1);
        expect(service.pageTurnDirection, 1);
        expect(service.canGoPreviousPage, isTrue);
        expect(service.canGoNextPage, isFalse);
        expect(service.currentPageCards.length, 8);
        expect(service.currentPageCards.first.name, 'Corsário Fycol');

        service.previousPage();
        expect(service.currentPage, 0);
        expect(service.pageTurnDirection, -1);
        expect(service.currentPageCards.first.name, 'Fênix Solar');

        // Avança para página 2 e aplica filtro -> reseta automaticamente para 0
        service.goToPage(1);
        expect(service.currentPage, 1);
        service.toggleRank(DeckCardRank.gold);
        expect(service.currentPage, 0);
        expect(service.pageTurnDirection, 0);
        expect(service.totalPages, 1);
        expect(
          service.filteredCatalog.map((c) => c.name).toList(),
          ['Fênix Solar', 'Rosa Ferro', 'Lança Glacial', 'Cavaleiro Noturno'],
        );

        service.toggleRank(DeckCardRank.gold);
        expect(service.filteredCatalog.length, 16);

        service.goToPage(1);
        service.toggleReactionOnly();
        expect(service.currentPage, 0);
        expect(
          service.filteredCatalog.map((c) => c.name).toList(),
          ['Escudo Reação', 'Vento Celeste'],
        );
        service.toggleReactionOnly();

        service.goToPage(1);
        service.updateManaFilter('4 - 5');
        expect(service.currentPage, 0);
        expect(
          service.filteredCatalog.map((c) => c.name).toList(),
          [
            'Muralha Jade',
            'Cajado Real',
            'Torre Estrela',
            'Paladino Aurora',
            'Relógio Infinito',
            'Colosso Primordial',
          ],
        );
        service.updateManaFilter('');

        service.goToPage(1);
        service.updateDamageFilter('4d6');
        expect(service.currentPage, 0);
        expect(
          service.filteredCatalog.map((c) => c.name).toList(),
          ['Muralha Jade', 'Senhor Abismo'],
        );
      },
    );

    test('aplica regras de limite do modo, máximo de 3 cópias e limite 1VB', () {
      final wallet = WalletService();
      final session = PlayerSessionService();
      final IDeckComposerService service = DeckComposerService(
        wallet: wallet,
        session: session,
      );
      addTearDown(() {
        service.dispose();
        wallet.dispose();
        session.dispose();
      });

      // Em Bullet (12/12) não permite adicionar além da capacidade
      expect(service.addCardToDeck('peca_mecanica'), isFalse);
      expect(service.lastFeedback?.isError, isTrue);

      // Alterna para Rapid (20c)
      service.selectDeckMode(DeckFormatMode.rapid);
      expect(service.activeDeckCapacity, 20);

      // 1VB já possui 1 cópia no deck de fênix -> bloqueia 2ª cópia
      expect(service.addCardToDeck('cajado_real'), isFalse);
      expect(service.lastFeedback?.message, contains('1VB'));

      // Fênix Solar já possui 3 cópias -> bloqueia 4ª cópia
      expect(service.addCardToDeck('fenix_solar'), isFalse);

      // Peça Mecânica tem 0 cópias no deck -> permite adicionar
      expect(service.addCardToDeck('peca_mecanica'), isTrue);
      expect(service.activeDeckCount, 13);

      // Remover slot diminui contagem
      service.removeCardAtSlot(0);
      expect(service.activeDeckCount, 12);
    });

    test(
      'integra carteira (A1) na venda, sessão (A3) ao salvar/editar e carrega edições',
      () async {
        final wallet = WalletService(initialCoins: 4850);
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          editionLoadDelay: const Duration(milliseconds: 20),
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        final loadFuture = service.loadEditions();
        expect(service.isLoadingEditions, isTrue);
        await loadFuture;
        expect(service.isLoadingEditions, isFalse);
        expect(service.availableEditions.length, 7);
        expect(service.availableEditions, contains('Rosas de Ferro'));

        // A3: altera modo, formato, nome e salva -> sincroniza via upsertDeck sem duplicar
        service.selectDeckGameMode(GameMode.ranked);
        service.selectDeckMode(DeckFormatMode.rapid);
        service.updateDeckNameDraft('Fênix Estelar');
        service.saveCurrentDeck();
        expect(service.activeDeck.name, 'Fênix Estelar');

        final synced =
            session.decks.firstWhere((d) => d.id == 'temporal-control');
        expect(synced.name, 'Fênix Estelar');
        expect(synced.mode, GameMode.ranked);
        expect(synced.format, MatchFormat.rapid);
        expect(synced.cardCount, 12);
        expect(session.selectedMode, GameMode.ranked);
        expect(session.selectedFormat, MatchFormat.rapid);

        // Nome só com espaços mantém nome anterior sem apagar (B4)
        service.updateDeckNameDraft('    ');
        service.saveCurrentDeck();
        expect(service.activeDeck.name, 'Fênix Estelar');
        expect(service.deckNameDraft, 'Fênix Estelar');

        // A1: venda credita IWalletService e registra histórico
        service.selectCatalogCard('fenix_solar');
        expect(service.sellSelectedCard(), isTrue);
        expect(wallet.coins, 4900);
        expect(service.playerCoins, 4900);
        expect(wallet.transactions.first.title, 'Venda de carta: Fênix Solar');
        expect(wallet.transactions.first.coinsDelta, 50);
        expect(
          service.filteredCatalog
              .firstWhere((c) => c.id == 'fenix_solar')
              .ownedCopies,
          2,
        );
      },
    );

    test(
      'vender última cópia da última carta da Página 2 (R2-3) recua para página 0 com pageTurnDirection == -1 sem RangeError',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        // waitFilter == '1' retorna exatamente 9 cartas (8 na pág. 1 + 1 na pág. 2)
        service.updateWaitFilter('1');
        expect(service.filteredCatalog.length, 9);
        expect(service.totalPages, 2);

        service.nextPage();
        expect(service.currentPage, 1);
        expect(service.currentPageCards.length, 1);
        final lastPageCard = service.currentPageCards.single;
        expect(lastPageCard.id, 'cavaleiro_noturno');
        expect(lastPageCard.ownedCopies, 2);

        // Vende todas as cópias (2x) da única carta da Página 2
        service.selectCatalogCard(lastPageCard.id);
        expect(service.sellSelectedCard(), isTrue);
        expect(service.currentPage, 1);
        expect(service.sellSelectedCard(), isTrue);

        // Agora restam 8 cartas (1 página): recua para 0 com direção -1 sem RangeError
        expect(service.filteredCatalog.length, 8);
        expect(service.totalPages, 1);
        expect(service.currentPage, 0);
        expect(service.pageTurnDirection, -1);
        expect(service.currentPageCards.length, 8);
      },
    );

    test(
      'vender única carta visível sob filtro ativo (R2-4) deixa selectedCard == null sem selecionar carta oculta',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        service.updateSearchQuery('Torre Estrela');
        expect(service.filteredCatalog.map((c) => c.id).toList(), [
          'torre_estrela',
        ]);
        service.selectCatalogCard('torre_estrela');
        expect(service.selectedCard?.id, 'torre_estrela');

        expect(service.sellSelectedCard(), isTrue);
        expect(service.filteredCatalog, isEmpty);
        expect(service.selectedCard, isNull);
        expect(service.totalPages, 1);
        expect(service.currentPage, 0);
      },
    );

    test(
      'sellSelectedCard notifica listeners exatamente 1 vez (R2-5) e dispose() não descarta wallet compartilhado',
      () async {
        final wallet = WalletService(initialCoins: 1000);
        final session = PlayerSessionService();
        final service = DeckComposerService(
          editionLoadDelay: const Duration(milliseconds: 30),
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          wallet.dispose();
          session.dispose();
        });

        service.selectCatalogCard('fenix_solar');
        var notifications = 0;
        void listener() => notifications++;
        service.addListener(listener);

        expect(service.sellSelectedCard(), isTrue);
        expect(notifications, 1);
        expect(wallet.coins, 1050);

        service.removeListener(listener);

        // Dispara loadEditions e faz dispose antes de concluir -> não pode lançar erro
        final pendingLoad = service.loadEditions();
        service.dispose();
        await pendingLoad;

        // Wallet compartilhado continua totalmente operacional após dispose do service
        expect(() => wallet.creditCoins(25, reason: 'Teste pós-dispose'),
            returnsNormally);
        expect(wallet.coins, 1075);
      },
    );

    test(
      'canAddCardToDeck (R2-6) bloqueia deck cheio, 1VB duplicada, limite de 3 cópias e falta de cópias possuídas',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        // Deck cheio (12/12)
        final fullCheck = service.canAddCardToDeck('peca_mecanica');
        expect(fullCheck.canAdd, isFalse);
        expect(fullCheck.reason, contains('Deck cheio (12/12)'));

        // Alterna para Rapid (20c)
        service.selectDeckMode(DeckFormatMode.rapid);

        // Carta 1VB duplicada (cajado_real já tem 1 cópia)
        final oneVbCheck = service.canAddCardToDeck('cajado_real');
        expect(oneVbCheck.canAdd, isFalse);
        expect(oneVbCheck.reason, contains('1VB'));

        // Limite de 3 cópias (fenix_solar já tem 3 cópias)
        final maxThreeCheck = service.canAddCardToDeck('fenix_solar');
        expect(maxThreeCheck.canAdd, isFalse);
        expect(maxThreeCheck.reason, contains('3'));

        // Limite de cópias possuídas (guardiao tem 2 ownedCopies e já tem 2 no deck)
        final ownedCheck = service.canAddCardToDeck('guardiao');
        expect(ownedCheck.canAdd, isFalse);
        expect(ownedCheck.reason, contains('Sem cópias disponíveis'));

        // Carta válida (peca_mecanica: 0 no deck, 3 ownedCopies)
        final validCheck = service.canAddCardToDeck('peca_mecanica');
        expect(validCheck.canAdd, isTrue);
        expect(validCheck.reason, isNull);
      },
    );

    test(
      'DeckCatalogCard.toZoomData() (R2-7) trata damageText == "—" exibindo REAC/FIELD/MAGIC em vez de "— · 2 PV"',
      () {
        final wallet = WalletService();
        final session = PlayerSessionService();
        final IDeckComposerService service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        final escudo = service.filteredCatalog
            .firstWhere((c) => c.id == 'escudo_reacao');
        final escudoZoom = escudo.toZoomData();
        expect(escudoZoom.statLabel, 'REAC');
        expect(escudoZoom.statLabel, isNot(contains('—')));

        final torre = service.filteredCatalog
            .firstWhere((c) => c.id == 'torre_estrela');
        final torreZoom = torre.toZoomData();
        expect(torreZoom.statLabel, 'FIELD');
        expect(torreZoom.statLabel, isNot(contains('—')));

        final fenix =
            service.filteredCatalog.firstWhere((c) => c.id == 'fenix_solar');
        expect(fenix.toZoomData().statLabel, '2d6 · 2 PV');
      },
    );
  });

  group('DeckComposerScreen widget (landscape 915×412)', () {
    testWidgets(
      'renderiza Grimório paginado, zoom por toque, drag-and-drop, seleção para venda e drop-ups sem overflow',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService(initialCoins: 4850);
        final session = PlayerSessionService();
        final service = DeckComposerService(
          editionLoadDelay: const Duration(milliseconds: 120),
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(
            DeckComposerScreen(
              service: service,
              sellCountdownSeconds: 2,
              sellTickDuration: const Duration(milliseconds: 300),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 450));

        // Cabeçalho, decks salvos, indicador de página e cartas da página 1
        expect(find.text('Deck Composer'), findsOneWidget);
        expect(find.text('Meus decks'), findsOneWidget);
        expect(find.text('Pág. 1 / 2'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);
        expect(find.text('Guardião'), findsOneWidget);
        expect(find.text('Muralha Jade'), findsOneWidget);
        expect(find.text('Cajado Real'), findsOneWidget);
        expect(find.text('12/12'), findsOneWidget);
        expect(find.text('Arquetype'), findsOneWidget);
        expect(find.text('Vender carta'), findsOneWidget);

        //? Paginação estilo Livro Mágico com setas laterais
        await tester.tap(find.byTooltip('Próxima página'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 560));
        expect(find.text('Pág. 2 / 2'), findsOneWidget);
        expect(find.text('Corsário Fycol'), findsOneWidget);
        expect(find.text('Senhor Abismo'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsNothing);

        await tester.tap(find.byTooltip('Página anterior'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 560));
        expect(find.text('Pág. 1 / 2'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);

        //? Regra A4: toque simples abre CardZoomModal e NÃO adiciona ao deck
        await tester.tap(find.text('Fênix Solar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(find.byType(CardZoomModal), findsOneWidget);
        expect(find.text('FÊNIX SOLAR'), findsOneWidget);
        expect(service.activeDeckCount, 12);

        // Fecha o modal de zoom
        await tester.tapAt(const Offset(10, 10));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.byType(CardZoomModal), findsNothing);

        //? Alterna modo do deck para Rapid (20c) e testa Drag & Drop real
        await tester.tap(find.text('Rapid'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('12/20'), findsOneWidget);

        final cardCenter = tester.getCenter(find.text('Peça Mecânica'));
        final dropTargetCenter = tester.getCenter(
          find.byType(DragTarget<DeckCatalogCard>),
        );
        final gesture = await tester.startGesture(cardCenter);
        await tester.pump(const Duration(milliseconds: 240));
        await gesture.moveTo(dropTargetCenter);
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Solte para adicionar ao Deck'), findsOneWidget);

        await gesture.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(find.text('13/20'), findsOneWidget);
        expect(service.copiesInActiveDeck('peca_mecanica'), 1);

        //? Chip auxiliar 'Selecionar carta' + Vender carta + crédito na carteira (A1)
        final selectButtons = find.byTooltip('Selecionar carta');
        expect(selectButtons, findsNWidgets(8));
        // Seleciona o 2º card da página 1 ('Guardião', 45 moedas)
        await tester.tap(selectButtons.at(1));
        await tester.pump(const Duration(milliseconds: 160));
        expect(service.selectedCard?.id, 'guardiao');

        await tester.tap(find.text('Vender carta'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.text('VOCÊ TEM CERTEZA QUE DESEJA DELETAR ESSA CARTA?'),
          findsOneWidget,
        );
        expect(find.text('Guardião · +45 moedas'), findsOneWidget);
        expect(find.text('sim (2s)'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 650));
        expect(find.text('sim'), findsOneWidget);
        await tester.tap(find.text('sim'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.text('VOCÊ TEM CERTEZA QUE DESEJA DELETAR ESSA CARTA?'),
          findsNothing,
        );
        expect(wallet.coins, 4895);
        expect(service.playerCoins, 4895);

        //? Drop-Up CARD TYPE
        await tester.tap(find.text('CARD TYPE'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Tropa Invocada'), findsOneWidget);
        await tester.tap(find.text('Tropa Invocada'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Fênix Solar'), findsOneWidget);
        expect(find.text('Torre Estrela'), findsNothing);

        // Limpa filtro CARD TYPE
        await tester.tap(find.text('Tropa Invocada'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        await tester.tap(find.text('Tropa Invocada').first);
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Torre Estrela'), findsOneWidget);

        //? Drop-Up Elemento
        await tester.tap(find.text('Elemento'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Fogo'), findsOneWidget);
        expect(find.text('Primordial'), findsOneWidget);
        await tester.tap(find.text('Fogo'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Fênix Solar'), findsOneWidget);
        expect(find.text('Guardião'), findsNothing);

        // Limpa Elemento
        await tester.tap(find.text('Fogo'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        await tester.tap(find.text('Fogo').first);
        await tester.pump(const Duration(milliseconds: 220));

        //? Drop-Up EDITION (Loading -> Lista)
        await tester.tap(find.text('EDITION'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(find.text('Carregando...'), findsOneWidget);
        expect(find.text('Edições vindas do servidor'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 140));
        expect(find.text('The Staff'), findsOneWidget);
        await tester.tap(find.text('The Staff'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Cajado Real'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsNothing);

        //? Escolher Carta Arquétipo
        await tester.tap(find.text('Arquetype'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));
        expect(find.text('CARTA ARQUÉTIPO'), findsOneWidget);
        await tester.tap(find.text('Cajado Profecia'));
        await tester.pump(const Duration(milliseconds: 240));
        expect(find.text('Profecia'), findsOneWidget);
      },
    );

    testWidgets(
      'filtrar catálogo para 0 cartas (R2-2) mantém paginação segura e exibe mensagem vazia na UI',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final session = PlayerSessionService();
        final service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(DeckComposerScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        service.updateSearchQuery('carta_inexistente_xyz');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(service.filteredCatalog, isEmpty);
        expect(service.totalPages, 1);
        expect(service.currentPage, 0);
        expect(service.currentPageCards, isEmpty);
        expect(service.canGoPreviousPage, isFalse);
        expect(service.canGoNextPage, isFalse);
        expect(
          find.text('Nenhuma carta encontrada com os filtros atuais.'),
          findsOneWidget,
        );
        expect(find.text('Pág. 1 / 1'), findsOneWidget);
      },
    );

    testWidgets(
      'DragTarget exibe feedback de rejeição visual (R2-6) ao arrastar carta inválida e bloqueia soltar',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final session = PlayerSessionService();
        final service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(DeckComposerScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        // 1) Deck cheio (12/12): arrastar Peça Mecânica mostra "Deck cheio (12/12)"
        final pecaCenter = tester.getCenter(find.text('Peça Mecânica'));
        final dropTargetCenter = tester.getCenter(
          find.byType(DragTarget<DeckCatalogCard>),
        );
        final fullDrag = await tester.startGesture(pecaCenter);
        await tester.pump(const Duration(milliseconds: 240));
        await fullDrag.moveTo(dropTargetCenter);
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Deck cheio (12/12)'), findsOneWidget);
        expect(find.text('Solte para adicionar ao Deck'), findsNothing);
        await fullDrag.up();
        await tester.pump(const Duration(milliseconds: 200));
        expect(service.activeDeckCount, 12);

        // 2) Alterna para Rapid (20c) e arrasta Cajado Real (1VB já presente)
        await tester.tap(find.text('Rapid'));
        await tester.pump(const Duration(milliseconds: 200));
        final cajadoCenter = tester.getCenter(find.text('Cajado Real'));
        final oneVbDrag = await tester.startGesture(cajadoCenter);
        await tester.pump(const Duration(milliseconds: 240));
        await oneVbDrag.moveTo(dropTargetCenter);
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Máximo de 1 cópia (1VB)'), findsOneWidget);
        await oneVbDrag.up();
        await tester.pump(const Duration(milliseconds: 200));
        expect(service.activeDeckCount, 12);
      },
    );

    testWidgets(
      'swipe horizontal no MagicBookPageTurner (R2-8) alterna entre páginas do Grimório',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final session = PlayerSessionService();
        final service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(DeckComposerScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('Pág. 1 / 2'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);

        // Fling para a esquerda -> avança para Página 2
        await tester.fling(
          find.byType(MagicBookPageTurner),
          const Offset(-220, 0),
          600,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 560));

        expect(service.currentPage, 1);
        expect(service.pageTurnDirection, 1);
        expect(find.text('Pág. 2 / 2'), findsOneWidget);
        expect(find.text('Corsário Fycol'), findsOneWidget);

        // Fling para a direita -> retorna para Página 1
        await tester.fling(
          find.byType(MagicBookPageTurner),
          const Offset(220, 0),
          600,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 560));

        expect(service.currentPage, 0);
        expect(service.pageTurnDirection, -1);
        expect(find.text('Pág. 1 / 2'), findsOneWidget);
        expect(find.text('Fênix Solar'), findsOneWidget);
      },
    );

    testWidgets(
      'troca de GameMode do deck pela UI (R2-9) sincroniza PlayerSessionService',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final session = PlayerSessionService();
        final service = DeckComposerService(
          wallet: wallet,
          session: session,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
          session.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(DeckComposerScreen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        expect(service.activeDeckGameMode, GameMode.classic);
        expect(session.selectedMode, GameMode.classic);

        await tester.tap(find.byKey(const ValueKey<String>('deck_game_mode_ranked')));
        await tester.pump(const Duration(milliseconds: 220));
        expect(service.activeDeckGameMode, GameMode.ranked);
        expect(session.selectedMode, GameMode.ranked);
        expect(
          session.decks.firstWhere((d) => d.id == 'temporal-control').mode,
          GameMode.ranked,
        );

        await tester.tap(find.byKey(const ValueKey<String>('deck_game_mode_story')));
        await tester.pump(const Duration(milliseconds: 220));
        expect(service.activeDeckGameMode, GameMode.story);
        expect(session.selectedMode, GameMode.story);
        expect(
          session.decks.firstWhere((d) => d.id == 'temporal-control').mode,
          GameMode.story,
        );
      },
    );
  });
}
