# Magic King (MK) — Checklist Geral de Arquitetura e Desenvolvimento

> **Estratégia:** UI-First (telas + contratos mockados para validar fluxos e visual rápido) → Fundação Arquitetural → Engine Pura em Dart → Integração Jogável → Online/Backend.
> **Referência de Regras:** [docs/requisitos.md](docs/requisitos.md)

---

## Já Concluído
- [x] Revisar e corrigir transcrições do livro de regras físico (`docs/transcricoes.md`)
- [x] Consolidar documento vivo de requisitos e geometria oficial `D × B × Q` (`docs/requisitos.md`)
- [x] Implementar `WelcomeScreen` (`lib/screens/welcome/welcome_screen.dart`)
- [x] Implementar base da `HomeScreen` (menu lateral + onda jade inferior)

---

## Fase 1 — Requisitos e Construção das Telas (UI-First com Mocks)
> **Regra de ouro:** nenhuma tela escreve regra de negócio ou acessa banco diretamente; tudo entra via contratos/mocks em memória para troca limpa depois.

### Documentação de UI
- [ ] Criar `docs/requisitos-telas.md` com especificação de cada tela, fluxos de navegação e dados necessários

### Bloco A — Fluxo Principal (`Welcome`, `Home` e Pop-ups)
- [ ] Fechar requisitos do Bloco A (fluxo do modo história inicial automático, navegação `Classic`/`Rank`, ações de amigos e colunas do ranking)
- [ ] Finalizar topo da `HomeScreen`: Avatar (→ Perfil), Nome + barra de XP, Diamantes, Moedas e botão de Amigos
- [ ] Implementar `SelectModePopUp` (`Classic`/`Rank`, `Bullet`/`Rapid`/`Normal`/`Custom`, seleção de Deck)
- [ ] Implementar `RankingPopUp` (leaderboard com dados mockados)
- [ ] Implementar `FriendsPopUp` (busca por código/nome + lista de amigos mockada)

### Bloco B — Meta-jogo e Montagem
- [ ] Fechar requisitos do Bloco B (edição de Bio, comportamento de `Last Plays`, catálogo da Loja, montagem de Subdeck e validações visuais no Deck Composer)
- [ ] Implementar `PerfilScreen` (Avatar, Nome, ID, Bio, Main Deck, Last Plays, acesso a Payment)
- [ ] Renomear `lib/screens/shop/shop_sceen.dart` → `shop_screen.dart` e implementar `ShopScreen` (busca, categorias/skins, saldo, grade de itens)
- [ ] Implementar `DeckComposerScreen` (Finder, filtros `Tipo | Elemento | Edição`, modos `12 | 20 | 25 | 40`, lista do Deck + Subdeck, Presets e Save)

### Bloco C — Suporte e Campo de Batalha (Protótipo Visual)
- [ ] Fechar requisitos do Bloco C (estrutura do Modo História, Conquistas, Configurações e pontos de entrada do Report)
- [ ] Implementar `StoryScreen`
- [ ] Implementar `AchievementsScreen`
- [ ] Implementar `ConfigurationsScreen`
- [ ] Implementar `ReportScreen`
- [ ] Prototipar layout visual da `FieldScreen` (mãos, 5 `D` com matriz dinâmica de `Q`, slots `Campo`/`1VB`/`Extra`/`Ciclo`, PV, `Chat`, controles de turno e `DUB`)

---

## Fase 2 — Fundação Arquitetural (Onda 0)
- [ ] Fechar os 6 pontos em aberto em `docs/requisitos.md` (slots de Campo, tamanhos de Deck por modo, corrente de Reação, excedente de movimento `V > 1`, Archetype Cards, colisão no mesmo `D`)
- [ ] Escrever **ADR-01**: Engine 100% Dart puro (isolada de Flutter/Flame)
- [ ] Escrever **ADR-02**: Estrutura de pastas Monolito Modular + Clean Architecture (`domain / application / infrastructure / presentation` por módulo)
- [ ] Definir estratégia de State Management e Injeção de Dependências no Flutter (ex.: Riverpod / Bloc)

---

## Fase 3 — Engine do Jogo: Coração do Magic King (Onda 1)
> Módulo `match` + `card-catalog` + `match-history` em Dart puro com TDD.

