# Arquitetura do Projeto — Magic King (MK)

Mapa arquitetural real do **Magic King**, extraído de `lib/`, `docs/requisitos.md`, `docs/excalidraws/ARCHITECTURE.excalidraw` e `todo.md`.

> **Regra de Governança (Pinada):** Toda modificação nesta arquitetura exige consulta prévia a um subagente com a skill **`senior-architect`** (`/home/kkphoenix/.gemini/antigravity-cli/skills/architect/SKILL.md`) e **aprovação explícita do usuário** antes da execução.

---

## 1. Visão Arquitetural Geral

O Magic King segue uma estratégia evolutiva **UI-First → Monolito Modular + Clean Architecture → Engine 100% Dart Puro → Servidor Autoritativo em Dart**:

```text
┌───────────────────────────────────────────────────────────────────────┐
│ PRESENTATION — Flutter UI (landscape 915×412) + Flame (BattleWorld)  │
│  • lib/screens/<feature>/                                             │
│    ├── <feature>_screen.dart   (composição macro da tela)             │
│    ├── partials/               (partes/seções maiores da tela)        │
│    ├── components/             (componentes menores e atômicos)       │
│    └── services/               (I<Feat>Service + implementação)       │
│  • lib/widgets/ & popUps/      (Design System global compartilhado)   │
│  • lib/game/                   (Adaptador visual Flame 60–120 FPS)    │
├───────────────────────────────────────────────────────────────────────┤
│ APPLICATION — Fachadas, Casos de Uso, Controllers & Mocks (Fase 1)   │
│  • MatchFacade, IPlayerController (Humano / Bot / Remoto)             │
│  • Contratos de serviços e repositórios (trocáveis mock ↔ real)       │
├───────────────────────────────────────────────────────────────────────┤
│ DOMAIN — Engine 100% Dart Puro (zero Flutter, zero Flame)             │
│  • card-catalog  (600+ cartas: CardDefinition vs CardInstance, DSL)   │
│  • match         (BattleField D×B×Q, StateMachine, Commands, Pipeline)│
│  • match-history (DomainEvents / Steps imutáveis para Replay/VFX)     │
│  • deck          (Deck, Subdeck condicional, DeckValidator)           │
│  • user / shop   (Perfil, Elo, Conquistas, Wardrobe, Economia)        │
├───────────────────────────────────────────────────────────────────────┤
│ INFRASTRUCTURE — Persistência Local, WebSockets, Áudio, Assets        │
│  • Adaptadores concretos implementando contratos do Domain            │
└───────────────────────────────────────────────────────────────────────┘
```

**Por que a engine é 100% Dart puro?**
Para rodar localmente no Modo História / offline **e** ser reutilizada sem reescrita em um **servidor autoritativo em Dart** (WebSockets + anti-cheat) na Fase 5.

---

## 2. Estado Atual do Repositório (Fase 1 — UI-First com Mocks)

Estrutura ativa em `lib/`:
- **`lib/core/`**: Núcleo compartilhado.
  - `theme/`: Design System *Starry Bubble Glass* (`app_tokens.dart` gerado do OpenPencil por `scripts/sync_tokens.py`, `app_colors.dart` com `AppModeStyle`, `app_typography.dart`, `app_radius.dart`, `app_theme.dart`).
  - `app_icons.dart`: ícones padronizados (`lucide_icons_flutter`).
  - `game_mode.dart`: enum `GameMode { classic, ranked, story }`.
- **`lib/models/`**: Reservado para modelos/entidades de domínio em Dart puro.
- **`lib/screens/`**: Módulos de tela já estruturados:
  - Fluxo principal: `welcome/`, `home/`
  - Meta-jogo e montagem: `perfil/`, `shop/`, `deckComposer/`
  - Suporte e batalha: `story/`, `achievements/`, `configurations/`, `report/`, `field/`
- **`lib/widgets/`**: Widgets globais reutilizáveis (`bubble_button.dart`, `card.dart`, `home_green_buttons.dart`) e `popUps/` (`friends/`, `ranking/`, `selectMode/`).

---

## 3. Regra Pinada: Service por Módulo de Tela

Cada módulo em `lib/screens/<feature>/` possui seu próprio **`service`** dedicado:

```text
lib/screens/<feature>/
├── <feature>_screen.dart
├── components/
├── partials/
└── services/
    └── <feature>_service.dart
```

### Divisão Estrita de Responsabilidades
- **O que FICA no `<Feature>Service`:**
  - Todas as comunicações externas e internas (repositórios, dados mockados da Fase 1, API/WebSocket, storage local, bridge com `MatchFacade` / Flame).
  - Orquestração de fluxos, validação de ações, transformação/mapeamento de dados para a tela, efeitos colaterais e coordenação de estado não-visual.
  - **Tudo o que não diz respeito diretamente ao componente visual.**
