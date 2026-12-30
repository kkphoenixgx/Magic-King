import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/components/deck_archetype_slot.dart';
import 'package:magic_king/screens/deckComposer/components/deck_mini_card_slot.dart';
import 'package:magic_king/screens/deckComposer/components/deck_mode_selector_row.dart';
import 'package:magic_king/screens/deckComposer/components/sell_card_countdown_modal.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Coluna direita do Deck Composer (`Col3/VisualDeckDropZone`): seletor de
/// capacidade (`Bullet 12c`..`Custom 40c`), grade visual 6×N de mini-cartas,
/// slot orbital de `Arquetype` e botão `Vender carta`.
class DeckVisualDropZonePartial extends StatelessWidget {
  final IDeckComposerService service;
  final VoidCallback onOpenArchetypePicker;
  final VoidCallback onRequestSellSelectedCard;

  const DeckVisualDropZonePartial({
    super.key,
    required this.service,
    required this.onOpenArchetypePicker,
    required this.onRequestSellSelectedCard,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 236.w,
            padding: EdgeInsets.all(9.r),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xB8231747), Color(0xCC140E29)],
              ),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: const Color(0x44FFFFFF),
                width: 1.1,
              ),
            ),
            child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final count = service.activeDeckCount;
          final capacity = service.activeDeckCapacity;
          final deckCards = service.activeDeckCards;
          final isExact = count == capacity;
          final isOver = count > capacity;

          final rawSlots = math.max(24, math.max(capacity, deckCards.length));
          final totalSlots = ((rawSlots + 5) ~/ 6) * 6;

          return Column(
            children: [
              //? Header: Modo do Deck + contador 12/12
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Modo do Deck',
                    style: AppTypography.uiBold(
                      size: 9.5,
                      color: const Color(0xFFE8E2F7),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 18.r,
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isOver
                          ? const Color(0x44D93B58)
                          : (isExact
                              ? const Color(0x4014B88A)
                              : const Color(0x662E2059)),
                      borderRadius: BorderRadius.circular(5.r),
                      border: Border.all(
                        color: isOver
                            ? const Color(0xCCFF8599)
                            : (isExact
                                ? const Color(0xAA4DFFBE)
                                : const Color(0x55FFFFFF)),
                        width: AppStroke.hairline,
                      ),
                    ),
                    child: Text(
                      '$count/$capacity',
                      style: AppTypography.bubbleButton(
                        size: 9.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.r),

              //? Seletor de formato: Bullet / Rapid / Normal / Custom
              DeckModeSelectorRow(
                activeMode: service.activeMode,
                onSelectMode: service.selectDeckMode,
              ),
              SizedBox(height: 4.r),

              //? Seletor compacto de modo de jogo: Classic / Ranked / Custom / Story
              DeckGameModeSelectorRow(
                activeGameMode: service.activeDeckGameMode,
                onSelectGameMode: service.selectDeckGameMode,
              ),
              SizedBox(height: 5.r),

              //? Grade visual 6 colunas de miniaturas + DragTarget mágico (Regra A4 / B5)
              Expanded(
                child: DragTarget<DeckCatalogCard>(
                  onWillAcceptWithDetails: (details) =>
                      service.canAddCardToDeck(details.data.id).canAdd,
                  onAcceptWithDetails: (details) {
                    service.addCardToDeck(details.data.id);
                  },
                  builder: (context, candidateData, rejectedData) {
                    final validCandidate =
                        candidateData.whereType<DeckCatalogCard>().firstOrNull;
                    final rejectedCandidate =
                        rejectedData.whereType<DeckCatalogCard>().firstOrNull;
                    final hoveredCard = validCandidate ?? rejectedCandidate;
                    final validation = hoveredCard != null
                        ? service.canAddCardToDeck(hoveredCard.id)
                        : null;
                    final isHoveringCard = hoveredCard != null;
                    final canAcceptHover = validation?.canAdd ?? false;
                    final accentColor = canAcceptHover
                        ? const Color(0xFF33E8B2)
                        : const Color(0xFFFF4D79);
                    final bannerMessage = canAcceptHover
                        ? 'Solte para adicionar ao Deck'
                        : (validation?.reason ?? 'Não pode ser adicionada');

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.all(isHoveringCard ? 3.r : 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7.r),
                        gradient: isHoveringCard
                            ? LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: canAcceptHover
                                    ? const [
                                        Color(0x3333E8B2),
                                        Color(0x1A14B88A),
                                      ]
                                    : const [
                                        Color(0x38FF4D79),
                                        Color(0x1FB8143D),
                                      ],
                              )
                            : null,
                        border: isHoveringCard
                            ? Border.all(
                                color: accentColor,
                                width: 1.8,
                              )
                            : null,
                        boxShadow: isHoveringCard
                            ? [
                                BoxShadow(
                                  color: accentColor.withValues(alpha: 0.35),
                                  blurRadius: 14,
                                ),
                              ]
                            : null,
                      ),
                      child: Stack(
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final gapX = 5.w;
                              final gapY = 5.r;
                              final slotWidth =
                                  (constraints.maxWidth - (gapX * 5)) / 6;
                              final slotHeight =
                                  (constraints.maxHeight - (gapY * 3)) / 4;
                              final ratio = (slotWidth > 0 && slotHeight > 0)
                                  ? (slotWidth / slotHeight).clamp(0.45, 0.95)
                                  : 0.62;

                              return GridView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: totalSlots,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 6,
                                  crossAxisSpacing: gapX,
                                  mainAxisSpacing: gapY,
                                  childAspectRatio: ratio,
                                ),
                                itemBuilder: (context, index) {
                                  final card = index < deckCards.length
                                      ? deckCards[index]
                                      : null;
                                  return DeckMiniCardSlot(
                                    card: card,
                                    slotIndex: index,
                                    isOverLimit:
                                        index >= capacity && card != null,
                                    onRemove: card != null
                                        ? () => service.removeCardAtSlot(index)
                                        : null,
                                  );
                                },
                              );
                            },
                          ),
                          if (isHoveringCard)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Center(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 5.r,
                                    ),
                                    decoration: BoxDecoration(
                                      color: canAcceptHover
                                          ? const Color(0xE60B2E29)
                                          : const Color(0xEB3B0D1D),
                                      borderRadius: BorderRadius.circular(7.r),
                                      border: Border.all(
                                        color: accentColor,
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: accentColor.withValues(
                                            alpha: 0.42,
                                          ),
                                          blurRadius: 12,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          canAcceptHover
                                              ? AppIcons.sparkles
                                              : AppIcons.alertTriangle,
                                          size: 11.r,
                                          color: canAcceptHover
                                              ? const Color(0xFF4DFFBE)
                                              : const Color(0xFFFF85A1),
                                        ),
                                        SizedBox(width: 4.w),
                                        Flexible(
                                          child: Text(
                                            bannerMessage,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.uiBold(
                                              size: 8.5,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 4.r),

              //? Slot central da Carta Arquétipo com halo e anel orbital
              DeckArchetypeSlot(
                archetype: service.selectedArchetype,
                onTap: onOpenArchetypePicker,
              ),
              SizedBox(height: 4.r),

              //? Rodapé: botão Vender carta
              SizedBox(
                height: 32.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SellCardButton(
                      onTap: service.selectedCard != null
                          ? onRequestSellSelectedCard
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
          ),
          Positioned.fill(
            child: SketchyBorderOverlay(
              radius: 10.r,
              strokeWidth: 2.2,
            ),
          ),
        ],
      ),
    );
  }
}
