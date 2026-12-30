# Melhores Práticas de Flame (^1.38.0) — Magic King

Diretrizes baseadas na documentação oficial do Flame, `flame-best-practices` (embutida em `flame-engine/flame`) e padrões modernos para jogos 2D/TCG em Flutter.

---

## 1. Arquitetura FCS (`FlameGame`, `World`, `CameraComponent`)

- **`FlameGame` como coordenador:** Mantém referências globais leves (bridge de estado/domínio, caches de imagem, controle de overlays) e configura `World` + `CameraComponent`.
- **Resolução lógica consistente:** Use `CameraComponent.withFixedResolution` para garantir que o tabuleiro de 5 blocos tenha coordenadas previsíveis em qualquer tela landscape:
  ```dart
  class MagicKingGame extends FlameGame {
    MagicKingGame({required this.mode})
        : super(
            world: BattleWorld(),
            camera: CameraComponent.withFixedResolution(width: 915, height: 412),
          );

    final GameMode mode;

    @override
    Future<void> onLoad() async {
      await super.onLoad();
      camera.viewfinder.anchor = Anchor.topLeft; // ou Anchor.center conforme seu grid
      await images.loadAll([
        'red_atack_gem.png',
        'green_defence_gem.png',
        'blue_magic_gem.png',
      ]);
    }
  }
  ```
- **Acesso tipado e desacoplado:**
  - Use o mixin `HasGameReference<MagicKingGame>` nos componentes filhos (nunca `findGame()` legado ou cast manual).
  - Use `ComponentKey.named('block_0')` / `ComponentKey.unique()` + `findByKey` quando precisar localizar nós específicos (ex.: um dos 5 blocos do campo) sem manter acoplamento rígido.
- **Navegação interna de cenas:** Para sub-estados visuais dentro do canvas, prefira `RouterComponent` a flags booleanas espalhadas no `update()`.

---

## 2. Ciclo de Vida de Componentes

| Hook | Quando roda | O que fazer / evitar |
| :--- | :--- | :--- |
| `onLoad()` | **1 única vez** (assíncrono) | Carregar sprites/assets, criar componentes filhos estáticos, inicializar `late final`. |
| `onMount()` | **Toda vez** que entra na árvore | Registrar listeners, sincronizar posição/estado. **Nunca** inicializar `late final` aqui. |
| `update(dt)` | Todo frame (60–120 FPS) | Apenas animação, interpolação, timers e física leve. **Zero alocações.** |
| `render(canvas)` | Todo frame | Apenas desenho com `Paint`/`Rect` pré-alocados. |
| `onRemove()` | Ao sair da árvore | Cancelar streams/listeners manuais e devolver recursos a pools. |

- **Remoção adiada:** `removeFromParent()` só efetiva no fim do frame. Ao iterar sobre irmãos/filhos, verifique `if (component.isRemoving) continue;`.
- **Ordem de desenho:** Use `priority` (ex.: fundo `0`, blocos do campo `10`, construções `20`, tropas `30`, cartas sendo arrastadas `50`, VFX/dano `80`).

---

## 3. Ponte Domínio/Flutter ↔ Flame

- **Fluxo unidirecional claro:**
  - **Domínio / Flutter → Flame:** Um comando do jogador (jogar carta, avançar turno, acionar *Dub*) é validado primeiro no modelo de domínio Dart (`lib/models/`). Só após validado, o `FlameGame` dispara as animações/efeitos correspondentes no `World`.
  - **Flame → Flutter:** Ao tocar em uma tropa/bloco no canvas (`TapCallbacks`), o componente notifica o controlador/notifier (ex.: `selectedCardNotifier.value = card`), e o **overlay Flutter** exibe o inspetor/tooltip da carta.
- **Nunca** leia ou escute `Bloc`/`Riverpod` dentro de `update(dt)`.
- Se o projeto adicionar `flame_bloc` ou `flame_riverpod`, use os mixins oficiais (`FlameBlocListenable` / `RiverpodComponentMixin`) para limpeza automática de inscrições.

---

