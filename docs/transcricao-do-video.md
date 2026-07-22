# Requisitos da transcrição de vídeo

O vídeo apresenta uma introdução geral ao projeto do jogo de cartas. Aqui está a 
estruturação dos dados extraídos desta primeira parte:
1. Escopo e Propósito do Projeto

* O vídeo é direcionado à inteligência artificial (Gemini) com o objetivo de explicar o funcionamento do jogo.
* O foco principal desta etapa é detalhar a estrutura das cartas e o funcionamento do campo de jogo.
* O objetivo final é fornecer informações suficientes para que a IA possa auxiliar na construção da aplicação digital ("framework") que suportará o jogo.
2. Estado Atual do Projeto

* O criador já possui um volume significativo de conteúdo: mais de 600 cartas criadas fisicamente.
* Essas cartas já estão catalogadas, com efeitos e características definidas.
* O desafio atual é transformar esse acervo físico e conceitual em objetos digitais dentro do jogo.
3. Elementos Centrais a Serem Definidos

Para que o jogo seja programado, o criador estabelece a necessidade de definir duas frentes principais:

* **Estruturas de Dados:** Definir as propriedades e variáveis que comporão cada carta no ambiente digital.
* **Arquétipos/Formas:** Categorizar as cartas em diferentes tipos ("arquétipos"), determinando como cada tipo se comporta e interage com as regras do jogo.
4. Tipos de Cartas (Início)

* **Carta Tropa:** O vídeo é encerrado no momento em que o criador apresenta o primeiro tipo de carta, denominado "Tropa", mostrando um exemplo físico (uma carta com o desenho de um esqueleto).

---

**Transcrição Parcial (Parte 1 de 13):**

"Olá Gemini, olá inteligência artificial que está vendo isso. Eu vou explicar aqui pra você como funciona basicamente a estrutura de cartas que vamos usar e o campo. Explicar mais ou menos como é o campo e as cartas, pra gente entender qual vai ser o framework e como a gente vai construir essa aplicação. Tudo bem? Então vamos lá. Aqui eu já separei alguns tipos de cartas que a gente tem aqui. Eu já fiz mais de 600 cartas, já catalogadas com efeitos e tudo bonitinho, que a gente vai ter que transformar em objetos do jogo, né? Eh, mas essas cartas elas precisam de... precisamos de umas estruturas e precisamos explicar como são as formas das cartas, os arquétipos das cartas que a gente usa pra definir como cada carta vai se comportar. Eh, aqui a gente tem uma carta tropa..."

Aqui está a atualização do documento com a transcrição e os requisitos extraídos da segunda parte do vídeo.

1. Escopo e Propósito do Projeto

* O vídeo é direcionado à inteligência artificial (Gemini) com o objetivo de explicar o funcionamento do jogo.
* O foco principal desta etapa é detalhar a estrutura das cartas e o funcionamento do campo de jogo.
* O objetivo final é fornecer informações suficientes para que a IA possa auxiliar na construção da aplicação digital ("framework") que suportará o jogo.

2. Estado Atual do Projeto

* O criador já possui um volume significativo de conteúdo: mais de 600 cartas criadas fisicamente.
* Essas cartas já estão catalogadas, com efeitos e características definidas.
* O desafio atual é transformar esse acervo físico e conceitual em objetos digitais dentro do jogo.

3. Elementos Centrais a Serem Definidos

Para que o jogo seja programado, o criador estabelece a necessidade de definir duas frentes principais:

* **Estruturas de Dados:** Definir as propriedades e variáveis que comporão cada carta no ambiente digital.
* **Arquétipos/Formas:** Categorizar as cartas em diferentes tipos ("arquétipos"), determinando como cada tipo se comporta e interage com as regras do jogo.

4. Tipos de Cartas e Mecânicas Associadas

* **Carta Tropa:** O vídeo introduz o primeiro arquétipo: a "Carta Tropa" (exemplificada por uma carta com o desenho de um esqueleto).
* **Mecânica de Movimentação (Tropa):** A carta Tropa possui a capacidade de se mover pelo campo. O movimento é limitado por "turnos", com cada turno de movimento correspondendo a uma "casa" ou "bloco" no campo. O exemplo dado é que uma carta que "anda 1" permanece um turno em seu bloco inicial antes de poder se mover novamente.
* **Mecânica de Combate (Tropa):** O final do vídeo indica que a movimentação e o posicionamento das Tropas estão ligados ao combate. O criador começa a explicar o que acontece quando uma Carta Tropa se move para uma posição ("na frente") ocupada por uma Tropa inimiga.

5. Dinâmica do Campo e Turnos

* **O Campo:** O campo de jogo é dividido em blocos ou "casas", por onde as cartas podem transitar. Os dados dispostos no campo (no vídeo) servem para representar o tempo (turnos) que uma carta está em um bloco.
* **Estrutura de Turnos:** O jogo segue uma estrutura de turnos alternados entre os jogadores. ("um turno meu, depois o turno do cara, depois meu turno").
* **Ações por Turno:** Durante o seu turno, o jogador tem a opção de realizar ações, sendo a movimentação a primeira ação detalhada ("dentro de um turno, a gente tem a opção de mover").