### Tabuleiro (`BattleField`)
- [ ] Modelar e testar `BattleField`, `DieZone (D1..D5)`, `blocksRequired (B)` e `Square (Q)` dentro da matriz dinâmica de filas (`List<List<Square>>`)
- [ ] Garantir invariantes da matriz: sem `Q` vazio, compactação automática de filas, reorganização livre, consultas (`primeira do D`, `mesmo D`, `todos os D`) e defesas iniciais `1d6` em `D2`/`D4`

### Catálogo das 600+ Cartas (`card-catalog`)
- [ ] Separar `CardDefinition` (imutável) de `CardInstance` (estado mutável em partida: dano, `graveyardTurns`, progresso em `B`, buffs, equipamentos)
- [ ] Projetar Schema Data-Driven de Efeitos + `EffectBuilder` (baseado no Dicionário de Símbolos: triggers `↓`, alvos `◎/▽/△`, área `◉`, custos, durações `X T`)
- [ ] Modelar a Matriz de Prioridades Elementais (19 elementos e relações `→`, `+`, `T`, `⇧`) em tabela de dados
- [ ] Validar o schema cadastrando 5–10 cartas reais representativas (Tropa Invocada, Tropa Enviada, Spell, Proteção/Reação, Construção, Equipamento, Campo, 1VB)

### Estados, Comandos e Pipeline (`match`)
- [ ] Implementar `MatchStateMachine` (Statechart macro: `Setup → TurnStart → ActionPhase → TurnEnd → MatchOver`)
- [ ] Implementar `Command Pattern` para ações livres em qualquer ordem dentro de `ActionPhase` (Invocar, Mover, Atacar, Ativar Efeito, Equipar, `DUB`, Passar Turno)
- [ ] Implementar `ActionPipeline` com **Stack LIFO (`ReactionWindow`)** e estágios `BEFORE → ReactionWindow → EXECUTE → AFTER → StateCheck`

### Combate, Status, Ciclo e Replay
- [ ] Implementar Sistema Dual de Dano (estático por contagem de dados vs. rolagem contra PV com RNG *seeded* determinístico)
- [ ] Implementar regras de alvo/movimento (`Fantasma`, `Voadora`, bloqueio no 1º turno, `OPG`/`INV`, 4º Dado, bloqueio por tropas/construções)
- [ ] Implementar Status (`BRN`, `AQU`, `PRZ`, `FRZ`) e Mecânicas Especiais (`Sangue`, `Peças Mecânicas`, `Sombras`, `Fogo+Água`, `Plantados`, `Iluminado`) como hooks no pipeline
- [ ] Implementar **Ciclo + `DUB`** (1× por turno no momento que quiser) e remoção absoluta de **`1VB`**
- [ ] Emitir `DomainEvents` / `Steps` imutáveis em toda mutação (`match-history` para Replay e `Last Plays`)

---

## Fase 4 — Integração Engine ↔ App Jogável (Onda 2)
- [ ] Criar Bridge Engine ↔ Flutter/Flame (executar comandos na `MatchFacade`, consumir fila de `DomainEvents` para animações na `FieldScreen`)
- [ ] Implementar módulo `deck` real (`Deck`, `Subdeck`, `DeckValidator` por modo, máx. 3 cópias, validação de dependências do Subdeck e persistência local)
- [ ] Criar `IPlayerController` + Bot/IA local para Modo História e partidas offline
- [ ] Rodar primeira partida completa jogável ponta a ponta (local)

---

## Fase 5 — Meta-jogo, Backend e Multiplayer Online (Onda 3)
> Só iniciar após uma partida local estar rodando de ponta a ponta.

- [ ] Implementar módulo `user` real (Conta, Perfil, `EloRank`, Conquistas, `Wardrobe`, Economia: Moedas/Diamantes)
- [ ] Implementar módulo `shop` e fluxo de compras/pagamentos
- [ ] Criar servidor autoritativo em Dart reutilizando a engine da Fase 3 (WebSockets, anti-cheat)
- [ ] Implementar Matchmaking (`Rank` / `Custom`), sistema de Amigos, Chat em partida e Report
- [ ] Configurar persistência em nuvem, autenticação e histórico de partidas (`Last Plays`)

## Outros

-  [ ] Interessante na field_screen poder brincar com as cartas, ter interações com o cenário (mais para frente o fundo das cartas vai mudar o fundo da fieldscreen e terá itens interagíveis para como se fosse um jogo de espera enquanto o oponente não joga)


