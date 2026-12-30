---
name: magic-king-dev
description: >-
  Especialista em desenvolvimento Dart, Flutter, Flame e engenharia de software (SOLID,
  Clean Code, Clean Architecture, Design Patterns, Refatoração, TDD e estilo do código)
  para o projeto Magic King (TCG digital em landscape). Use esta skill ao implementar ou
  refatorar telas Flutter, services de módulo, componentes/widgets, mecânicas de batalha e
  tabuleiro no Flame, modelos de domínio (D×B×Q, cartas, Ciclo Temporal, Dub, combate por
  dados), gerenciamento de estado, otimizações de performance ou testes automatizados.
---

# Magic King Dev — Engenharia, Arquitetura, Dart, Flutter & Flame

Guia operacional, governança arquitetural, padrões de engenharia e convenções de código do **Magic King** (TCG estratégico em campo `D × B × Q`, Ciclo Temporal com *Dub* e combate dual por dados).

---

## Regras Pinadas (Inegociáveis)

### 1. Gate de Aprovação Arquitetural (OBRIGATÓRIO)
**Nenhuma modificação arquitetural pode ser executada sem aprovação explícita do usuário.**

Configura modificação arquitetural: criar/mover/remover camadas ou módulos, alterar fronteiras entre `screens`/`services`/`models`/`game`/`core`, introduzir ou trocar state management, DI, roteamento, persistência ou dependência estrutural, alterar contratos centrais da engine (`BattleField`, `ActionPipeline`, `CardDefinition`/`CardInstance`, `MatchFacade`) ou criar/alterar ADRs.

**Fluxo obrigatório antes de qualquer alteração arquitetural:**
1. **Pare antes de editar código arquitetural.**
2. **Invoque um subagente com a skill `senior-architect`** (`/home/kkphoenix/.gemini/antigravity-cli/skills/architect/SKILL.md`, via `invoke_subagent` com `Role: "Senior Architect"`) instruindo-o a ler essa skill, analisar a proposta/trade-offs frente à arquitetura do Magic King e **formular perguntas e recomendações técnicas**.
3. **Apresente a análise e as perguntas do arquiteto ao usuário** e **aguarde a aprovação explícita do usuário** antes de implementar qualquer mudança arquitetural.

### 2. Service por Módulo de Tela (OBRIGATÓRIO)
**Cada tela em `lib/screens/<feature>/` deve ter um `service` próprio dentro do módulo da tela** (`lib/screens/<feature>/services/<feature>_service.dart`):
- **Responsabilidade do Service:** todas as comunicações (repositórios, mocks da Fase 1, API/WebSocket, storage, bridge com `MatchFacade`/Flame) e **tudo o que não diz respeito ao componente visual** (orquestração, validação, transformação de dados, efeitos colaterais).
- **Responsabilidade da Tela / `components/` / `partials/`:** estritamente layout, renderização, animações e estado efêmero de UI, delegando ações ao service.

### 3. Alta Coesão, Baixo Acoplamento e Interfaces Explícitas (OBRIGATÓRIO)
**Todo código do projeto — services, modelos, controllers, widgets, componentes, parciais e métodos — deve ter alta coesão, baixo acoplamento e interfaces de classe explícitas e bem definidas:**
- **Interfaces explícitas (`abstract interface class`):** Todo service, repositório, adapter ou controller deve expor um contrato explícito em Dart (`abstract interface class I<Feature>Service`, ex.: `IHomeService`, `IProfileService`, `IConfigurationsService`, `IAchievementsService`, `IReportService`). Telas e consumidores dependem sempre da **interface** (injetável via construtor opcional para testes e troca limpa de implementação), nunca da classe concreta.
- **Superfície pública mínima e intencional:** Exponha na interface da classe apenas o contrato estritamente necessário (estado somente-leitura + comandos claros). Mantenha helpers, builders internos, sub-widgets auxiliares e detalhes de implementação privados (`_...`).
- **Alta coesão em classes e métodos:** Cada classe e cada método cumpre **uma única responsabilidade clara** e curta; evite métodos genéricos ou "faz-tudo", acoplamento cruzado entre telas/componentes e vazamento de tipos internos.
- **Baixo acoplamento em UI:** Componentes e pop-ups recebem apenas os contratos/dados imutáveis e callbacks necessários (`VoidCallback`, `ValueChanged<T>`), sem acoplar navegação ou estado global dentro de widgets reutilizáveis.

---

## Resumo da Arquitetura do Magic King

- **Estratégia:** UI-First com mocks (Fase 1) → Monolito Modular + Clean Architecture (`domain / application / infrastructure / presentation`) → **Engine 100% Dart puro** (offline + servidor autoritativo em Dart) → Integração Flame/Flutter → Online.
- **Stack:** Dart `^3.12.0`, Flutter (Material 3, modo escuro, **landscape fixo `915×412`** via `flutter_screenutil`), Flame `^1.38.0`, `google_fonts`, `flutter_animate`, `lucide_icons_flutter`.
- **Estrutura atual (`lib/`):**
  - `lib/core/` — Design System *Starry Bubble Glass* (`theme/app_theme.dart`, `app_colors.dart`, `app_typography.dart`, `app_radius.dart`, `app_tokens.dart` gerado por `scripts/sync_tokens.py`), `app_icons.dart`, `game_mode.dart`.
  - `lib/models/` — domínio puro em Dart (sem Flutter nem Flame).
  - `lib/game/` *(batalha no Flame)* — adaptador visual 60–120 FPS (`FlameGame`, `BattleWorld`, câmera, VFX).
  - `lib/screens/<feature>/` — `<feature>_screen.dart`, `components/`, `partials/` e **`services/<feature>_service.dart`**.
  - `lib/widgets/` — componentes reutilizáveis globais (promovidos quando usados em 2+ features) e `popUps/`.