---

**Transcrição Parcial (Parte 2 de 13):**

"...carta tropa, como funciona a carta tropa. Essa, primeiramente vamos explicar como é que é o campo, né? Eh, aqui tem alguns dados, esses dados, cada dado desse representa o número que tá nesse dado aqui. Representa o número de turnos que uma carta tropa vai ficar aqui nesse dado, ou seja, se essa carta, ela anda um, ela só vai ficar um turno nesse bloco e o próximo turno ela anda. Turno... como é que anda, né? Um turno, é cada um... uma jogada... cada um, exatamente, cada um... cada jogada de um adversário, né? Então eu tenho um turno, depois eu passo pro turno do cara, depois é meu turno, depois é... É um jogo de turnos. Eh, e dentro de um turno a gente tem opção de mover. Quando eu tenho uma carta tropa, imagina que isso aqui é uma outra carta tropa. Se eu tenho uma carta tropa que tá na frente do inimigo, e eu ando essa... essa minha carta tropa..."

Documento de Design e Requisitos do Jogo (Atualização: Parte 3)

1. Estrutura do Campo e Fluxo de Turnos

* **O Campo:** O ambiente de jogo é dividido em blocos ou "casas", pelos quais as cartas podem transitar. O tempo de permanência de uma carta em um bloco é rastreado (representado fisicamente por dados).
* **Fluxo de Turnos:** O sistema é estritamente baseado em turnos alternados entre os jogadores.
* **Ações por Turno:** Durante o seu turno, o jogador possui um conjunto de ações possíveis para interagir com suas cartas no campo ou no "Ciclo" (detalhado abaixo). A movimentação é uma dessas ações principais.

2. Arquétipos de Cartas

Para fins de programação e organização lógica, as cartas são divididas em arquétipos. O primeiro arquétipo documentado é a **Tropa**. O jogo já possui um volume superior a 600 cartas catalogadas que precisarão ser convertidas em objetos estruturados no banco de dados, categorizadas por estes arquétipos.

3. Atributos da Carta Tropa

Cada carta Tropa possui parâmetros fundamentais que definem seu custo e comportamento no ciclo de vida:

* **Mana:** O custo de recurso exigido no momento da invocação da carta para o campo.
* **Turnos de Espera/Ciclo (Valor no verso):** Um número estático, impresso no verso da carta, que dita a penalidade de tempo (em turnos) que a carta deve cumprir fora de jogo após ser destruída.
* **Fator de Movimentação:** Determina a velocidade da tropa. Uma carta com "anda 1" deve permanecer um turno inteiro estacionada em seu bloco atual antes de poder avançar para o próximo bloco no turno seguinte.

4. Resolução de Combate

* **Engajamento:** Ocorre quando uma Tropa se movimenta ou se posiciona diretamente "na frente" de uma Tropa inimiga.
* **Dano Letal:** A mecânica de ataque descrita estabelece que, ao desferir um ataque contra a carta oponente, a tropa atingida "morre" (é retirada do campo).

5. O Ciclo (Substituição da Mecânica de Cemitério)

Em vez de um estado de descarte permanente (Cemitério), as tropas destruídas entram em uma zona de rotação ativa denominada **Ciclo**.

* **Entrada no Ciclo:** Ao ser destruída no campo, a carta é enviada ao Ciclo, e um contador é iniciado utilizando o seu valor de "Turnos de Espera/Ciclo".
* **Retorno à Mão:** A carta não é perdida permanentemente. Quando o contador de turnos de espera no Ciclo atinge o valor `0`, a carta retorna automaticamente para a mão do jogador, tornando-se disponível para ser invocada novamente mediante um novo pagamento de Mana.

6. Ação de "Dub" (Manipulação de Tempo no Ciclo)

O jogador possui uma ação ativa para intervir no tempo de espera das cartas que estão no Ciclo.

* **Condição de Uso:** A ação de "Dub" só pode ser declarada após a carta já ter passado pelo menos o seu primeiro turno de espera dentro do Ciclo.
* **Efeito:** Ao usar a ação de "Dub" em uma carta específica no Ciclo durante o seu turno, o jogador subtrai `1` do contador de espera daquela carta.
* **Escalabilidade:** Esta ação pode ser repetida nos turnos subsequentes do jogador ("no próximo eu vou jogar, eu vou poder dar dub de novo") até que o contador zere, acelerando o retorno da carta para a mão.

---

Registro de Transcrições

**Parte 1:**

> "Olá Gemini, olá inteligência artificial que está vendo isso. Eu vou explicar aqui pra você como funciona basicamente a estrutura de cartas que vamos usar e o campo. Explicar mais ou menos como é o campo e as cartas, pra gente entender qual vai ser o framework e como a gente vai construir essa aplicação. Tudo bem? Então vamos lá. Aqui eu já separei alguns tipos de cartas que a gente tem aqui. Eu já fiz mais de 600 cartas, já catalogadas com efeitos e tudo bonitinho, que a gente vai ter que transformar em objetos do jogo, né? Eh, mas essas cartas elas precisam de... precisamos de umas estruturas e precisamos explicar como são as formas das cartas, os arquétipos das cartas que a gente usa pra definir como cada carta vai se comportar. Eh, aqui a gente tem uma carta tropa..."

