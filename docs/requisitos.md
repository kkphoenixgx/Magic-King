# Magic King (MK) — Requisitos e Regras de Domínio (Documento Vivo)

> **Fonte única da verdade (Single Source of Truth)** consolidando `game-notes.md`, `transcricao-do-video.md`, `transcricoes.md`, caderno físico, wireframes e refinamentos arquiteturais.
> Os arquivos originais em `docs/` permanecem preservados como histórico.

---

## 1. Visão Geral do Produto
* **Tipo:** Jogo de cartas tático/estratégico baseado em turnos, derivado de um acervo físico com **+600 cartas** catalogadas.
* **Plataforma / Stack:** Aplicativo **Flutter / Dart** (com engine de regras isolada em Dart puro para rodar offline/história e suportar servidor autoritativo em partidas online/ranqueadas).
* **Identidade Visual:** Estética inspirada em *Noite Estrelada* (Van Gogh) com paleta pastel.
* **Módulos de Produto (Wireframes):**
  * **Welcome & Home:** Play, Configurações, Conquistas, Modo Clássico, Rank, Story (modo história inicial automático), Loja, Deck Composer, Custom, Ranking, Perfil (Bio, Main Deck, Last Plays), Amigos (código/nome), Chat em partida e Report.
  * **Economia & Cosméticos:** Moedas, Diamantes, Skins (`Wardrobe`), Pagamentos.

---

