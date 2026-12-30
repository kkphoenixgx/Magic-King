import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Opção de elemento para o filtro de 19 elementos do Magic King.
class StarryElementOption {
  final String name;
  final Color dotColor;
  final String assetPath;

  const StarryElementOption({
    required this.name,
    required this.dotColor,
    required this.assetPath,
  });

  /// Catálogo completo dos 19 elementos oficiais com emblemas artesanais.
  static const List<StarryElementOption> allElements = [
    StarryElementOption(
      name: 'Tempo',
      dotColor: Color(0xFF33E8B2),
      assetPath: 'assets/images/elements/tempo.png',
    ),
    StarryElementOption(
      name: 'Arcano',
      dotColor: Color(0xFF9E8BFF),
      assetPath: 'assets/images/elements/arcano.png',
    ),
    StarryElementOption(
      name: 'Fogo',
      dotColor: Color(0xFFFF788B),
      assetPath: 'assets/images/elements/fogo.png',
    ),
    StarryElementOption(
      name: 'Água',
      dotColor: Color(0xFF54C2FF),
      assetPath: 'assets/images/elements/agua.png',
    ),
    StarryElementOption(
      name: 'Luz',
      dotColor: Color(0xFFFFE169),
      assetPath: 'assets/images/elements/luz.png',
    ),
    StarryElementOption(
      name: 'Noturno',
      dotColor: Color(0xFFE35BC0),
      assetPath: 'assets/images/elements/noturno.png',
    ),
    StarryElementOption(
      name: 'Mágico',
      dotColor: Color(0xFFC980FF),
      assetPath: 'assets/images/elements/magico.png',
    ),
    StarryElementOption(
      name: 'Raio',
      dotColor: Color(0xFFFFD166),
      assetPath: 'assets/images/elements/raio.png',
    ),
    StarryElementOption(
      name: 'Combate',
      dotColor: Color(0xFFFF6B6B),
      assetPath: 'assets/images/elements/combate.png',
    ),
    StarryElementOption(
      name: 'Montaria',
      dotColor: Color(0xFFF4A261),
      assetPath: 'assets/images/elements/montaria.png',
    ),
    StarryElementOption(
      name: 'Defensivo',
      dotColor: Color(0xFF4ECDC4),
      assetPath: 'assets/images/elements/defensivo.png',
    ),
    StarryElementOption(
      name: 'Natureza',
      dotColor: Color(0xFF52B788),
      assetPath: 'assets/images/elements/natureza.png',
    ),
    StarryElementOption(
      name: 'Terra',
      dotColor: Color(0xFFB08968),
      assetPath: 'assets/images/elements/terra.png',
    ),
    StarryElementOption(
      name: 'Infinito',
      dotColor: Color(0xFF72EFDD),
      assetPath: 'assets/images/elements/infinito.png',
    ),
    StarryElementOption(
      name: 'Abismo',
      dotColor: Color(0xFF7B2CBF),
      assetPath: 'assets/images/elements/abismo.png',
    ),
    StarryElementOption(
      name: 'Cura',
      dotColor: Color(0xFFA8E6CF),
      assetPath: 'assets/images/elements/cura.png',
    ),
    StarryElementOption(
      name: 'Primordial',
      dotColor: Color(0xFFFF9F1C),
      assetPath: 'assets/images/elements/primordial.png',
    ),
    StarryElementOption(
      name: 'Vento',
      dotColor: Color(0xFF90E0EF),
      assetPath: 'assets/images/elements/vento.png',
    ),
    StarryElementOption(
      name: 'Gelo',
      dotColor: Color(0xFFADE8F4),
      assetPath: 'assets/images/elements/gelo.png',
    ),
  ];
}

/// Abre o seletor dropdown de Deck Ativo (`06 · Pop-ups — Bloco 5A`).
Future<String?> showStarryDeckSelect({
  required BuildContext context,
  required List<HomeDeckSummary> decks,
  required String selectedDeckId,
  VoidCallback? onCreateDeckTap,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: const Color(0x99090514),
    builder: (dialogContext) {
      return StarryDeckSelectDialog(
        decks: decks,
        selectedDeckId: selectedDeckId,
        onDeckSelected: (deckId) => Navigator.of(dialogContext).pop(deckId),
        onCreateDeckTap: onCreateDeckTap == null
            ? null
            : () {
                Navigator.of(dialogContext).pop();
                onCreateDeckTap();
              },
      );
    },
  );
}