- **O que FICA na Tela / `components/` / `partials/`:**
  - Layout, composição de widgets, tokens visuais, animações e estado estritamente efêmero de UI (hover, press, scroll, foco).
  - Disparo de intenções/callbacks para o `<Feature>Service` e consumo dos dados/estados expostos por ele.
- **Proibido:** Componente ou `Screen` acessando banco, HTTP, mock global ou manipulando diretamente regras da engine sem passar pelo service do módulo.

---

## 4. Arquitetura do Domínio do Jogo (Onda 1 — Engine Pura)

Extraída de `docs/requisitos.md`, `docs/excalidraws/ARCHITECTURE.excalidraw` e `todo.md`:

### 4.1. Geometria Espacial Oficial (`D × B × Q`)
- **`D` (Dado):** 5 zonas enfileiradas no campo (`D1` a `D5`, com defesas iniciais `1d6` em `D2` e `D4`).
- **`B` (Bloco):** custo/tempo de permanência em turnos dentro de um `D` para poder avançar ao próximo `D` (inicia em `B = 1`).
- **`Q` (Quadrado):** posição `(fila, índice)` dentro da matriz dinâmica de filas (`List<List<Square>>`) de cada `D`. **Invariante obrigatória:** sem `Q` vazio no meio da fila — compactação automática ao sair/morrer.
- **Zonas auxiliares:** Slot de `Carta Campo`, área de `1VB`, `Subdeck/Extra` (condicional) e `Ciclo` (cemitério rotativo).

### 4.2. Modelo de Cartas (`card-catalog`)
- Separar **`CardDefinition`** (imutável, catálogo de 600+ cartas) de **`CardInstance`** (estado mutável em partida: dano, `graveyardTurns`, progresso em `B`, buffs, equipamentos, status).
- **Tipos mutuamente exclusivos:** Tropa Invocada (`Troop_OP` / `OPG`), Tropa Enviada (`Troop_Env`), `Spell`, Proteção/Defesa, `Construction`, `Equipment`, `FieldCard`, `1VB` (remoção absoluta, não volta ao Ciclo) e `Archetype Card`.
- **Atributos estruturais (`ARCHITECTURE.excalidraw`):**
  - `Caracteristics`: `phantom`, `flyer`, `reaction`, `target`, `areaDamage`, `curse`.
  - `Layer`: `flying`, `underground`, `walking`.
  - `Element`: 19 elementos + Matriz de Prioridades Elementais (`→`, `+`, `T`, `⇧`).
  - Efeitos modelados como **Schema Data-Driven + `EffectBuilder`** (baseado no dicionário de símbolos em `docs/requisitos.md`).

### 4.3. Motor de Partida (`match` + `match-history`)
- **`MatchStateMachine`:** `Setup → TurnStart → ActionPhase → TurnEnd → MatchOver`.
- **`Command Pattern`:** ações livres em qualquer ordem dentro de `ActionPhase` (Invocar, Mover, Atacar, Ativar Efeito, Equipar, `DUB`, Passar Turno).
- **`ActionPipeline` + Stack LIFO (`ReactionWindow`):** `BEFORE → ReactionWindow → EXECUTE → AFTER → StateCheck`.
- **Sistema Dual de Combate:**
  - **Estático (tropas/construções com vida em dados):** subtração determinística de dados inteiros.
  - **Variável (PV de jogadores / HP numérico):** rolagem de dados com RNG *seeded* injetado.
- **Ciclo + `DUB`:** 1× por turno, reduz contador no Ciclo; ao chegar em `0`, retorna à mão.
- **`DomainEvents` / `Steps` imutáveis:** toda mutação emite eventos consumidos por Replay (`Last Plays`), Flame (animações) e Flutter Overlays (HUD).

---

## 5. Roadmap em Ondas (Alinhado ao `todo.md`)

1. **Fase 1 (Atual):** UI-First com telas e mocks por trás dos `<Feature>Service`s.
2. **Fase 2 (Onda 0):** Fechar pendências de regras (`docs/requisitos.md` §8), registrar ADRs (via `senior-architect` + aprovação do usuário) e definir State Management/DI.
3. **Fase 3 (Onda 1):** Engine pura em Dart (`match`, `card-catalog`, `match-history`) com TDD.
4. **Fase 4 (Onda 2):** Bridge `MatchFacade` ↔ `FieldService` ↔ Flame (`BattleWorld`) + Overlays Flutter + módulo `deck` + Bot/IA local (`IPlayerController`).
5. **Fase 5 (Onda 3):** Meta-jogo (`user`, `shop`), servidor autoritativo em Dart (WebSockets), matchmaking, amigos, chat e report.
