# Padrão de Código do Autor & Arquitetura de Componentes — Magic King

Este guia captura **como o código do Magic King é escrito** (identificado diretamente nos arquivos de `lib/`) para manter consistência visual, legibilidade uniforme e uma arquitetura de componentes/widgets limpa.

---

## 1. Estilo e Convenções Observadas no Repositório

Seguir estas convenções garante que código novo pareça escrito pela mesma pessoa:

### Idioma e Nomenclatura
- **Identificadores de código sempre em inglês:** classes, métodos, propriedades, enums e arquivos (`HomeScreen`, `SideButtonsComponent`, `JadeWaveWidget`, `CardBackground`, `GameCard`, `GameMode`).
- **Comentários e docstrings (`///`) em português do Brasil:** claros, objetivos e orientados ao domínio/layout (ex.: `/// Paleta semântica, gradientes e temas por modo do Magic King`).
- **Marcadores de seção visual (`//?`):** O autor usa comentários `//? NomeDaSecao` (estilo *Better Comments*) para demarcar blocos relevantes em árvores de widgets mais ricas — use com moderação apenas em blocos estruturais principais, sem poluir código trivial.
- **Arquivos em `snake_case.dart`:** sempre alinhados ao nome da classe principal (`side_buttons_component.dart`, `jade_wave_widget.dart`, `app_colors.dart`).
- **Pastas existentes:** Respeite os nomes já existentes no repo (`deckComposer/`, `popUps/`, `shop_sceen.dart`) sem renomear em massa fora do escopo; para **novas** pastas e arquivos, use estritamente `snake_case`.

### Imports
- Prefira **imports absolutos `package:magic_king/...`** para arquivos do projeto (evita caminhos relativos frágeis `../../`).
- Ordene em 3 blocos:
  1. `dart:...`
  2. `package:flutter/...` e pacotes externos (`flutter_screenutil`, `google_fonts`, `flutter_animate`, `lucide_icons_flutter`, `flame`)
  3. `package:magic_king/...`
- Remova sempre imports não utilizados (validar com `flutter analyze`).

### Ordem Interna de Membros em Widgets e Classes
Siga a ordem padrão adotada em `lib/widgets/`, `lib/core/theme/` e `lib/screens/`:

1. **Campos `final` públicos/de configuração** (declarados **acima** do construtor).
2. **Construtor `const`** com `super.key` primeiro, seguido de parâmetros nomeados `required` (um por linha quando houver 2+ parâmetros, com vírgula final *trailing comma* para formatação limpa).
3. **Constantes / factories estáticas** (ex.: `AppModeStyle.classic`, `AppModeStyle.forMode`).
4. **`createState()`** (se `StatefulWidget`).
5. No `State`:
   - Campos de estado privado (`_isPressed`, `_isHovered`, `_ticker`, `_time`).
   - Getters derivados de layout/estado (ex.: `double get bricksOffset => 82.0.h;`).
   - Ciclo de vida (`initState`, `didUpdateWidget`, `dispose`).
   - `build(BuildContext context)` por último, mantendo-o legível e enxuto.

### Idiomas Modernos Já Adotados no Projeto
- **`abstract final class`** para namespaces de constantes/tokens/ícones (`AppColors`, `AppTypography`, `AppRadius`, `AppStroke`, `AppSpacing`, `AppIcons`, `AppTheme`).
- **`switch` expression** para mapeamentos exaustivos (`AppModeStyle.forMode(GameMode mode)`).
- **`.withValues(alpha: ...)`** em vez do depreciado `.withOpacity(...)`.
- **Spread (`...children`, `...widget.details`) e `for` em coleções** diretamente dentro de listas de widgets para composição limpa.
- **Trailing commas** consistentes para evitar linhas gigantes e facilitar diffs no Git.

---

## 2. Arquitetura de Componentes & Widgets em Dart/Flutter

