<div align="center">
  
# Magic King (MK)


*O tempo é implacável, mas a magia obedece ao Rei.*

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Status](https://img.shields.io/badge/Status-Em_Desenvolvimento-purple?style=for-the-badge)

</div> 

**Magic King** é um Trading Card Game (TCG) altamente estratégico e digital, construído com [Flutter](https://flutter.dev/). Desenvolvido para oferecer partidas dinâmicas e táticas profundas, o jogo desafia os jogadores a gerenciarem recursos, posicionamento em campo e o fluxo do próprio tempo.

## Sobre o Jogo

Em MK, dois jogadores se enfrentam em um campo de 5 blocos. O objetivo é simples: zerar os pontos de vida do adversário. A execução, no entanto, exige maestria.

Diferente de card games tradicionais, Magic King substitui o conceito de "Cemitério" por um **Ciclo Temporal**. As cartas derrotadas não morrem para sempre; elas entram em um ciclo de espera (em turnos) até retornarem para sua mão. Jogadores habilidosos podem usar a ação de **"Dub"** para acelerar esse retorno, manipulando o tempo ao seu favor.

## Principais Mecânicas

### O Campo de Batalha

O posicionamento importa. Suas tropas invocadas devem viajar pelos 5 blocos do campo até colidir com defesas inimigas ou atingir o adversário diretamente.

### Sistema de Ciclo e "Dub"

Esqueça a morte permanente. Gerencie o tempo de retorno das suas cartas abatidas para orquestrar combos devastadores no futuro. Acelere o relógio usando a habilidade *Dub*.

### Combate Matemático e Preciso

O sistema de dano é visual e estratégico. A vida e o poder das tropas são medidos por **Dados** (ex: 2d6). Uma defesa perde dados inteiros ao ser atacada, recompensando cálculos exatos sem depender puramente da sorte da rolagem (exceto contra a vida do próprio jogador).

## Arquétipos de Cartas

| Tipo | Descrição |
|---|---|
| **Tropas** | A linha de frente. Podem ser de investida rápida (*Invocadas*) ou necessitarem de um turno de preparo (*Enviadas*). |
| **Spells** | Magias de dano direto ou Cartas de Proteção usadas em reação (*Reaction*) no turno do oponente. |
| **Construções**| Defesas pesadas e estáticas com altos pontos de vida para bloquear avanços inimigos. |
| **Equipamentos**| Modificadores poderosos para fortalecer suas tropas, muitas vezes com penalidades estratégicas. |
| **Campos** | Alteram as regras globais do tabuleiro continuamente enquanto estiverem ativos. |
| **1VB** | *"Uma Vez por Batalha"*. Efeitos épicos e permanentes, porém de uso único e sem retorno ao ciclo caso destruídos. |

## Stack Tecnológica

- **Engine de UI:** Flutter / Dart
- **Arquitetura:** Componentizada em Telas (`screens`), Widgets (`widgets`), Modelos de estado (`models`) e Design System (`core`).
- **Lógica e Física:** Matemática de grade e turnos implementada puramente em Dart.

## Como Iniciar

O ambiente de desenvolvimento roda 100% em containers (**VS Code Dev Container** + **Emulador Android 14** opcional por profile).

### 1. Subir o Emulador (Linux / Fedora — profile `fedora-nvidia`)

No terminal do host, na pasta do projeto:

```bash
# Libera o X11/XWayland para o container abrir a janela do celular
xhost +local:

# Sobe o Dev Container + Emulador Android 14 (GPU + barra de controles)
docker compose --profile fedora-nvidia up 
```

*(Na primeira vez, ou após alterar o `Dockerfile.emulator`, rode com `--build`.)*

### 2. Abrir no VS Code (Dev Container)

1. Abra a pasta do projeto no VS Code.
2. Aperte `Ctrl+Shift+P` e rode **`Dev Containers: Reopen in Container`**.

### 3. Conectar o Emulador e Rodar o Jogo

Dentro do Dev Container:

1. Conecte o ADB ao emulador rodando a task **`Conectar Emulador (ADB)`** (`Ctrl+Shift+P` → `Tasks: Run Task`) ou direto no terminal:
   ```bash
   adb connect emulator:5555
   ```
2. Selecione **`sdk gphone64 x86 64`** no canto inferior direito do VS Code.
3. Aperte **F5** para rodar o *Magic King* (o **Hot Reload** dispara automaticamente ao salvar com `Ctrl+S`).

### Rodar no Celular Físico (USB)

Ative a **Depuração USB** no aparelho, conecte o cabo e escolha um dos dois modos:

- **Pelo VS Code (recomendado — F5 + Hot Reload ao salvar):** com o Dev Container (`dev`) aberto, o celular já aparece automaticamente no seletor de dispositivos no canto inferior direito do VS Code (na primeira vez após essa atualização, recrie o container `dev`).
- **Direto pelo Docker Compose (sem VS Code):**
  ```bash
  docker compose --profile usb run --rm usb
  ```
  *(Não rode o profile `usb` ao mesmo tempo que o `adb` do container `dev`, para não disputarem a mesma porta USB.)*

### Comandos Úteis

```bash
# Encerrar containers (dev + emulador)
docker compose --profile fedora-nvidia down

# Subir apenas a versão Web (porta 8080)
docker compose --profile web up
```

No vscode:  
  • Para esconder só o spam do emulador: digite !EGL_emulation (o ! funciona como exclusão).
  • Para ver somente os logs do seu app Flutter (sumindo também os Reloaded ...): digite I/flutter.



<div align="center">
  <i>Construído com sangue, engrenagens arcanas e Flutter.</i>
</div>
