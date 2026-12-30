# Engenharia de Software, Arquitetura & TDD — Magic King

Camada de fundamentos de engenharia (**SOLID, Clean Code, Clean Architecture, Arquitetura Modular, Design Patterns, Refatoração e TDD**) aplicada de forma **pragmática** ao Magic King (sem over-engineering e sem abstrações vazias).

---

## 1. SOLID Aplicado a Dart, Flutter e Flame

| Princípio | Aplicação prática no Magic King |
| :--- | :--- |
| **S — Single Responsibility (SRP)** | Cada classe/widget/componente tem **um único motivo para mudar**. Ex.: `BattleRules` calcula combate; `TroopComponent` apenas renderiza/anima a tropa no Flame; `BattleHudOverlay` apenas exibe vida/ações no Flutter. |
| **O — Open/Closed (OCP)** | Aberto para extensão, fechado para modificação. Novos tipos de carta, efeitos ou estilos de modo entram via `sealed class` / polimorfismo ou mapas de estratégia (`AppModeStyle.forMode`), sem editar 10 `if/else` espalhados. |
| **L — Liskov Substitution (LSP)** | Subtipos honram o contrato do tipo base sem lançar `UnimplementedError` nem exigir checagens de tipo para funcionar. Ex.: qualquer `CardEffect` ou `DeckRepository` pode substituir outro transparentemente. |
| **I — Interface Segregation (ISP)** | Prefira contratos pequenos e focados (`abstract interface class DiceRoller`, `DeckReader`, `MatchEventSink`) em vez de um "God Service" com 25 métodos. |
| **D — Dependency Inversion (DIP)** | O domínio (`models/` / `domain/`) **nunca** importa Flutter UI, Flame, HTTP ou banco local. Ele depende de abstrações (`Random`, `DeckRepository`), injetadas via construtor. |

---

## 2. Clean Architecture (Pragmática para o Projeto)

Mantenha a **Regra de Dependência sempre apontando para dentro** (Presentation/Infra → Application → Domain). Não crie pastas vazias antes da hora: evolua cada módulo conforme a complexidade real exige.

```text
┌──────────────────────────────────────────────────────────┐
│ Presentation (Flutter Screens/Widgets + Flame World)     │  ← UI, Overlays, Animações, Input
├──────────────────────────────────────────────────────────┤
│ Application / Controllers (Casos de uso / State holders) │  ← Orquestra turnos, ações e fluxo
├──────────────────────────────────────────────────────────┤
│ Domain (Dart puro: Entities, Value Objects, Rules)       │  ← 5 blocos, Ciclo Temporal, Dub, Dados, 1VB
├──────────────────────────────────────────────────────────┤
│ Data / Infra (Adapters: Storage, Rede, Audio, Assets)    │  ← Implementa interfaces do Domain
└──────────────────────────────────────────────────────────┘
```

- **Domain (Dart puro):** zero `import 'package:flutter/...'` e zero `import 'package:flame/...'`.
- **Application / Screen Services:** cada tela possui seu `services/<feature>_service.dart`, que isola comunicações e orquestração (mocks na Fase 1, repositórios/API/engine nas fases seguintes), traduzindo intenções do jogador (`PlayCardCommand`, `TriggerDubCommand`, `EndTurnCommand`) em chamadas ao domínio e expondo dados prontos para Flutter e Flame.
- **Presentation (Flutter + Flame):** são **dois adaptadores de visualização** do mesmo estado. Flame nunca é a fonte da verdade das regras do TCG.

> **Governança:** Qualquer alteração nessas camadas ou fronteiras requer consulta ao subagente `senior-architect` e aprovação explícita do usuário (ver `SKILL.md`).

---

## 3. Arquitetura Modular

Organize o projeto por **feature coesa** + **núcleo compartilhado**, evitando acoplamento horizontal entre telas:

```text
lib/
├── core/                 # Compartilhado global: theme/, app_icons.dart, game_mode.dart
├── models/ (ou domain/)  # Entidades e regras puras de domínio (Dart puro)
├── game/                 # Módulo Flame da batalha (world/, components/, effects/)
├── widgets/              # Design System e widgets reutilizáveis globais (+ popUps/)
└── screens/
    └── <feature>/
        ├── <feature>_screen.dart   # Ponto de entrada da tela (apresentação)
        ├── components/             # Subcomponentes interativos exclusivos da tela
        ├── partials/               # Peças visuais/decorativas/painters exclusivos da tela
        └── services/               # Service da tela: comunicações e tudo que não é visual
            └── <feature>_service.dart
```

Regras de fronteira modular:
- **Regra pinada do Service por Tela:** Toda comunicação (repositórios, mocks, API, storage, bridge com `MatchFacade`/Flame) e toda lógica que não diz respeito ao componente visual pertence a `screens/<feature>/services/<feature>_service.dart`.
- **Regra da promoção:** Um componente nasce em `screens/<feature>/components/` (ou `partials/`). Só é promovido para `lib/widgets/` quando for reutilizado por **2 ou mais features** com contrato claro.
- **Sem import cruzado entre subcomponentes internos:** `screens/shop/` não deve importar `screens/home/components/...` nem `screens/home/services/...`. Se algo for compartilhado, mova para `lib/widgets/` ou `lib/core/` (mediante gate arquitetural quando alterar fronteiras).
- **Barrel files intencionais:** Use reexportações apenas em entradas de módulo coesas (como `lib/core/theme/app_theme.dart`), evitando barrel gigante que importa o app inteiro.