**Parte 2:**

> "...carta tropa, como funciona a carta tropa. Essa, primeiramente vamos explicar como é que é o campo, né? Eh, aqui tem alguns dados, esses dados, cada dado desse representa o número que tá nesse dado aqui. Representa o número de turnos que uma carta tropa vai ficar aqui nesse dado, ou seja, se essa carta, ela anda um, ela só vai ficar um turno nesse bloco e o próximo turno ela anda. Turno... como é que anda, né? Um turno, é cada um... uma jogada... cada um, exatamente, cada um... cada jogada de um adversário, né? Então eu tenho um turno, depois eu passo pro turno do cara, depois é meu turno, depois é... É um jogo de turnos. Eh, e dentro de um turno a gente tem opção de mover. Quando eu tenho uma carta tropa, imagina que isso aqui é uma outra carta tropa. Se eu tenho uma carta tropa que tá na frente do inimigo, e eu ando essa... essa minha carta tropa..."

**Parte 3:**

> "...eu posso bater nela, quando ela bate, ela morre. Se é uma carta que é uma tropa, que é uma carta mesmo, tipo esse aqui, cada carta tem uma quantidade de turnos e uma quantidade de mana que você gasta quando você invoca ela. E aí ela vai pro ciclo. Então se essa carta demora dois turnos, na parte de trás dela aqui, ela vai ficar dois turnos aqui no no cemitério. E aí no próximo... no meu próximo turno, eu vou passar, o cara vai jogar, depois sou eu... depois do primeiro turno que ela já tá no cemitério, eu posso escolher dar 'dub' na carta e aí ela vai andar um do turno. Então antes ela era dois, depois ela é um. No próxima vez ele vai jogar, eu vou jogar, eu vou poder dar dub de novo e aí quando o número chegar a zero, ela volta pra minha mão e eu posso invocar ela de novo. Por isso que é um ciclo e não é um cemitério."

7. Estrutura e Layout do Campo

* **Dimensões Padrão:** O campo de batalha é segmentado em uma linha contendo 5 posições primárias (representadas fisicamente no protótipo por 5 dados enfileirados).
* **Posicionamento Relativo:** As posições são numeradas sequencialmente de 1 a 5, onde 1 e 5 são as extremidades, 3 é o centro absoluto, e 2 e 4 são as posições intermediárias.

8. Estruturas Defensivas Pré-posicionadas

* **Condição Inicial:** O estado inicial do jogo conta com a presença de duas estruturas defensivas em campo (descritas tematicamente como arbustos ou pedaços de madeira).
* **Coordenadas de Inserção:** Estas defesas são fixadas especificamente nas posições intermediárias do campo, ou seja, nas posições **2** e **4**.
* **Atributo de Resistência:** Cada estrutura defensiva possui um valor de vida correspondente a um dado de seis faces (1d6).
* **Propósito Sistêmico:** Atuam como a primeira linha de bloqueio tático, exigindo que o adversário lide com esses obstáculos antes de avançar livremente pelo campo.

9. Restrição de Combate Inicial

* **Regra do Primeiro Turno:** Há uma limitação mecânica no início da partida. No exato primeiro turno em que um jogador atua, é vedada a possibilidade de declarar um ataque direto ao oponente.

---

Registro de Transcrições (Atualização)

**Parte 4:**

> "...porque as cartas voltam para minha mão. Perfeito? O deck de cartas que fica na sua mão. É... Então eu tenho aqui... vamos explicar um pouco mais do campo, né? Aqui eu tenho então o quanto cada carta se move. [outra voz: as defesas] Do lado... Por padrão, a gente começa com duas defesinhas que a gente pode criar, que elas são arbustos, são pedaços de madeira, não sei, depende de como a gente vai criar, como a gente vai desenhar o campo. Mas por padrão são 5 dados, um dado no meio, e sem ser nos dados das pontas, os dados do meio, né? No dado respectivo 2 e 4, a gente tem essa pequenina construção que vai ter um d6 de vida cada, que vai ser como uma primeira defesa. No primeiro turno que a pessoa joga, a pessoa não pode bater diretamente."


Documento de Design e Requisitos do Jogo (Atualização: Parte 5)

10. Sistema de Atributos: Vida e Dano por Quantidade de Dados

* **Representação de HP:** A vida e o dano das tropas e construções presentes no campo de jogo são quantificados diretamente pela **quantidade de dados** atribuídos a elas (por exemplo, dados de seis faces ou d6).
* **Resolução Determinística de Combate:** O cálculo de dano não envolve rolagens estocásticas. Funciona sob um sistema de *Hit Points* fixos baseados em contagem de dados: ao sofrer dano (ex: 1 dado de dano), o montante de vida é reduzido diretamente na quantidade de dados correspondente (passando de 2 dados para 1 dado, por exemplo), sem necessidade de rolar os dados para verificar o valor do impacto.