/// Dropdown estilizado de Deck Ativo (`Select / ActiveDeck_Open`).
class StarryDeckSelectDialog extends StatelessWidget {
  final List<HomeDeckSummary> decks;
  final String selectedDeckId;
  final ValueChanged<String> onDeckSelected;
  final VoidCallback? onCreateDeckTap;

  const StarryDeckSelectDialog({
    super.key,
    required this.decks,
    required this.selectedDeckId,
    required this.onDeckSelected,
    this.onCreateDeckTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeDeck = decks.firstWhere(
      (deck) => deck.id == selectedDeckId,
      orElse: () => decks.first,
    );

    return StarryModalSurface(
      width: 274,
      maxHeight: 340,
      padding: EdgeInsets.all(10.r),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF524184A), Color(0xFA1B113B)],
      ),
      borderColor: const Color(0xFF66FFCC),
      borderWidth: AppStroke.bubble,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //? Trigger superior
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                height: 34.r,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF160E2E),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: const Color(0xFF33E8B2),
                    width: 1.6,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${activeDeck.name} (${activeDeck.countBadge})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 11,
                          color: const Color(0xFFFFF9EE),
                        ),
                      ),
                    ),
                    Icon(
                      AppIcons.chevronUp,
                      size: 14.r,
                      color: const Color(0xFF33E8B2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 7.r),

          //? Opções de Decks
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: decks.length,
              separatorBuilder: (_, _) => SizedBox(height: 6.r),
              itemBuilder: (context, index) {
                final deck = decks[index];
                final isSelected = deck.id == selectedDeckId;
                final modeStyle = AppModeStyle.forMode(deck.mode);

                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onDeckSelected(deck.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      height: 46.r,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0x3333E8B2)
                            : const Color(0xFF1E143D),
                        borderRadius: AppRadius.sharpBorder,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF66FFCC)
                              : Colors.white.withValues(alpha: 0.20),
                          width: isSelected ? 1.5 : AppStroke.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        deck.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.uiBold(
                                          size: 11,
                                          color: const Color(0xFFFFF9EE),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 5.w,
                                        vertical: 1.5.r,
                                      ),
                                      decoration: BoxDecoration(
                                        color: modeStyle.iconAccent
                                            .withValues(alpha: 0.20),
                                        borderRadius: BorderRadius.circular(4.r),
                                        border: Border.all(
                                          color: modeStyle.iconAccent
                                              .withValues(alpha: 0.72),
                                          width: 0.8,
                                        ),
                                      ),
                                      child: Text(
                                        deck.modeBadgeLabel,
                                        style: AppTypography.uiBold(
                                          size: 7.8,
                                          color: modeStyle.iconAccent,
                                        ).copyWith(height: 1.0),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.r),
                                Text(
                                  '${deck.cardCount}c · ${deck.format.label} · ${deck.archetype}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bubbleButton(
                                    size: 8.5,
                                    color: const Color(0xFFEAE4F8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected) ...[
                            SizedBox(width: 6.w),
                            Icon(
                              AppIcons.check,
                              size: 14.r,
                              color: const Color(0xFF33E8B2),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (onCreateDeckTap != null) ...[
            SizedBox(height: 7.r),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: onCreateDeckTap,
                child: Container(
                  height: 34.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB8328E),
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        AppIcons.add,
                        size: 13.r,
                        color: const Color(0xFFFFF9EE),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'CRIAR NOVO DECK',
                        style: AppTypography.bubbleButton(
                          size: 12,
                          color: const Color(0xFFFFF9EE),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutCubic,
        );
  }
}

/// Seletor de Elemento (`06 · Pop-ups — Bloco 5B`, grade de 2 colunas com
/// os 19 elementos do Magic King + botão `Limpar Filtros`).
class StarryElementFilterDialog extends StatelessWidget {
  final String? selectedElement;
  final ValueChanged<String?> onSelected;
  final List<StarryElementOption> elements;

  const StarryElementFilterDialog({
    super.key,
    required this.selectedElement,
    required this.onSelected,
    this.elements = StarryElementOption.allElements,
  });

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 244,
      maxHeight: 332,
      padding: EdgeInsets.all(10.r),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF524184A), Color(0xFA1B113B)],
      ),
      borderColor: Colors.white.withValues(alpha: 0.53),
      borderWidth: AppStroke.bubble,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                height: 34.r,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF160E2E),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.53),
                    width: AppStroke.bubble,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ELEMENTO (${elements.length})',
                      style: AppTypography.uiBold(
                        size: 11.5,
                        color: const Color(0xFFEAE4F8),
                      ),
                    ),
                    Icon(
                      AppIcons.chevronUp,
                      size: 14.r,
                      color: const Color(0xFFFFE169),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 8.r),
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: elements.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 6.r,
                crossAxisSpacing: 6.w,
                mainAxisExtent: 34.r,
              ),
              itemBuilder: (context, index) {
                final element = elements[index];
                final isSelected = selectedElement == element.name;

                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onSelected(element.name),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? element.dotColor.withValues(alpha: 0.27)
                            : const Color(0xFF1E143D),
                        borderRadius: AppRadius.sharpBorder,
                        border: Border.all(
                          color: isSelected
                              ? element.dotColor
                              : Colors.white.withValues(alpha: 0.20),
                          width: isSelected ? 1.6 : AppStroke.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          ElementMedallionBadge(
                            assetPath: element.assetPath,
                            size: 18,
                            showGlow: isSelected,
                            glowColor: element.dotColor.withValues(alpha: 0.65),
                            borderWidth: 1.0,
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              element.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: 10.5,
                                color: const Color(0xFFFFF9EE),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 8.r),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => onSelected(null),
              child: Container(
                height: 30.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF322361),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Text(
                  'Limpar Filtros',
                  style: AppTypography.uiBold(
                    size: 10.5,
                    color: const Color(0xFFD7CAF5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutCubic,
        );
  }
}

/// Helper genérico para abrir um seletor *Starry Glass* para qualquer lista de
/// opções (Idioma, Tamanho do Deck, Tempo por Turno, etc.).
Future<T?> showStarryOptionSelect<T>({
  required BuildContext context,
  required String title,
  required List<T> options,
  required T selectedValue,
  required String Function(T value) labelBuilder,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: const Color(0x99090514),
    builder: (dialogContext) {
      return StarryOptionSelectDialog<T>(
        title: title,
        options: options,
        selectedValue: selectedValue,
        labelBuilder: labelBuilder,
        onSelected: (value) => Navigator.of(dialogContext).pop(value),
      );
    },
  );
}

/// Modal genérico de dropdown *Starry Glass*.
class StarryOptionSelectDialog<T> extends StatelessWidget {
  final String title;
  final List<T> options;
  final T selectedValue;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onSelected;

  const StarryOptionSelectDialog({
    super.key,
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.labelBuilder,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 284,
      maxHeight: 300,
      padding: EdgeInsets.all(12.r),
      borderColor: const Color(0xFF66FFCC),
      borderWidth: AppStroke.bubble,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.sectionTitle(
                    size: 13.5,
                    color: const Color(0xFFEAE4F8),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              StarryCloseButton(onTap: () => Navigator.of(context).pop()),
            ],
          ),
          SizedBox(height: 10.r),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: options.length,
              separatorBuilder: (_, _) => SizedBox(height: 6.r),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option == selectedValue;

                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => onSelected(option),
                    child: Container(
                      height: 38.r,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0x3333E8B2)
                            : const Color(0xFF1E143D),
                        borderRadius: AppRadius.sharpBorder,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF66FFCC)
                              : Colors.white.withValues(alpha: 0.20),
                          width: isSelected ? 1.5 : AppStroke.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            labelBuilder(option),
                            style: AppTypography.uiBold(
                              size: 11.5,
                              color: const Color(0xFFFFF9EE),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              AppIcons.check,
                              size: 14.r,
                              color: const Color(0xFF33E8B2),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutCubic,
        );
  }
}