### Onde Colocar Cada Peça
| Pasta | Responsabilidade | Exemplos no projeto |
| :--- | :--- | :--- |
| `lib/screens/<feat>/<feat>_screen.dart` | Composição macro da tela, `Scaffold`, `SafeArea` e ligação com a interface `I<Feat>Service`. | `HomeScreen`, `PerfilScreen`, `ConfigurationsScreen` |
| `lib/screens/<feat>/partials/` | **Partes/seções estruturais da tela** (blocos maiores da página que organizam o layout compondo `components/`). | `HomeSidebarPartial`, `HomeTopBarPartial`, `HomeHeroStagePartial`, `HomeBottomDockPartial`, `JadeWaveWidget`, `StarrySkyBackdrop` |
| `lib/screens/<feat>/components/` | **Componentes menores e atômicos** (peças focadas, enxutas e legíveis com uma única responsabilidade visual, usadas dentro das `partials/`). | `DeckSelectorCard`, `RankingCrestButton`, `PlayCtaButton`, `SidebarModeButton`, `FormatPillButton`, `AchievementCardComponent` |
| `lib/screens/<feat>/services/` | **Service exclusivo da tela**: exposto por `abstract interface class I<Feat>Service`, contendo comunicações (repositórios, mocks, API, bridge) e lógica não-visual. | `IHomeService` / `HomeService`, `IProfileService` / `PerfilService` |
| `lib/widgets/` | Componentes **reutilizáveis globais** do Design System, usados em 2+ telas. | `Bubblebutton`, `GameCard`, `HomeGreenButtons` |
| `lib/widgets/popUps/<nome>/` | Modais, diálogos e overlays globais. | `SelectModePopUp`, `FriendsPopUp`, `RankingPopUp` |
| `lib/core/theme/` | Tokens sincronizados (`app_tokens.dart` — **não editar à mão**) e semântica (`app_colors.dart`, `app_typography.dart`, `app_radius.dart`, `app_theme.dart`). | `AppColors`, `AppModeStyle`, `AppTypography` |

### Regras de Design de Widgets
1. **Prefira `StatelessWidget` por padrão:** Só use `StatefulWidget` quando o widget realmente gerencia estado efêmero próprio (hover, press, `Ticker`, `AnimationController`, `TextEditingController`). Ex.: `SideButtonsComponent` sem estado interno pode ser `StatelessWidget`.
2. **Extraia Widget (classe `const`), não método `_buildXxx()`:** Classes `StatelessWidget` permitem `const`, otimização de rebuild pelo Flutter e leitura isolada.
3. **Desacople widgets de lógica, comunicação e navegação:** Toda comunicação externa/interna e regra que não é visual vive em `lib/screens/<feat>/services/<feat>_service.dart`. Widgets e componentes recebem dados prontos e callbacks (`VoidCallback onTap`, `ValueChanged<GameMode> onModeSelected`) em vez de acessar serviços globais, mocks ou `Navigator.push` hardcoded lá dentro.
4. **Composição por slots (`child` / `children` / `details`):** Siga o padrão já usado em `JadeWaveWidget(children: ...)` e `Bubblebutton(details: ...)` para permitir extensão visual sem explodir flags booleanas no construtor.
5. **Performance em animações contínuas (padrão `CardBackground`):**
   - Use `Ticker` + `ValueNotifier` + `ValueListenableBuilder` passando a subárvore estática no parâmetro **`child:`** para nunca reconstruir os widgets internos a cada tick.
   - Sempre dê `dispose()` em `Ticker`, `AnimationController` e `ValueNotifier`.
6. **Feedback interativo multiplataforma (padrão `Bubblebutton`):**
   - Combine `MouseRegion(cursor: SystemMouseCursors.click)` + `GestureDetector` (ou `InkWell`) + `AnimatedScale` / `AnimatedContainer` para uma experiência polida tanto em mobile quanto em desktop/web.
7. **`CustomPainter` limpo (padrão `WavePartial`):**
   - Retorne `false` em `shouldRepaint` quando o desenho for estático, ou compare apenas os campos que realmente alteram o canvas.
   - Use proporções relativas a `size.width` / `size.height` em vez de pixels absolutos.
8. **Design Tokens obrigatórios em código novo:**
   - Use `AppColors`, `AppTypography`, `AppRadius`, `AppStroke`, `AppSpacing` e `AppIcons` (via `import 'package:magic_king/core/theme/app_theme.dart';`).
   - Nunca edite `lib/core/theme/app_tokens.dart` manualmente — ele é gerado por `scripts/sync_tokens.py`.

---

## 3. Exemplo Canônico no Estilo do Projeto

```dart
import 'package:flutter/material.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Card compacto de seleção de modo no estilo Starry Bubble Glass.
class ModeBadgeWidget extends StatelessWidget {
  final GameMode mode;
  final String label;
  final VoidCallback onTap;

  const ModeBadgeWidget({
    super.key,
    required this.mode,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppModeStyle.forMode(mode);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            gradient: style.glassFill,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color: style.glassBorder,
              width: AppStroke.bubble,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.uiBold(),
          ),
        ),
      ),
    );
  }
}
```