11. Restrição de Combate no Primeiro Turno (Reforço)

* **Impedimento Absoluto:** Fica estabelecido que, mesmo que o jogador disponivele de cartas e recursos suficientes no turno inicial para destruir defesas e atingir o oponente, a ação ofensiva é rigidamente bloqueada. O combate direto é autorizado apenas a partir do segundo turno em diante.

---

Registro de Transcrições (Atualização)

**Parte 5:**

> "Então mesmo que eu tenha, eh, cartas suficiente para conseguir bater, tirar essa defesa e bater no cara, eh... Você não vai poder bater no primeiro turno, certo? Então, após os, o segundo turno subsequentes, você vai poder bater. Mas do primeiro turno você não bate, tudo bem? Dano e vida igual a dados. No campo, a quantidade de dados, a quantidade de dano é a quantidade de vida que tropas têm no campo é contado por quantidade de dados. Então, se eu tenho dois d6, eu tenho dois dados de seis de vida. Eh, essa construção aqui, digamos que ela tem dois dados de seis de vida, eu bato um d6 de dano, eu não vou rodar os dados. Eu vou bater diretamente e se ela tem dois, ela vai ter um. É como se fosse hit points. E quando ela bate diretamente..."

Documento de Design e Requisitos do Jogo (Atualização: Parte 6)

12. Dualidade do Sistema de Dano e Vida

O sistema de resolução de combate possui duas lógicas estruturais distintas, aplicadas estritamente de acordo com a natureza de preservação do alvo:

* **Vida por Quantidade de Dados (Sistema Estático):** Aplicado a elementos cujos pontos de vida são medidos em volume de dados (ex: tropas e algumas estruturas). A resolução é algorítmica e direta: a quantidade de dados da fonte de dano é subtraída da quantidade de dados do alvo. **Não há rolagem.**
* **Vida Quantitativa / Hit Points (Sistema Variável):** Aplicado a entidades com um valor numérico absoluto de vida (ex: uma parede com 20 HP, ou o avatar do próprio jogador). A resolução exige a **rolagem** dos dados de ataque. O somatório das faces sorteadas define o dano exato a ser deduzido do HP total do alvo.

13. Atributos do Jogador e Modos de Partida

* **Condição de Vida do Jogador:** A saúde dos jogadores opera obrigatoriamente sob o Sistema Variável (Hit Points quantitativos). Desta forma, ataques direcionados diretamente ao jogador exigem a rolagem dos dados da carta atacante.
* **Arquitetura de Modos de Jogo:** A aplicação deve suportar a configuração de múltiplos "modos" que alteram as premissas iniciais.
* **Modo "Partida Clássica":** Configuração padrão do sistema onde cada jogador inicia a sessão com **40 pontos de vida**.
* **Variáveis de Configuração:** Uma segunda voz no registro cita o valor **20**, indicando a necessidade do sistema prever partidas rápidas ou modos alternativos com uma reserva de vida cortada pela metade.

---

Registro de Transcrições (Atualização)

**Parte 6:**

> "é a algo que tem vida quantitativa, ou seja, se eu tô batendo numa parede que tem 20 de vida especificamente, não é dois d6 de dano. Ou então se eu tô batendo em alguém que tem 20 de vida. [outra voz: são danos diferentes] Eu vou rolar os dados. Então se o que eu tô batendo tem vida hit point, a gente bate, rola os dados. Se a vida é quantitativa de, de números, de, de quantidade de dados, a gente vai diminuir a quantidade de número de dados pela quantidade total de número de dados que algo possui. Tudo certo? Então, aqui do lado esquerdo a gente tem a quantidade de vida que a pessoa possui. Então por padrão aqui, a gente pode definir alguns modos. O que a gente tá jogando aqui, o padrão que a gente definiu como a partida clássica é cada um com 40 de vida. [outra voz: e 20] e..."


14. Limite de Cartas do Deck Principal

O deck principal do jogador é estritamente composto por um total de 20 cartas. Esta restrição quantitativa define o volume absoluto de recursos e opções primárias disponíveis para a execução da estratégia durante a partida.

15. Estrutura e Posicionamento do Subdeck

O ecossistema do jogo prevê a implementação de um deck auxiliar classificado como "Subdeck", operando em paralelo ao deck principal.

* **Layout Físico/Digital:** Quando existente, o subdeck deve ser posicionado à esquerda do deck principal do jogador.
* **Isolamento de Contagem:** As cartas armazenadas no subdeck são categoricamente isoladas do deck principal e não contabilizam para o limite obrigatório de 20 cartas.

16. Lógica de Condição e Requisição do Subdeck

A presença de um subdeck na partida não é uma constante universal, mas sim uma dependência arquitetural da construção do deck do jogador.