## 2. Modos de Jogo e Regras de Deck
* **Modos previstos (`game-notes.md`):**
  * **Bullet:** 12 cartas | 20 PV
  * **Rapid:** 20 cartas | 30 PV
  * **Normal / Clássico:** 25 cartas | 40 PV *(ver Pendência #2 sobre 20 vs. 25 vs. 40 cartas)*
* **Teto de Vida do Jogador:** Máximo absoluto de **100 PV**.
* **Limite de Cópias:** Máximo de **3 cartas iguais** no mesmo Deck ou Subdeck.
* **Subdeck (Deck Extra):**
  * Posicionado à esquerda do Deck principal; **não** conta no limite de cartas do Deck principal.
  * **Condicional:** só existe quando o Deck principal possui cartas que dependem/invocam outras cartas externas (ex.: carta que invoca *Metralhadora*, ou 10 *Peças Mecânicas* que invocam *Titã de Ferro*).
* **Coleções (Edições):** conjuntos de cartas cujos efeitos podem afetar exclusivamente outras cartas da mesma coleção (`Rosas de Ferro`, `Piratas de Fycol`, `Fênix`, `The Staff`, `Demon Lord`, `Mecans`, `The Stones`).

---

## 3. Estrutura do Campo de Batalha (Geometria & Movimento)

### 3.1. Hierarquia Espacial Oficial: `D` (Dado), `B` (Bloco) e `Q` (Quadrado)
* **`D` — Dado (Zona do Campo):**
  * O campo possui **5 Dados** enfileirados (`D1` a `D5`, onde `D1` e `D5` são extremidades, `D3` é o centro e `D2` e `D4` são intermediários).
  * O **Dado (`D`)** é o **lugar/zona** do campo onde as cartas ficam posicionadas.
* **`B` — Bloco (Tempo / Custo de Movimento dentro de um `D`):**
  * Cada **Dado (`D`)** possui um valor em **Blocos (`B`)**, que representa a **quantidade de tempo/passos** que uma carta precisa ficar andando dentro daquele `D` para conseguir sair dele e ir para o próximo `D`.
  * Todos os `D` começam com **`B = 1`** e podem aumentar (ou variar) conforme efeitos de carta.
  * *Exemplo:* se um Dado `D` tem **`B = 4`**, uma tropa com velocidade `V = 1` precisa andar durante **4 turnos** para sair daquele `D`.
* **`Q` — Quadrado (Posição dentro de uma Fila da Matriz de `D`):**
  * Cada `D` possui uma **matriz dinâmica de filas** (`List<List<Square>>`) que cresce sob demanda conforme novas cartas entram.
  * Um **`Q` (Quadrado)** **não** é a fila nem a matriz — **`Q` é uma única posição `(fila, índice)` dentro de uma fila da matriz**, contendo uma carta.
  * **Flexibilidade de formação:** o jogador pode organizar livremente o alinhamento dentro do `D` — por exemplo:
    * Todas as cartas em **1 única coluna/fila** (`[c1, c2, c3, ...]`);
    * Várias filas paralelas em grade (ex.: **3 na frente, 3 no meio, 3 atrás** — matriz `3×3`, ou até `9×9`);
    * Todas alinhadas em **1 única linha** lado a lado (`[[c1], [c2], [c3], ...]`).
  * **Invariante obrigatória (sem espaços vazios):** **não é permitido deixar um `Q` vazio** no meio de uma fila. As filas são sempre **contíguas/compactas** — quando uma carta sai/morre, a fila se compacta (e filas vazias são removidas).
* **Outras Zonas do Tabuleiro:**
  * **Slot de Carta Campo:** área dedicada para Carta de Campo *(ver Pendência #1: 1 slot global vs. 1 por jogador)*.
  * **Área de 1VB:** área dedicada para cartas *Uma Vez por Batalha* ativas.
  * **Subdeck / Extra:** à esquerda do deck principal.
  * **Ciclo (Cemitério):** área de rotação das cartas destruídas/usadas.

### 3.2. Configuração Inicial do Campo
* **Defesas Pré-posicionadas:** cada lado inicia com **2 estruturas defensivas** (ex.: arbustos/madeira) fixas nos **Dados `D2` e `D4`**, cada uma com **`1d6` de vida**.
* **Bloqueio do 1º Turno:** no primeiro turno em que um jogador atua, é **proibido atacar diretamente o oponente**, mesmo que tenha recursos para limpar as defesas. O combate direto é liberado a partir do 2º turno.

---

## 4. Fluxo de Turnos, Ações, Ciclo e Reações
* **Turnos Alternados:** jogadores se alternam em turnos.
* **Liberdade de Ordem nas Ações:** dentro do turno, o jogador pode executar múltiplas ações em **qualquer ordem** respeitando custos e pré-condições (ex.: invocar carta → buffar → curar → ativar efeito → matar antes do efeito → atacar; ou atacar → ativar efeito; ou ativar efeito → atacar).
* **Passos Manipuláveis (Sub-steps):** ações possuem etapas internas (pré-execução, janela de reação, execução, pós-efeitos/triggers) que podem ser interceptadas ou manipuladas por efeitos e reações.
* **Reações (`Reaction`):**
  * **Regra vigente (Regra 18):** **qualquer ataque gera uma janela de `Reaction`** *(ver Pendência #3 sobre evolução da Regra 1)*.
  * Cartas defensivas (escudo) e cartas com capacidade de `Reaction` podem ser ativadas em resposta.
  * **Foices:** só geram reação e só podem ser usadas em reação se usadas diretamente (Regra 14).
* **O Ciclo (Cemitério Rotativo) e Ação `DUB`:**
  * Ao serem destruídas ou usadas, as cartas (exceto `1VB`) entram no **Ciclo** com seu contador de **turnos de espera no Ciclo**.
  * **Ação `DUB`:** pode ser usada **1 vez por turno, no momento que o jogador quiser**, para reduzir em `1` o contador de todas as cartas no Ciclo (ou das escolhidas), desde que a carta já tenha cumprido pelo menos 1 turno no Ciclo.
  * Quando o contador chega a **`0`**, a carta retorna automaticamente para a **mão do jogador**, podendo ser invocada novamente pagando Mana.

---

## 5. Sistema Dual de Vida e Combate
* **Sistema Estático (Vida por Quantidade de Dados):**
  * Aplicado a tropas e construções cuja vida é medida em quantidade de dados (ex.: `1d6`, `2d6`, `4d6`).
  * **Resolução determinística (sem rolagem):** subtrai-se diretamente a quantidade de dados de dano da quantidade de dados de vida do alvo.
* **Sistema Variável (Vida Quantitativa / Hit Points — PV):**
  * Aplicado aos **jogadores** e a entidades com HP numérico absoluto (ex.: parede com `20 PV`).
  * **Resolução com rolagem:** rolam-se os dados de ataque (`1d4`, `1d6`, `1d8`, `1d10`, `1d12`, `1d20`) e soma-se o resultado para deduzir do PV do alvo.
* **Regras de Alvo e Bloqueio:**
  * Efeitos não acertam o jogador diretamente (Regra 8).
  * Ataques não podem ser direcionados ao jogador enquanto houver tropas ou construções em campo (Regra 9).
  * Spells atacam sempre a primeira carta em campo, salvo exceção descrita na carta (Regra 12).
  * Spells ou tropas com `Target` só acertam o campo; só podem acertar o jogador quando não houver nada em campo (Regra 13).
  * **Tropas no 4º Dado (`D4`):** emitem dano (Regra 11).
  * **Fantasma e Voadora:** atravessam no ataque e seguram na defesa (Regra 15). Tropas voadoras, ao escolherem atacar tropa, batem na primeira do Dado (`D`) (Regra 16).

---

## 6. Tipos de Cartas (Mutuamente Exclusivos)
Cada carta pertence a um único tipo principal:

| Tipo | Comportamento Principal | Ciclo / Permanência |
| :--- | :--- | :--- |
| **Tropa Invocada (`OPG`)** | Entra em campo e avança/ataca imediatamente até o primeiro obstáculo (ou atinge o jogador se livre, posicionada no último Dado `D`). `OPG`/`INV` não conta como movimento (Regra 19). | Vai ao Ciclo ao morrer |
| **Tropa Enviada (`Troop_Env`)** | Entra parada (`Movimento Nulo` no turno de entrada — Regra 17); só pode andar, atacar ou ativar efeitos a partir do próximo turno. | Vai ao Ciclo ao morrer |
| **Spell (Magia)** | Efeito/ataque direto (alvo único ou em área `◉`), sem permanecer em campo. | Vai direto ao Ciclo após resolver |
| **Proteção / Defesa** | Subtipo defensivo jogável em `Reaction` (pode negar ataque e aplicar efeitos por `X` turnos). | Vai ao Ciclo após resolver |
| **Construção** | Permanece estática no campo (`V = 0`), definida por sua vida (ex.: Parede `4d6`). | Vai ao Ciclo ao ser destruída |
| **Equipamento** | Anexado a uma **Tropa** ou **Construção**; soma dano, concede buffs/imunidades e/ou debuffs (ex.: imune a feitiços mas `V = 0`), ou ativa efeitos. | Acompanha regras de anexo |
| **Carta Campo (`FieldCard`)** | Permanece no slot de Campo com efeito contínuo (passivo) e/ou efeito de ação ativável por turno. | Permanece até substituição/remoção |
| **1VB (Uma Vez por Batalha)** | Custa Mana, não possui turnos no Ciclo; permanece ativa para sempre até ser removida por efeito inimigo. | **Remoção absoluta** (nunca volta ao jogo) |
| **Archetype Card** | Cartas especiais de arquétipo (ex.: *Bíblia*, *Cajado Profecia*, *Bota de Manilyon*). | *(A detalhar regras específicas)* |

---

## 7. Elementos, Prioridades, Status e Mecânicas Especiais

### 7.1. Os 19 Elementos / Tipos
`Mágico`, `Água`, `Fogo`, `Raio`, `Noturno`, `Luz`, `Arcano`, `Combate`, `Montaria`, `Defensivo`, `Natureza`, `Terra`, `Infinito`, `Abismo`, `Cura`, `Primordial`, `Tempo`, `Vento`, `Gelo`.

### 7.2. Relações de Prioridade Elemental (`imagem 7.png`)
Legenda: **`→`** Ganha | **`+`** Aumenta | **`T`** Enfraquece | **`⇧`** Depende da força.
* **Fogo:** `→ Natureza`
* **Natureza:** `→ Água` | `+ Terra` | `+ Luz`
* **Água:** `→ Fogo` | `→ Terra`
* **Vento:** `→ Fogo` | `+ Montaria`
* **Raio:** `→ Vento` | `→ Água`
* **Terra:** `→ Raio`
* **Gelo:** `⇧ Fogo` | `→ Natureza`
* **Luz:** `→ Noturno` | `T Combate`
* **Noturno:** `→ Cura` | `+ Combate`
* **Arcano:** `→ Combate`
* **Mágico:** `+ Arcano`
* **Combate:** `→ Montaria` | `+ Cura`
* **Montaria:** `→ Arcano`
* **Abismo:** `+ Noturno` | `T Luz`
* **Tempo:** `→ Primordial`
* **Infinito:** `+ Tempo` | `+ Natureza` | `⇧ Primordial`
* **Primordial:** neutro (`-`)

### 7.3. Status / Efeitos Contínuos
* **`BRN` (Queimando):** empilhável; causa `1 × stacks` `d6` de dano todo turno.
* **`AQU` (Molhado):** intrínseco a todo ataque de Água; impede `BRN`.
* **`PRZ` (Paralisado):** impede movimento (`V = 0`).
* **`FRZ` (Congelado):** `V = 0` por `T = stacks` turnos e dano recebido multiplicado por `stacks`.

### 7.4. Mecânicas Especiais
* **Sangue:** recurso/moeda de troca sem limite de unidades (usado para invocações/efeitos condicionais).
* **Peças Mecânicas:** ao acumular 10, permite invocar o *Titã de Ferro* do Subdeck.
* **Sombras:** 2 sombras no mesmo Dado (`D`) tornam o `D` imune a feitiços de dano.
* **Fogo + Água:** no mesmo Dado (`D`), causam `+1d` em todos os `D`.
* **Plantados:** ao morrer, ativam a carta também.
* **Iluminado:** tropas presentes naquele `D` não podem atacar tropas que chegam no `D`.

### 7.5. Dicionário de Notação de Efeitos (Base para DSL Data-Driven)
`D` (Dado / zona do campo) | `B` (Bloco / tempo de permanência no Dado) | `Q` (Quadrado / slot na matriz de filas do Dado) | `+` (após) | `◉` (área) | `Q cortado` (movimento nulo) | `X T` (X turnos) | `-X` (perda de mana) | `PT` (por turno) | `X D Y` (X dados de tipo Y) | `V` (velocidade) | `X MPT` (mana por turno) | `↓` (gatilho "Quando") | `:` (para cada) | `◎` (alvo) | `▽` (self) | `△` (inimigo) | `MOVE` (qualquer movimento) | `PL` (player).

---

## 8. Pontos em Aberto (Para Refinar nas Próximas Iterações)
1. **Slots de Carta Campo:** é **1 slot global** para a partida inteira (Regra 3) ou **1 slot por jogador** (como no wireframe `campo.jpeg`)?
2. **Tamanhos de Deck por Modo:** confirmar se o Clássico/Normal usa **25 cartas** (`game-notes.md`), **20 cartas** (vídeo) ou se haverá também modo de **40 cartas** (`deck composer.jpeg`).
3. **Janela de Reação (Regra 1 vs. 18):** confirmar se **qualquer ataque** gera reação (Regra 18) e se uma reação pode ser respondida por outra reação (corrente/stack ilimitada ou 1 resposta por ataque).
4. **Movimento com `V > 1` ao trocar de Dado:** se uma tropa tem `V = 2` e falta só `1` bloco para sair do Dado atual, o `1` bloco excedente continua no próximo Dado no mesmo turno ou ela para ao entrar no próximo Dado?
5. **Regras das `Archetype Cards`:** como *Bíblia*, *Cajado Profecia* e *Bota de Manilyon* entram em jogo e funcionam na partida?
6. **Combate entre dois jogadores no mesmo Dado:** quando tropas inimigas entram no mesmo Dado, elas coexistem nesse Dado (podendo escolher atacar/ativar efeitos) ou o combate dispara automaticamente na entrada?
