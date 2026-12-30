# Melhores Práticas de Dart (SDK ^3.12.0) — Magic King

Diretrizes inspiradas em `dart-lang/skills` e `flutter/agent-plugins`, adaptadas ao domínio de um TCG estratégico.

---

## 1. Modelagem de Domínio com Dart 3+

### Use `sealed class` para Estados, Arquétipos e Eventos
Modelar arquétipos de carta, fases do turno e ações do jogador como `sealed class` garante **exaustividade em tempo de compilação** via `switch` expressions:

```dart
sealed class CardArchetype {
  const CardArchetype();
}

final class TroopCard extends CardArchetype {
  const TroopCard({required this.diceCount, required this.diceSides, required this.isSummoned});
  final int diceCount;
  final int diceSides;
  final bool isSummoned; // Invocada (rápida) vs Enviada (preparo)
}

final class SpellCard extends CardArchetype {
  const SpellCard({required this.isReaction});
  final bool isReaction;
}

final class BuildingCard extends CardArchetype {
  const BuildingCard({required this.defenseDice});
  final int defenseDice;
}

final class EquipmentCard extends CardArchetype { const EquipmentCard(); }
final class FieldCard extends CardArchetype { const FieldCard(); }
final class OncePerBattleCard extends CardArchetype { const OncePerBattleCard(); } // 1VB
```

### Use Pattern Matching e Switch Expressions
Prefira `switch` exaustivo em vez de cadeias `if (x is ...)` ou `enum` com `default:` que silenciam novos casos:

```dart
bool entersTemporalCycle(CardArchetype archetype) => switch (archetype) {
  OncePerBattleCard() => false, // 1VB não retorna ao ciclo
  TroopCard() || SpellCard() || BuildingCard() || EquipmentCard() || FieldCard() => true,
};
```

### Imutabilidade e `final` por Padrão
- Marque classes de domínio como `final class` (ou `sealed class`) e campos como `final`.
- Para estados de jogo (ex.: snapshot do tabuleiro de 5 blocos, fila do Ciclo Temporal), prefira estruturas imutáveis ou atualizações controladas por comandos explícitos (*command pattern*), facilitando *undo*, replay, multiplayer futuro e testes.
- Prefira **Records** `(int blockIndex, int remainingTurns)` para retornos compostos leves em vez de classes auxiliares descartáveis.

---

## 2. Determinismo e Aleatoriedade (Combate por Dados)

- **Nunca** chame `Random()` diretamente dentro de regras de combate.
- **Sempre** injete `Random` (ou uma interface `DiceRoller`) nas classes de regra/simulação:
  ```dart
  class CombatResolver {
    CombatResolver({Random? random}) : _random = random ?? Random();
    final Random _random;

    int rollDamageToPlayer(int diceCount, int sides) {
      var total = 0;
      for (var i = 0; i < diceCount; i++) {
        total += _random.nextInt(sides) + 1;
      }
      return total;
    }
  }
  ```
- Isso permite testes 100% reproduzíveis com `Random(42)` e depuração fiel de partidas.

---

## 3. Performance em Dart (Hot Paths)

- Evite criar closures, listas intermediárias (`.map(...).where(...).toList()`) ou objetos temporários em loops executados 60–120 vezes por segundo.
- Use `for` indexado ou iteradores simples em *hot paths*; guarde `.map`/`.where` para lógica orientada a eventos (turnos, UI, construção de deck).
- Use `const` em construtores e coleções constantes sempre que possível.
- Evite `dynamic` e casts inseguros (`as`) — habilite inferência forte e tipagem estrita.

---

## 4. Testes Unitários (`dart-add-unit-test`)

- Espelhe a estrutura de `lib/` em `test/` (ex.: `lib/models/temporal_cycle.dart` → `test/models/temporal_cycle_test.dart`).
- Agrupe cenários com `group(...)` cobrindo:
  - **Caminho feliz** (avanço de bloco, retorno do ciclo temporal, uso de *Dub*).
  - **Casos de borda** (carta *1VB* destruída não volta ao ciclo; bloco 0 / bloco 4; defesa perdendo dados inteiros até 0; fila vazia).
  - **Invariantes** (vida nunca fica com estado corrompido; cartas não duplicam entre mão, campo e ciclo).
- Para checar cobertura quando necessário:
  ```bash
  flutter test --coverage
  ```