* **Ativação por Dependência:** O subdeck é gerado e exigido apenas se o jogador incluir em seu deck principal cartas que possuam habilidades ou requisitos atrelados a cartas externas. Em essência, ele abriga "cartas que utilizam de outras cartas".
* **Fluxo de Invocação Externa:** O vídeo estabelece um cenário onde uma carta principal possui a capacidade de "invocar uma metralhadora". A entidade "metralhadora" é uma carta distinta com propriedades próprias. Para garantir a coesão sistêmica sem inflar o deck principal, a carta da metralhadora aguarda no subdeck e é trazida ao jogo somente no momento em que a carta principal engatilha sua invocação.

---

Registro de Transcrições (Atualização)

**Parte 7:**

> "...e 20 cartas, né? Quando a gente tem aqui nosso deckzinho, o deckzinho ele fica aqui, especificamente. Quando a gente tem uma... subdeck. Quando tem um subdeck, o deck fica aqui do ladinho esquerdo da quantidade de cartas que você tem. Da mesma coisa do outro lado. [Outra voz: Fala os requisitos para ter um subdeck] É... então os requisitos para você ter um subdeck, né? Se você possui alguma carta que consegue ter alguma carta que precisa pra invocar ela, ou alguma carta que precisa de algo a mais que não é contado no seu deck. Por exemplo, eu tenho uma carta que invoca uma metralhadora, mas essa metralhadora, ela não tá no meu deck, então eu preciso da minha metralhadora no subdeck. Algumas coisas assim, beleza? [Outra voz: Cartas que utilizam de outras cartas] Isso, cartas que utilizam de outras cartas pra fazer o subdeck. Mas vamos com calma, certo? Primeiro vamos definir aqui os..."

17. Subdivisões do Arquétipo de Tropa e Comportamento de Entrada

O arquétipo primário "Tropa" é ramificado em duas subcategorias distintas, definidas exclusivamente pelo seu comportamento mecânico no exato momento em que entram no campo de jogo. Esta distinção dita o ritmo da ofensiva do jogador.

17.1. Tropa Invocada (Ofensiva Imediata)

* **Ação de Investida:** A "Tropa Invocada" possui uma mecânica de avanço automático no turno em que é jogada.
* **Trajetória e Limite:** Assim que posicionada, a carta se desloca linearmente pelo campo, avançando de casa em casa até o seu alcance máximo de ataque ou até a última posição do campo (o último dado).
* **Resolução de Colisão:** O movimento cessa ao encontrar o primeiro obstáculo.
* Se houver uma estrutura defensiva no trajeto, a tropa colide, aplica o seu dano contra a defesa e recua, encerrando sua ação.
* Se o caminho estiver completamente livre de defesas, a tropa conclui a trajetória e atinge diretamente os pontos de vida do jogador adversário no mesmo turno de sua entrada.



17.2. Tropa Enviada (Posicionamento e Inércia)

* **Entrada Estática:** Em oposição direta à carta invocada, a "Tropa Enviada" não possui capacidade de movimentação ou ataque imediato no turno de sua colocação.
* **Inércia Obrigatória:** Ao ser jogada, ela permanece estacionada e bloqueada na sua posição de origem durante todo o turno inicial.
* **Liberação de Ações:** A carta ganha a capacidade de avançar pelas casas do campo, atacar ou ativar seus efeitos mecânicos específicos apenas a partir do próximo turno do jogador que a controla.

---

Registro de Transcrições (Atualização)

**Parte 8:**

> "tipos de carta. Primeiro já falei aqui do... da tropa, mas eu também tenho outro tipo de tropa que é colocada aqui, que ela é uma tropa enviada. A carta invocada, ela vai bater... ela é como... ela vai andar até o máximo de ataque que você... o primeiro... a primeira defesa. Se não tivesse dados aqui, o que acontece, ela anda, ela vai andando até o último dado. Se não possuir defesa alguma no meio do caminho, ela vai bater diretamente e atingir os pontos de vida. Se eu tenho algo que tá barrando essa defesa no caminho, por exemplo eu tenho essa construção base aqui, eu bato nessa construção e volto. Essa é a carta invocada. Se eu tenho a carta enviada, é uma tropa que ela não faz esse movimento no começo do turno de bater diretamente. Ela fica parada aqui. E aí ela no próximo turno que vai poder andar e ir andando ou ativar algum efeito dela."

18. Arquétipo de Carta: Spell (Magia)

* O ecossistema do jogo possui o arquétipo de cartas "Spell" ou "Magia".
* O comportamento mecânico fundamental da magia é a execução de um ataque direto (exemplo: uma bola de fogo atingindo uma defesa) sem a permanência da carta no campo de jogo.
* Imediatamente após a resolução de seu efeito e ataque, a carta Spell é enviada diretamente para a mecânica de Ciclo.
* A carta de magia no Ciclo obedece à mesma regra de contagem de turnos e aplicação da ação "Dub" detalhada anteriormente, necessitando aguardar o seu turno de entrada antes que a contagem possa ser acelerada.
* O sistema deve prever variantes dentro deste arquétipo, sendo explicitamente citada a existência de magias com efeito em "área".

19. Arquétipo de Carta: Construção

