# Playbook de Game UI & Card Games (TCG)

Referência prática para projetar telas de jogos mobile (especialmente landscape 16:9 / 20:9) com qualidade de produção (referências: *Legends of Runeterra*, *Slay the Spire*, *Hearthstone*, *Marvel Snap*, *Gwent*, *Balatro*).

---

## 1. Anatomia de um Lobby / Home Screen de Card Game (Mobile Landscape)

Uma Home Screen forte divide a tela em **4 zonas funcionais claras** (em vez de empilhar tudo numa coluna igual):

```text
+-----------------------------------------------------------------------+
| [SafeArea Top]  [Perfil / Avatar / Nível]      [Moedas] [Notif] [⚙]   |  <- Top Bar (Utilitários)
+------------+----------------------------------------------------------+
|            |                                                          |
|  MODOS /   |              PALCO CENTRAL (HERO STAGE)                  |
|  NAVEGAÇÃO |  - Arte de destaque do modo selecionado / Carta / Herói  |
|  PRIMÁRIA  |  - Título + descrição curta do modo (ex: Classic, Rank)  |
|            |  - Selo/Emblema de Elo/Ranking integrado ao contexto     |
|  • Classic |                                                          |
|  • Ranked  |                                                          |
|  • Story   |                                                          |
|            |                                                          |
| ---------- |                                                          |
|  • Deck    |   [Deck Ativo: "Rei Temporal" 12/12 ▾]   [ ▶ JOGAR ]    |  <- Bottom Action Bar
|  • Shop    |                                           (CTA Hero)     |
+------------+----------------------------------------------------------+
| [SafeArea Bottom — sem botões encostando nos controles do Android]    |
+-----------------------------------------------------------------------+
```

### Regras de Ouro do Lobby
1. **Separe Navegação de Jogo vs Utilitários:**
   - *Jogar / Modos* (Classic, Rank, Story) ficam agrupados e mostram **estado selecionado** evidente (indicador lateral, contraste, brilho sutil).
   - *Coleção / Economia* (Deck, Shop) ficam como navegação secundária ou aba clara.
   - *Configurações, Perfil, Amigos, Conquistas* vão para a **Top Bar** como ícones compactos e elegantes — **nunca** competindo no mesmo tamanho de botão que "Classic" ou "Story".
2. **Elimine o Vazio Central (Hero Stage):**
   - O centro da tela deve reagir ao modo selecionado na esquerda!
   - Selecionou **Classic** → mostra banner/arte da arena clássica + regras rápidas.
   - Selecionou **Rank** → o emblema de Ranking (troféus/espadas) assume protagonismo central com seu Elo atual e barra de progresso, em vez de ficar minúsculo no canto inferior direito.
   - Selecionou **Story** → mostra o capítulo atual e progresso da campanha.
3. **CTA Principal na Zona do Polegar Direito:**
   - Em mobile landscape, o botão **JOGAR / START** pertence ao **canto inferior direito**, grande, chamativo (cor de acento + moldura tátil), imediatamente ao lado do seletor de **Deck Ativo** (que mostra miniatura/nome do deck e `12 cartas`, com botão rápido de trocar/editar).

---

## 2. Ergonomia Mobile Landscape (Safe Areas & Thumb Zones)
- **Resoluções de referência:** projetar em `915x412` (20:9 moderno, ex.: Pixel/Android 14) e validar em `844x390` (iPhone) e `732x412` (16:9 clássico).
- **Margem de segurança:** mínimo **16–24px** nas laterais (mais área de notch/camera cutout) e **12–16px** no topo/base fora das system bars.
- **Modo Imersivo:** jogos mobile landscape devem usar `SystemUiMode.immersiveSticky` (no Flutter) ou margens de `SafeArea` explícitas para nunca ter botão sobreposto pelo relógio ou barra de navegação.

---

## 3. Hierarquia Visual de Cartas (TCG)
Quando desenhar cartas ou o *Deck Composer*:
- **Leitura em 3 níveis:**
  1. *Bateu o olho (miniatura/mão):* Custo (canto superior esquerdo), Arte, Poder/Vida ou Dados (cantos inferiores), Cor/Borda de Arquétipo/Raridade.
  2. *Inspeção rápida (campo):* Nome, tipo (Tropa, Spell, Construção, Equipamento, Campo, 1VB), indicadores visuais de status/ciclo temporal.
  3. *Zoom / Detalhe:* Texto de efeito com palavras-chave destacadas em negrito/cor (**Dub**, **Reaction**, **1VB**) e tooltips explicativos.
- **Números sempre com alto contraste:** use badge/medalhão escuro atrás de números (ex: `2d6`, `x12`) com fonte bold e contorno/sombra sutil.

---

## 4. Direção de Arte para Temas "Fantasia Arcana / Temporal"
Para evitar o visual "verde neon de template" e atingir uma estética de *TCG Estratégico Arcano*:
- **Fundos profundos e ricos:** esmeralda abissal (`#071412`), azul-meia-noite (`#0B1020`) ou obsidiana quente (`#121016`), com vinheta radial, poeira/estrelas sutis ou engrenagens arcanas em baixíssima opacidade (3%–8%).
- **Superfícies translúcidas com moldura:** vidro escuro (`rgba(10, 22, 20, 0.78)`) + borda fina dourada/bronze fosco (`#C8A45D` a 35–55% opacidade) + chanfros sutis nos cantos (45° ou `border-radius` consistente).
- **Acento quente no CTA:** ouro arcano (`#E2B45A` → `#B57E28`), âmbar ou rubi contrastando contra o fundo frio (esmeralda/índigo). Isso cria contraste natural imediato entre "mundo/mesa" e "ação clicável".
- **Tipografia com personalidade:**
  - Títulos / Logo / Botão Jogar: Serifada épica/arcana (`Cinzel`, `Marcellus` ou `Uncial`/Display legível).
  - Menus / Descrição / Deck: Sans geométrica limpa (`Plus Jakarta Sans`, `Inter` ou `Outfit`).
  - Dados / Contadores / Ranks: Sans condensada ou tabular bold (`Rajdhani`, `Barlow Condensed` ou `Space Grotesk` com `tabular-nums`).

---

## 5. Checklist Rápido de Validação antes de Entregar um Design
- [ ] Ao borrar os olhos (teste de squint), consigo identificar em 1 segundo: (1) onde estou, (2) o destaque central, (3) o botão principal?
- [ ] Todos os textos têm contraste confortável e nenhuma fonte "quebra" o tema do jogo?
- [ ] Nenhum elemento interativo colide com status bar, notch ou barra de gestos?
- [ ] A diferença entre botão **ativo/selecionado**, **inativo**, **secundário** e **CTA principal** é óbvia?
- [ ] A paleta segue 60% fundo / 30% superfície / 10% acento sem poluição visual?
- [ ] Os tokens (cores, fontes, espaçamentos, raios de borda) estão documentados para ir direto ao código?
