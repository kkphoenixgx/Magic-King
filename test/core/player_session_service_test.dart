import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/services/player_session_service.dart';

void main() {
  group('MatchFormat', () {
    test('expõe specLabel sem emoji de coração', () {
      expect(MatchFormat.bullet.specLabel, '12c · 20HP');
      expect(MatchFormat.rapid.specLabel, '20c · 30HP');
      expect(MatchFormat.normal.specLabel, '25c · 40HP');
      expect(MatchFormat.custom.specLabel, '40c · 40HP');
      for (final format in MatchFormat.values) {
        expect(format.specLabel.contains('♥'), isFalse);
      }
    });
  });

  group('PlayerSessionService', () {
    test('faz fallback para defaultDecks quando initialDecks é vazio', () {
      final session = PlayerSessionService(initialDecks: const []);
      addTearDown(session.dispose);

      expect(session.decks, hasLength(PlayerSessionService.defaultDecks.length));
      expect(session.selectedDeckId, PlayerSessionService.defaultDecks.first.id);
      expect(session.selectedMode, PlayerSessionService.defaultDecks.first.mode);
      expect(
        session.selectedFormat,
        PlayerSessionService.defaultDecks.first.format,
      );
    });

    test('faz fallback para o primeiro deck quando initialDeckId não existe', () {
      final session = PlayerSessionService(initialDeckId: 'deck-inexistente');
      addTearDown(session.dispose);

      expect(session.selectedDeckId, PlayerSessionService.defaultDecks.first.id);
      expect(session.selectedDeck.id, PlayerSessionService.defaultDecks.first.id);
    });

    test('selectDeckById sincroniza modo e formato (Regra A3)', () {
      final session = PlayerSessionService();
      addTearDown(session.dispose);

      var notifications = 0;
      session.addListener(() => notifications++);

      // Deck inexistente não notifica.
      session.selectDeckById('nao-existe');
      expect(notifications, 0);

      // Seleciona deck Ranked/Rapid.
      session.selectDeckById('solar-phoenix');
      expect(session.selectedDeckId, 'solar-phoenix');
      expect(session.selectedMode, GameMode.ranked);
      expect(session.selectedFormat, MatchFormat.rapid);
      expect(notifications, 1);

      // Selecionar o mesmo deck já sincronizado é no-op.
      session.selectDeckById('solar-phoenix');
      expect(notifications, 1);

      // Troca o formato manualmente e seleciona o mesmo deck novamente -> restaura formato do deck.
      session.selectFormat(MatchFormat.bullet);
      expect(session.selectedFormat, MatchFormat.bullet);
      session.selectDeckById('solar-phoenix');
      expect(session.selectedFormat, MatchFormat.rapid);
    });

    test('normaliza MatchFormat.custom para normal ao mudar para classic ou ranked',
        () {
      final session = PlayerSessionService(
        initialMode: GameMode.custom,
        initialFormat: MatchFormat.custom,
      );
      addTearDown(session.dispose);

      // Mudar de custom para story mantém custom.
      session.selectMode(GameMode.story);
      expect(session.selectedMode, GameMode.story);
      expect(session.selectedFormat, MatchFormat.custom);

      // Mudar para classic normaliza custom -> normal.
      session.selectMode(GameMode.classic);
      expect(session.selectedMode, GameMode.classic);
      expect(session.selectedFormat, MatchFormat.normal);

      // Volta para custom e muda para ranked -> normaliza custom -> normal.
      session.selectMode(GameMode.custom);
      session.selectFormat(MatchFormat.custom);
      session.selectMode(GameMode.ranked);
      expect(session.selectedMode, GameMode.ranked);
      expect(session.selectedFormat, MatchFormat.normal);

      // Formatos padrão permanecem intactos ao trocar entre classic e ranked.
      session.selectFormat(MatchFormat.bullet);
      session.selectMode(GameMode.classic);
      expect(session.selectedFormat, MatchFormat.bullet);
    });

    test('upsertDeck atualiza deck ativo vs inativo e ignora id vazio', () {
      final session = PlayerSessionService();
      addTearDown(session.dispose);

      var notifications = 0;
      session.addListener(() => notifications++);

      // ID vazio ou apenas espaços é ignorado.
      session.upsertDeck(
        const PlayerDeckRecord(
          id: '',
          name: 'Inválido',
          archetype: 'Teste',
          mode: GameMode.classic,
          format: MatchFormat.bullet,
          cardCount: 12,
        ),
      );
      session.upsertDeck(
        const PlayerDeckRecord(
          id: '   ',
          name: 'Inválido 2',
          archetype: 'Teste',
          mode: GameMode.classic,
          format: MatchFormat.bullet,
          cardCount: 12,
        ),
      );
      expect(notifications, 0);
      expect(session.decks, hasLength(PlayerSessionService.defaultDecks.length));

      // Inserir novo deck não altera seleção atual.
      final activeBefore = session.selectedDeckId;
      session.upsertDeck(
        const PlayerDeckRecord(
          id: 'new-frost',
          name: 'Gelo Arcano',
          archetype: 'Gelo',
          mode: GameMode.ranked,
          format: MatchFormat.normal,
          cardCount: 25,
        ),
      );
      expect(session.decks.any((d) => d.id == 'new-frost'), isTrue);
      expect(session.selectedDeckId, activeBefore);
      expect(notifications, 1);

      // Atualizar deck inativo não muda selectedMode/selectedFormat.
      session.upsertDeck(
        const PlayerDeckRecord(
          id: 'new-frost',
          name: 'Gelo Arcano v2',
          archetype: 'Gelo',
          mode: GameMode.custom,
          format: MatchFormat.custom,
          cardCount: 40,
        ),
      );
      expect(session.selectedMode, GameMode.classic);
      expect(session.selectedFormat, MatchFormat.bullet);
      expect(notifications, 2);

      // Atualizar deck ativo sincroniza selectedMode e selectedFormat.
      session.upsertDeck(
        session.selectedDeck.copyWith(
          name: 'Controle Temporal v2',
          mode: GameMode.ranked,
          format: MatchFormat.normal,
          cardCount: 25,
        ),
      );
      expect(session.selectedDeck.name, 'Controle Temporal v2');
      expect(session.selectedMode, GameMode.ranked);
      expect(session.selectedFormat, MatchFormat.normal);
      expect(notifications, 3);
    });

    test('garante imutabilidade defensiva de decks e elementAssetPaths', () {
      final mutableElements = <String>['assets/images/elements/fogo.png'];
      final customDeck = PlayerDeckRecord(
        id: 'mutable-test',
        name: 'Fogo',
        archetype: 'Agressivo',
        mode: GameMode.classic,
        format: MatchFormat.bullet,
        cardCount: 12,
        elementAssetPaths: mutableElements,
      );

      final session = PlayerSessionService(initialDecks: [customDeck]);
      addTearDown(session.dispose);

      // Mutar a lista original não afeta o deck armazenado na sessão.
      mutableElements.add('assets/images/elements/agua.png');
      expect(session.selectedDeck.elementAssetPaths, hasLength(1));

      // Lista de decks e lista de elementos são imutáveis.
      expect(() => session.decks.clear(), throwsUnsupportedError);
      expect(
        () => session.selectedDeck.elementAssetPaths.add('x.png'),
        throwsUnsupportedError,
      );
    });
  });
}