- **Regra das 3 Camadas:**
  1. **Domain (Dart puro):** geometria `D × B × Q` (5 Dados `D1..D5`, custo `B`, matriz compacta de Quadrados `Q`), 600+ cartas (`CardDefinition` vs `CardInstance`), `MatchStateMachine`, `Command Pattern`, `ActionPipeline` com `ReactionWindow` LIFO, Ciclo Temporal + `DUB`, `1VB` e combate dual por dados.
  2. **Engine Visual (Flame):** apenas 60–120 FPS; consome `DomainEvents` da `MatchFacade` via service do módulo `field`.
  3. **UI & Fluxo (Flutter + Overlays):** telas, HUD, diálogos e tooltips — nunca desenhar menus/textos ricos no `Canvas` do Flame.

---

## Fluxo de Trabalho (Progressive Disclosure)

1. **Verifique se há impacto arquitetural:** se sim, execute obrigatoriamente o **Gate de Aprovação Arquitetural** (`senior-architect` → aprovação do usuário).
2. **Leia apenas as referências relevantes** antes de codar:
   - **Mapa completo da arquitetura do projeto & regra de Services** → [references/project-architecture.md](./references/project-architecture.md)
   - **SOLID, Clean Code, Clean Arch, Design Patterns, Refatoração e TDD** → [references/engineering-architecture.md](./references/engineering-architecture.md)
   - **Estilo de código do autor & Arquitetura de Componentes/Widgets** → [references/style-and-components.md](./references/style-and-components.md)
   - **Dart 3.12+ (pattern matching, `sealed class`, determinismo, testes)** → [references/dart-best-practices.md](./references/dart-best-practices.md)
   - **Flutter (landscape `915×412`, tokens, Impeller, overlays, widget tests)** → [references/flutter-best-practices.md](./references/flutter-best-practices.md)
   - **Flame 1.38+ (FCS, câmera, zero-alloc, pooling, colisões, `flame_test`)** → [references/flame-best-practices.md](./references/flame-best-practices.md)
3. **Siga rigorosamente o estilo do repositório:** código em inglês, comentários/`///` em português do Brasil, imports absolutos `package:magic_king/...`, campos `final` acima do construtor `const` com `super.key`, `abstract final class` para namespaces, `.withValues(alpha: ...)` e *trailing commas*.
4. **Aplique TDD** em toda nova regra de domínio e rode a **Verificação Obrigatória** antes de encerrar.

---

## Anti-Padrões Proibidos

- **Mudança arquitetural sem gate:** alterar camadas, módulos, contratos centrais ou stack sem consultar o subagente `senior-architect` e sem aprovação do usuário.
- **Lógica/comunicação dentro do componente:** colocar chamadas de repositório, mock, API, storage ou regras da engine dentro de `Screen`/`components/`/`partials/` em vez do `services/<feature>_service.dart` do módulo.
- **Domínio acoplado à UI/Engine:** importar `flutter` ou `flame` em regras de domínio (`lib/models/` / engine).
- **Violações de SOLID / Clean Code / Contratos:** "God Classes", acoplar tela a implementação concreta em vez de `abstract interface class`, expor estado mutável ou helpers internos na interface pública da classe, métodos longos com múltiplas responsabilidades, `if/else` por tipo de carta no lugar de `sealed class`, métodos `_buildXxx()` gigantes em vez de widgets `const`, código comentado morto ou magic numbers.
- **Quebrar o estilo do projeto:** nomes de variáveis em português, imports relativos profundos (`../../`), `.withOpacity()` depreciado ou editar `app_tokens.dart` à mão.
- **Alocações no Game Loop:** criar `Vector2`, `Paint`, `Rect` ou coleções em `update(dt)` / `render(canvas)`.
- **Recriar `FlameGame` ou reconstruir `GameWidget` por HUD:** use sempre `GameWidget.controlled(gameFactory: ...)` e escope listeners **dentro** de cada overlay.
- **Estado `late final` em `onMount()`** ou **`dt` sem clamp** (`dt.clamp(0.0, 1 / 30)`).
- **Ignorar `SafeArea` / tokens:** cores ou fontes hardcoded em telas novas fora de `lib/core/theme/`.

---

## Verificação Obrigatória (Definition of Done)

Antes de encerrar qualquer implementação ou refatoração, execute e confirme:

```bash
flutter analyze && flutter test
```

Checklist final:
- [ ] Qualquer decisão/mudança arquitetural passou pelo subagente `senior-architect` e foi aprovada pelo usuário.
- [ ] Toda comunicação e lógica não-visual da tela está isolada em `lib/screens/<feature>/services/<feature>_service.dart`, exposta por uma `abstract interface class` explícita com superfície pública enxuta, alta coesão e baixo acoplamento.
- [ ] `flutter analyze` limpo (zero erros, sem imports não usados nem novos warnings).
- [ ] Regras de domínio/combate cobertas por testes determinísticos (AAA + `Random(seed)` / fakes em memória).
- [ ] Código segue o estilo do repositório (`references/style-and-components.md`), SOLID e Clean Code.
- [ ] Sem novas alocações por frame em `update()`/`render()` (quando tocar em Flame) e UI respeita `SafeArea` + tokens em landscape (`915×412`).