---

## 4. Design Patterns Recomendados no Magic King

Use padrões apenas quando resolverem um problema real de acoplamento ou complexidade:

- **Command Pattern (Ações da Partida):** Represente jogadas (`InvokeTroop`, `CastReactionSpell`, `ActivateDub`, `AdvancePhase`) como objetos imutáveis. Habilita histórico de turno, validação centralizada, replay, IA e multiplayer futuro.
- **State / Finite State Machine (Fases do Turno):** Modele fases (`DrawPhase`, `MainPhase`, `MovementPhase`, `CombatPhase`, `CyclePhase`, `EndPhase`) com `sealed class` para impedir ações ilegais fora da fase correta.
- **Strategy (Resolução de Efeitos & IA):** Encapsule políticas intercambiáveis (ex.: estratégia de seleção de alvo, dificuldade de IA no modo Story, cálculo de estilo via `AppModeStyle.forMode`).
- **Observer / ValueNotifier / Streams (Ponte Reativa):** Desacople o motor de regras e o Flame da UI Flutter. A UI escuta apenas mudanças relevantes (vida, turno, carta selecionada).
- **Composite (Árvore de Widgets Flutter & FCS do Flame):** Componha cartas, botões com `details`, blocos e efeitos a partir de peças pequenas e substituíveis.
- **Object Pool (Flame VFX):** Reutilize partículas, números flutuantes de dano e projéteis em vez de alocar/destruir durante o combate.
- **Repository (Decks, Perfil, Conquistas):** Abstraia persistência local/remota atrás de uma interface (`DeckRepository`) para permitir testes com `InMemoryDeckRepository`.

---

## 5. Clean Code & Legibilidade

- **Nomes que revelam intenção:** `remainingCycleTurns`, `canActivateDub`, `resolveBlockCollision` em vez de `t`, `flag`, `doStuff`. Booleanos usam prefixo claro (`is...`, `has...`, `can...`, `should...`).
- **Funções curtas e com um único nível de abstração:** Se uma função faz validação, cálculo e atualização de UI ao mesmo tempo, separe-as.
- **Early Return (Guard Clauses):** Evite pirâmides de `if` aninhados retornando cedo em casos inválidos.
- **Zero Magic Numbers:** Extraia números de regra (`static const int fieldBlockCount = 5;`) e medidas visuais (`AppSpacing.md`, `AppRadius.card`).
- **Comentários úteis (em PT-BR):** Explique **por quê** (regra de negócio, restrição de layout, proporção do caderno), nunca traduza linha óbvia de código. **Remova código comentado morto** — o Git guarda o histórico.

---

## 6. Refatoração Segura

- **Boy Scout Rule:** Ao tocar em um arquivo, deixe-o um pouco mais limpo (remova imports não usados, troque cor hardcoded por `AppColors`, extraia um trecho duplicado), **sem** misturar grandes reescritas fora do escopo do pedido.
- **Strangler Fig para telas legadas:** Migre telas antigas (`HomeScreen`, `WelcomeScreen`, `Bubblebutton`, etc.) para os tokens de `lib/core/theme/` de forma incremental, tela por tela.
- **Catálogo de refatorações mais úteis aqui:**
  - *Extract Widget* (preferir classe `StatelessWidget` com `const` em vez de método `_buildXxx()`).
  - *Replace Conditional with Polymorphism / `sealed class`* (eliminar `if/else` por tipo de carta ou modo).
  - *Introduce Parameter Object* (agrupar parâmetros correlatos como `AppModeStyle`, `CardStats`, `CombatContext`).
  - *Decompose Conditional* (transformar condições complexas em getters nomeados: `bool get isAtEnemyBase => ...`).
- **Regra de segurança:** Antes de refatorar lógica de negócio, garanta testes passando; faça passos pequenos e valide com `flutter analyze && flutter test` a cada etapa.

---

## 7. TDD (Test-Driven Development)

TDD é altamente recomendado para **toda a lógica de regras do Magic King** (Ciclo Temporal, Dub, avanço nos 5 blocos, perda de dados inteiros em defesa, rolagem contra vida do jogador, *Reaction* e *1VB*):

1. **Red:** Escreva primeiro o teste falhando que descreve **uma regra exata** do jogo.
2. **Green:** Escreva o mínimo de código limpo para fazer o teste passar.
3. **Refactor:** Melhore nomes, elimine duplicação e refine abstrações mantendo os testes verdes.

Boas práticas de teste:
- **Estrutura AAA (Arrange → Act → Assert)** claramente separada por linha em branco.
- **Um comportamento por teste** com descrição legível do contrato (ex.: `'1VB card does not enter temporal cycle when destroyed'`).
- **Prefira Fakes simples em memória** (`FakeDiceRoller`, `InMemoryDeckRepository`) a mocks complexos acoplados à implementação.
- **Determinismo absoluto:** Sempre injete `Random(seed)` ou `DiceRoller` controlado e clock/turnos explícitos.
