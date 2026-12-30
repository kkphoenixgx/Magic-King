# Melhores Práticas de Flutter — Magic King

Diretrizes inspiradas em `flutter/agent-plugins` e nas convenções atuais do Magic King (mobile **landscape** `915x412`, Material 3, tema escuro).

---

## 1. Layout Landscape, Responsividade e SafeArea

- **Base de design:** `ScreenUtilInit(designSize: const Size(915, 412))` em `lib/main.dart`.
- **SafeArea obrigatória:** Sempre proteja áreas interativas de bordas do sistema (notch lateral, barra de gestos Android/iOS). Em fundos imersivos (arte de tela inteira), mantenha o background atrás da `SafeArea` e aplique `SafeArea` apenas no conteúdo/HUD.
- **Evite overflow em proporções 16:9 e 20:9:**
  - Prefira `Expanded`, `Flexible`, `LayoutBuilder` e `ConstrainedBox` em vez de larguras/alturas fixas rígidas que quebram em telas menores.
  - Alvos de toque (botões de ação, cartas selecionáveis, abas) devem ter área mínima confortável (**≥ 44–48dp**).
  - Em landscape, posicione ações primárias (ex.: *Jogar*, *Passar Turno*, *Dub*) nas zonas naturais dos polegares (cantos inferiores).

---

## 2. Design System & Consistência Visual

- **Fonte única da verdade:** Use sempre os tokens de `lib/core/theme/`:
  - Cores → `app_colors.dart`
  - Tipografia → `app_typography.dart` (use `fontFeatures: [FontFeature.tabularFigures()]` para contadores de vida, moedas, diamantes, turnos e dados)
  - Bordas/raios → `app_radius.dart`
  - Espaçamentos e tokens gerais → `app_tokens.dart`
- **Sincronização de tokens:** Se o design for atualizado a partir do arquivo `.fig` (`docs/design/`), verifique `scripts/sync_tokens.py` antes de editar tokens manualmente.
- **Iconografia:** Padronize com `lib/core/app_icons.dart` e `lucide_icons_flutter` — evite misturar famílias de ícones com pesos visuais incompatíveis.

---

## 3. Composição de Widgets e Performance (Impeller)

- **Widgets pequenos e `const`:** Quebre telas grandes em sub-widgets `StatelessWidget` privados/parciais com construtor `const` em vez de métodos auxiliares `_buildAlgo()` que forçam rebuild da árvore inteira.
- **Isole `setState` e listeners:** Envolva apenas a subárvore que realmente muda (ex.: `ValueListenableBuilder`, `ListenableBuilder`, ou `BlocBuilder`/`Consumer` caso adote `flutter_bloc`/`flutter_riverpod`).
- **Listas longas (Deck Composer, Loja, Conquistas):** Use `ListView.builder` / `GridView.builder` com `itemExtent` ou `cacheExtent` adequados; nunca instancie centenas de cartas de uma vez dentro de `SingleChildScrollView` + `Column`.
- **Cuidado com `saveLayer` no Impeller:** Evite `Opacity` animado envolvendo subárvores pesadas (prefira `FadeTransition`, `AnimatedOpacity` moderado ou `Color.withValues(alpha: ...)` direto na cor/decoração) e evite `BackdropFilter` em múltiplos cards simultâneos numa mesma lista rolável.
- **Pré-cache de imagens críticas:** Use `precacheImage(...)` em `didChangeDependencies` para fundos e artes de cartas principais para eliminar *pop-in* visual na primeira exibição.

---

## 4. Integração com Flame (`GameWidget` + Overlays)

- **Instância estável:** Use sempre `GameWidget.controlled(gameFactory: ...)` ou crie a instância no `initState()` de um `StatefulWidget` (nunca dentro do `build()`).
- **HUD como Overlays Flutter:**
  ```dart
  GameWidget<MagicKingGame>.controlled(
    gameFactory: () => MagicKingGame(mode: widget.mode),
    overlayBuilderMap: {
      'hud': (context, game) => BattleHudOverlay(game: game),
      'pause': (context, game) => PauseMenuOverlay(game: game),
      'gameOver': (context, game) => GameOverOverlay(game: game),
    },
    initialActiveOverlays: const ['hud'],
  )
  ```
- **Regra de ouro:** Os overlays escutam `ValueNotifier` / streams / Blocs / Riverpod internamente. O `GameWidget` em si **nunca** deve ser reconstruído quando muda vida, turno ou carta selecionada.

---

## 5. Testes de Widget (`flutter-add-widget-test`)

- Configure um tamanho de tela **landscape explícito** no teste para reproduzir o layout real do Magic King:
  ```dart
  tester.view.physicalSize = const Size(915, 412);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  ```
- Teste comportamento visível ao usuário (cliques, navegação entre telas, abertura/fechamento de pop-ups, exibição de estados vazios/erro), evitando acoplar testes a detalhes internos de implementação.
- Evite `pumpAndSettle()` quando houver animações infinitas (ex.: `flutter_animate` em loop ou partículas) — use `tester.pump(const Duration(milliseconds: ...))`.