## 4. Performance (60–120 FPS sem Stutter)

### Zero Alocações em `update()` e `render()`
Pré-aloque `Vector2`, `Paint`, `Rect` e `RaycastResult` como campos de instância e use métodos *in-place* (`addScaled`, `setFrom`, `setValues`):

```dart
class TroopSprite extends PositionComponent {
  final Vector2 _velocity = Vector2.zero();
  final Paint _highlightPaint = Paint()..color = const Color(0x66FFD700);

  @override
  void update(double dt) {
    super.update(dt);
    position.addScaled(_velocity, dt); // Zero alocação (evite `_velocity * dt`)
  }
}
```

### Estabilidade de Tempo (`dt` Clamp & `HasTimeScale`)
- Faça *clamp* do `dt` no `FlameGame` para evitar saltos após travadas ou retorno do background:
  ```dart
  @override
  void update(double dt) {
    super.update(dt.clamp(0.0, 1.0 / 30.0));
  }
  ```
- Use o mixin `HasTimeScale` em subárvores (ex.: `BattleWorld`) para efeitos de *slow-motion* dramático em impactos/cartas *1VB* sem afetar a UI.

### Batching, Caching e Pooling
- **`SpriteBatch`:** Para muitas instâncias compartilhando a mesma textura/atlas (partículas mágicas, marcadores de dados, estrelas de fundo), use `SpriteBatch` (`canvas.drawAtlas`) em vez de dezenas de `SpriteComponent` individuais.
- **`Snapshot` mixin:** Aplique `Snapshot` em componentes vetoriais/estáticos complexos (ex.: moldura detalhada do tabuleiro ou carta estática) para pré-renderizar em cache em vez de redesenhar paths todo frame.
- **Object Pooling:** Para efeitos repetitivos (números de dano, partículas de impacto, projéteis de magia), recicle componentes com um pool e método `reset()` em vez de criar e destruir objetos continuamente.

### Colisões (quando aplicável)
- Use hitboxes simples (`RectangleHitbox`, `CircleHitbox`).
- Defina `collisionType = CollisionType.passive` em elementos estáticos ou que não precisam colidir entre si.
- Acima de ~100 hitboxes ativos, adote `HasQuadTreeCollisionDetection`.

---

## 5. Input, Áudio e Ciclo de Vida do App

- **Input moderno:** Use `TapCallbacks` e `DragCallbacks` (em `PositionComponent`, com `size` e `anchor` corretamente definidos). Para arrastar cartas da mão para um dos 5 blocos, valide o alvo no `onDragEnd` usando as coordenadas convertidas pela câmera.
- **Pausa automática em background:** Sobrescreva `lifecycleStateChange` no `FlameGame`:
  ```dart
  @override
  void lifecycleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        resumeEngine();
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        pauseEngine();
      case AppLifecycleState.detached:
        break;
    }
    super.lifecycleStateChange(state);
  }
  ```
- **Áudio (se adicionar `flame_audio`):**
  - Use `FlameAudio.bgm` para trilha sonora (gerencia pausa automática ao perder foco).
  - Use `AudioPool` pré-carregado para SFX rápidos e repetitivos (compra de carta, rolagem de dados, impacto, *Dub*).

---

## 6. Testes e Profiling

- **Testes de jogo (recomendado adicionar `flame_test` em `dev_dependencies` ao implementar o `field`):**
  - Use `testWithGame` para testar montagem de componentes, interação de toque/arrasto e avanço determinístico com `game.update(dt)`.
  - Em `testGolden`, fixe `size`, aguarde `await game.ready()`, injete `Random(seed)` e evite fontes de sistema (que variam entre Linux/macOS/Windows).
- **Profiling real:** Meça performance apenas em `--profile` ou `--release` usando `FpsTextComponent` (apenas em debug/profile) + **Flutter DevTools** (Frame Timing / Memory / Allocations).
- **Dica do ecossistema:** Sempre que atualizar a versão do `flame` no `pubspec.yaml`, também é possível puxar as skills oficiais embutidas na engine via `dart run skills@ get -p flame`.