* É introduzido um novo arquétipo denominado "Construção".
* Cartas de construção são invocadas diretamente no campo e permanecem estáticas na posição escolhida.
* Diferenciam-se das cartas Tropa pela ausência total de parâmetros ou capacidades de movimento.
* O atributo primário e definidor de uma carta de Construção é a sua quantidade de vida.
* O documento registra a carta "Parede" como exemplo deste arquétipo, estruturada mecanicamente com um total de vida equivalente a 4d6 (quatro dados de seis faces).

---

Registro de Transcrições (Atualização)

**Parte 9:**

> "...um caso. Então temos cartas tropas enviadas e cartas tropas invocadas. Temos também cartas spells que fazem esse movimento, uma carta de magia, é uma carta que faz esse movimento de ataque direto a você e depois vai para o cemitério diretamente. Então se eu tenho essa carta de bola de... essa carta de bola de fogo, eh ela vai bater nesse... nessa defesa, ela vai direto diretamente ao ciclo e vai ficar três turnos. Nesse turno eu não vou poder botar ela, mas no próximo turno eu vou poder dar dub. Tem uma variante que é a área. E aí por exemplo, eh aqui eu tenho uma parede, que é uma carta construção que você invoca essa construção e ela fica parada nesse campo. É como se fosse uma tropa só que ela não tem movimento e ela é definida por uma quantidade de vida que essa carta tem. Nesse caso aqui a parede, a parede é uma carta muito simples, ela tem um total de 4 d6 de vida aqui e é isso que define essa carta. Ela vai..."

20. Arquétipo de Carta: Proteção (Reação)

O décimo vídeo introduz o arquétipo de "Proteção", introduzindo uma camada de interatividade durante o turno do adversário.

* **Mecânica de Reação ("Reaction"):** As cartas de proteção são jogadas em resposta a uma ação inimiga, especificamente quando o jogador é alvo de um ataque direto.
* **Resolução do Efeito:** Ao ser ativada na mão do jogador em resposta a um ataque (como uma tropa inimiga atacando os pontos de vida do jogador), a carta de proteção aplica o seu efeito defensivo e, em seguida, é enviada para o Ciclo.
* **Negação de Ataque e Efeitos Duradouros:** A carta de proteção tem a função primária de defender o jogador do ataque engatilhado. O vídeo exemplifica com uma carta que não apenas nega o ataque imediato, mas possui um efeito contínuo de imunidade: "Durante 2 turnos, você não toma dano".
* **Fim do Turno do Inimigo:** O vídeo sugere que após a resolução da carta de proteção e a negação do ataque, o atacante original retorna à sua posição ("vai voltar e talvez fique"), indicando que a ação ofensiva foi frustrada.

---

Registro de Transcrições (Atualização)

**Parte 10:**

> "...não vai ter uma quantidade de dano. [outra voz: e de mana?] Já falei. Eh, beleza, temos também outro tipo de spell, que é uma spell de proteção. Ou, ou uma, uma carta do tipo... defesa. Uma carta do tipo defesa, ela vai ser... ela tem, ela pode ser utilizada na reaction de alguém. Então, por exemplo, se eu tenho esse meu... esse meu esqueleto e ele bate diretamente em mim. É, o esqueleto do meu inimigo, né, ele bate diretamente em mim. Eu tenho essa carta de reação na minha mão, eu posso usar essa carta de reação e ela vai pro cemitério e eu vou defender essa carta. Nesse caso de proteção, por exemplo, ela tem um efeito que dura dois turnos. Então, 'durante 2 turnos, você não toma dano'. Então essa carta tem um efeito que é ativado, né? E aí depois essa carta, ela vai ser, vai negar o ataque dela, vai voltar e talvez fique..."

21. Arquétipo de Carta: Equipamento

O décimo primeiro vídeo introduz o arquétipo de "Equipamento", adicionando uma nova dimensão estratégica de buffs e debuffs às cartas em campo.

* **Mecânica de Anexo:** As cartas de equipamento não operam de forma autônoma; elas precisam ser "usadas" (anexadas) a uma carta Tropa específica que já esteja no campo de jogo.
* **Efeitos e Modificadores:** Uma vez anexada, a carta de equipamento modifica os atributos base da tropa. Esses modificadores podem ser positivos (como aumento de dano) ou defensivos (como imunidade).
* **O Exemplo Prático:** O vídeo descreve detalhadamente uma carta de equipamento que concede à tropa "imunidade a feitiços" (magias).
* **A Troca (Debuff Estratégico):** O sistema permite que um equipamento, embora conceda um buff forte, imponha uma penalidade significativa. No exemplo dado, ao equipar a carta que concede imunidade a feitiços no esqueleto, o jogador é penalizado, pois essa tropa perde a capacidade de se mover ("essa carta não vai poder andar").
* **Escalabilidade de Dano:** É mencionado que o sistema também comportará equipamentos focados exclusivamente em agressividade, como "uma espada", que concederá modificadores diretos de dano ("dá mais dano") à tropa.

---

Registro de Transcrições (Atualização)

**Parte 11:**

> "...sendo ativada aqui durante um turno, né, em execução ou coisa do tipo. Perfeito? Então já foi tropa, spell, construção, eh... tropas de... cartas de spell ou cartas de defesa no geral. Temos aqui umas cartas de equipamento que são cartas que eu posso usar em uma tropa e ela vai ter um efeito ou vai aumentar o dano de acordo com a carta de equipamento. Então por exemplo, essa carta aqui especificamente... é... ele dá... a carta equipada imunidade a feitiços. Porém, essa carta não vai poder andar. É isso que essa carta fala aqui na descrição dela. Então, se eu usar ela no meu, no meu esqueleto, ele não vai poder andar, é, mas ele fica imune a feitiços. Certo? Então cada carta de equipamento eu posso ter uma carta equipamento que é uma espada, que ela dá mais dano e aí quando eu bato no, no... nessa tropa aqui invés... nessa construção aqui de defesa em vez de..."

22. Arquétipo de Carta: Campo

O décimo segundo vídeo expande as categorias de cartas introduzindo o arquétipo "Campo", que altera as condições do ambiente de jogo.

* **Mecânica de Instância:** Uma carta de Campo, ao ser jogada, é posicionada de forma contínua, permanecendo ativa no tabuleiro.
* **Efeitos Passivos e Contínuos:** Diferente de uma magia instantânea, a carta de Campo fornece um efeito ou vantagem persistente. O vídeo ressalta que ela possui "um efeito contínuo que vai poder ser ativado todo turno".
* **Exemplo de Efeito ("Cemitério de Esqueletos"):** O vídeo demonstra uma carta que exemplifica essa mecânica: "quando um esqueleto morre, eu posso..." (a frase é interrompida, mas a carta mostrada detalha que ela cria novos esqueletos ou distribui dano quando um esqueleto morre). Isso demonstra como o Campo cria uma regra global ou condicional enquanto estiver ativo.

23. Arquétipo de Carta: 1VB (Uma Vez por Batalha)

O vídeo também apresenta uma nova subclasse de carta chamada "1VB", que possui restrições severas de uso.

* **Uso Único:** Como o nome sugere, "cartas de uma vez por batalha", são cartas extremamente limitadas. Uma vez que seu efeito é ativado, ela não pode ser reutilizada na mesma partida.
* **Semelhança com Campo:** Assim como as cartas de Campo, elas possuem um "efeito contínuo que não é ativado", mas ficam equipadas ou preparadas até que o jogador decida usá-las.
* **Posicionamento:** Estas cartas são posicionadas em um espaço específico no tabuleiro, prontas para serem acionadas no momento estratégico adequado, mas sua ativação é definitiva.

---

Registro de Transcrições (Atualização)

**Parte 12:**

> "...construção aqui de defesa em vez de 4, eu vou bater 5. É coisas assim. Certo? Além disso, temos também a carta de... é... carta Campo. A carta Campo, ela não tem aqui descrição aqui na frente, a descrição dela é atrás, né? E ela vai poder... ela vai ter um efeito contínuo que vai se poder ser ativado todo turno. É isso que faz uma carta Campo. Ela vai ter um efeito contínuo todo turno. Temos também cartas que têm efeito contínuo que não é ativado, que é a carta 1VB. Que é as cartas de uma vez por batalha, que elas são equipadas aqui. As cartas Campo, elas são equipadas... você coloca ela aqui e ela tá valendo. Você pode ativar o efeito dela, então você vai selecionar o efeito dela, fazer alguma coisa em campo. É... ou ela vai ficar aqui e eu vou poder criar alguma coisa com ela. Por exemplo, essa carta aqui, ela é uma carta Campo que 'quando um esqueleto morre, eu posso distribuir'..."

24. Expansão do Arquétipo: Campo (Efeitos Mistos e Posicionamento)

O décimo terceiro vídeo aprofunda as mecânicas das cartas de Campo, estabelecendo que elas não se limitam a efeitos passivos.

* **Dualidade de Efeitos:** Uma única carta de Campo pode possuir simultaneamente um "efeito contínuo" (passivo e persistente) e um "efeito de ação" (ativo e engatilhado por turno).
* **Exemplo Prático (Geração de Tropas):** O vídeo descreve um Campo com efeito de ação focado em "combate", capaz de gerar ("criar") um novo esqueleto com atributos definidos (1d6 de dano e 1d6 de vida) a cada turno.
* **Restrição Visual:** Confirmando a estrutura do design, cartas de Campo não possuem texto descritivo em sua face frontal; todas as regras e efeitos estão redigidos exclusivamente no verso da carta.
* **Slot Específico:** Devido à presença de efeitos de ação, a carta de Campo exige a alocação em um "slot" específico no tabuleiro, fixando sua posição para a manutenção da habilidade.

25. Expansão do Arquétipo: 1VB (Permanência e Morte Absoluta)

O comportamento das cartas "1VB" (Uma Vez por Batalha) é detalhado com novas restrições de ciclo de vida e economia.

* **Custo de Ativação:** Cartas 1VB possuem um custo de invocação padrão e exigem o gasto de "Mana" para serem postas em jogo.
* **Duração Indeterminada:** Diferente de magias, proteções ou tropas com turnos contados, a carta 1VB "não tem quantidade de turno". Uma vez ativada e posicionada, seu efeito contínuo torna-se permanente ("para sempre").
* **Condição de Remoção:** A única forma de interromper o efeito de uma carta 1VB é se o adversário aplicar um efeito específico de remoção direcionado a ela.
* **Exclusão do Sistema de Ciclo:** Esta é a regra mais crítica extraída desta etapa: se uma carta 1VB for retirada do campo por um efeito inimigo, ela sofre remoção absoluta. Ela **não** é enviada para o Ciclo (Cemitério rotativo) para contagem de retorno. Ela "não volta pro jogo" em nenhuma hipótese durante o restante da partida.

---

Registro de Transcrições (Atualização)

**Parte 13:**

> "...de dano. E eu também posso criar um esqueleto de um d6 de dano e um d6 de vida por turno do tipo combate. Tá vendo? Então ela tem um efeito contínuo e um efeito de ação. Mas justamente por ela ter um efeito de ação, ela é uma carta campo que vai ficar nesse slot. As cartas campo também não têm descrição aqui na frente, as descrições são atrás. Certo? Mas eu também posso ter uma carta 1VB. Por exemplo, essa carta aqui ela vem, ela não tem quantidade de turno, ela tem uma quantidade de... ela fala aqui uma vez por batalha. Ela continua tendo mana, mas ela é uma carta de uma vez por batalha que quando eu uso ela, eu coloco ela aqui, e aí ela vai ser para sempre, ela vai ficar aqui para sempre sendo utilizada até que alguém retire ela por algum efeito ou coisa do tipo. Mas se ela for retirada ela não volta pro jogo e ela tem um efeito contínuo para sempre."


26. Finalização do Arquétipo 1VB: Penalidade de Morte Aliada

O décimo quarto vídeo conclui a explicação do arquétipo 1VB, detalhando um tipo específico de efeito contínuo baseado em um gatilho negativo.

* **Gatilho de Morte:** A carta mostrada (uma 1VB com desenho de espadas cruzadas) é ativada "quando uma carta sua morre" (uma carta aliada).
* **Penalidade (Dano Indireto):** O efeito dessa 1VB não é um buff, mas um debuff para o próprio jogador ou sua carta: quando uma tropa aliada é destruída, a carta 1VB inflige "mais 2d6 nela". Isso reforça que cartas de efeito contínuo podem ter mecânicas de penalidade ou risco estratégico.

27. Introdução de Mecânicas Especiais: O Conceito de "Sangue"

* **Palavra-chave Mecânica:** O vídeo cita a existência de cartas que são "usadas com mecânica, tipo sangue".
* **Invocação Condicional:** Essas cartas não são simplesmente invocadas com mana, mas "invocadas com mecânica". Embora o vídeo não se aprofunde nas regras específicas da mecânica de "sangue", ele estabelece a necessidade de o sistema suportar condições de invocação complexas e variáveis além do custo padrão, indicando um nível avançado de design de jogo a ser implementado futuramente.

28. Resumo da Estrutura Sistêmica do Jogo

O vídeo encerra com uma recapitulação de todos os sistemas e estruturas que compõem o escopo "macro" do jogo. O framework deve ser capaz de gerenciar e integrar os seguintes elementos:

* **Deck Principal e Subdeck (Deck Extra).**
* **Sistema de Vida (Hit Points Variáveis e Vida por Dados).**
* **O Campo (5 posições, defesas iniciais, posicionamento de Cartas de Campo).**
* **O Ciclo (Sistema de Cemitério Rotativo com "Dub").**
* **Arquétipos de Cartas:** Tropa (Invocada e Enviada), Spell (Magia e Proteção/Reação), Construção, Equipamento, Campo e 1VB.

---

Registro de Transcrições (Atualização)

**Parte 14:**

> "sempre da partida. Então por exemplo, uma carta ela morre e você dá mais dois d6 nela. Então se essa, se uma carta sua morrer, você vai dar mais dois d6 de dano pra ela. O que faz essa carta ser um efeito contínuo. [Outra voz: Tem cartas também que são usadas com mecânica tipo sangue e que são invocadas com mecânica.] Sim, é, tem algumas cartas também que são por mecânicas do jogo mas não vamos entrar nisso agora, depois a gente pode fazer coisas assim. Perfeito? Então é isso, a gente falou das cartas 1VB, falamos do do deck extra, falamos do deck, falamos da vida, falamos do campo, falamos do cemitério do jogo, falamos dos tipos de carta, esses são completamente os tipos de carta. E é isso, no geral esse é o macrozão do jogo."

A transcrição e estruturação dos requisitos macro do jogo foram concluídas com sucesso. O documento está pronto para ser utilizado na modelagem do framework. Como você gostaria de proceder? Deseja que eu elabore uma proposta de arquitetura de banco de dados ou esboce as classes em alguma linguagem específica?
