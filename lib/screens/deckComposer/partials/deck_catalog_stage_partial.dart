import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/components/catalog_card_tile.dart';
import 'package:magic_king/screens/deckComposer/components/deck_drop_up_bar.dart';
import 'package:magic_king/screens/deckComposer/components/deck_drop_up_overlays.dart';
import 'package:magic_king/screens/deckComposer/components/deck_stat_input_row.dart';
import 'package:magic_king/screens/deckComposer/components/magic_book_page_turner.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/popUps/cardZoom/card_zoom_modal.dart';

/// Coluna central do Deck Composer (`Col2/CatalogColumn`): barra superior de
/// `Dano`, `Vida` e `reaction`, grade 2×4 de cartas do catálogo, popovers
/// Drop-Up e barra inferior `CARD TYPE | Elemento | EDITION`.
class DeckCatalogStagePartial extends StatefulWidget {
  final IDeckComposerService service;

  const DeckCatalogStagePartial({
    super.key,
    required this.service,
  });

  @override
  State<DeckCatalogStagePartial> createState() =>
      _DeckCatalogStagePartialState();
}

class _DeckCatalogStagePartialState extends State<DeckCatalogStagePartial> {
  late final TextEditingController _damageController;
  late final TextEditingController _lifeController;

  @override
  void initState() {
    super.initState();
    _damageController = TextEditingController(
      text: widget.service.damageFilter,
    );
    _lifeController = TextEditingController(text: widget.service.lifeFilter);
    widget.service.addListener(_syncFilters);
  }

  @override
  void didUpdateWidget(covariant DeckCatalogStagePartial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_syncFilters);
      widget.service.addListener(_syncFilters);
      _syncFilters();
    }
  }

  void _syncFilters() {
    if (_damageController.text != widget.service.damageFilter) {
      _damageController.text = widget.service.damageFilter;
    }
    if (_lifeController.text != widget.service.lifeFilter) {
      _lifeController.text = widget.service.lifeFilter;
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_syncFilters);
    _damageController.dispose();
    _lifeController.dispose();
    super.dispose();
  }

  void _openCardZoom(DeckCatalogCard card) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xA6090514),
      builder: (_) => CardZoomModal(card: card.toZoomData()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final service = widget.service;
        final pageCards = service.currentPageCards;

        return Column(
          children: [
            //? Barra superior: Dano, Vida e toggle reaction
            Container(
              height: 36.r,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xD92E2059), Color(0xE61D143B)],
                ),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: const Color(0x38FFFFFF),
                  width: 1.1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DeckStatInputRow(
                          label: 'Dano:',
                          labelColor: const Color(0xFFFF8FA0),
                          hintText: '2d6',
                          controller: _damageController,
                          onChanged: service.updateDamageFilter,
                          inputWidth: 56,
                          height: 24,
                          labelFontSize: 10,
                          spaceBetween: false,
                        ),
                        SizedBox(width: 10.w),
                        DeckStatInputRow(
                          label: 'Vida:',
                          labelColor: const Color(0xFF33E8B2),
                          hintText: 'PV / dado',
                          controller: _lifeController,
                          onChanged: service.updateLifeFilter,
                          inputWidth: 76,
                          height: 24,
                          labelFontSize: 10,
                          spaceBetween: false,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  _ReactionToggleChip(
                    isActive: service.reactionOnly,
                    onTap: service.toggleReactionOnly,
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.r),

            //? Grimório paginado 2×4 (sem scroll vertical) + camada de Drop-Ups
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  MagicBookPageTurner(
                    currentPage: service.currentPage,
                    totalPages: service.totalPages,
                    pageTurnDirection: service.pageTurnDirection,
                    onPreviousPage:
                        service.canGoPreviousPage ? service.previousPage : null,
                    onNextPage:
                        service.canGoNextPage ? service.nextPage : null,
                    child: pageCards.isEmpty
                        ? Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.r,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xCC1B1238),
                                borderRadius: BorderRadius.circular(9.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Text(
                                'Nenhuma carta encontrada com os filtros atuais.',
                                textAlign: TextAlign.center,
                                style: AppTypography.uiBody(
                                  size: 10.5,
                                  color: const Color(0xFFD8D0EC),
                                ),
                              ),
                            ),
                          )
                        : _FixedGrimoireGrid(
                            cards: pageCards,
                            selectedCardId: service.selectedCard?.id,
                            copiesInDeckFor: service.copiesInActiveDeck,
                            onInspectCard: _openCardZoom,
                            onSelectCard: service.selectCatalogCard,
                          ),
                  ),

                  //? Feedback efêmero no topo do catálogo (regras 1VB, salvo, venda)
                  if (service.lastFeedback != null)
                    Positioned(
                      top: 2.r,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Container(
                              key: ValueKey(service.lastFeedback!.sequence),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 3.r,
                              ),
                              decoration: BoxDecoration(
                                color: service.lastFeedback!.isError
                                    ? const Color(0xE6471429)
                                    : const Color(0xE6103B36),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: service.lastFeedback!.isError
                                      ? const Color(0xCCFF8599)
                                      : const Color(0xCC4DFFBE),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Text(
                                service.lastFeedback!.message,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.uiBold(
                                  size: 9,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  //? Overlay Drop-Up ancorado acima da barra inferior
                  if (service.openDropUp != null) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: service.closeDropUp,
                        child: const SizedBox.expand(),
                      ),
                    ),
                    Positioned(
                      bottom: 4.r,
                      left: 0,
                      right: 0,
                      child: Align(
                        alignment: switch (service.openDropUp!) {
                          DeckDropUpKind.cardType => Alignment.bottomLeft,
                          DeckDropUpKind.element => Alignment.bottomCenter,
                          DeckDropUpKind.edition => Alignment.bottomRight,
                        },
                        child: switch (service.openDropUp!) {
                          DeckDropUpKind.cardType => CardTypeDropUpPanel(
                              selectedType: service.selectedCardType,
                              onSelectType: service.selectCardType,
                            ),
                          DeckDropUpKind.element => ElementDropUpPanel(
                              selectedElement: service.selectedElement,
                              onSelectElement: service.selectElement,
                            ),
                          DeckDropUpKind.edition => EditionDropUpPanel(
                              isLoading: service.isLoadingEditions,
                              editions: service.availableEditions,
                              selectedEdition: service.selectedEdition,
                              onSelectEdition: service.selectEdition,
                            ),
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 7.r),

            //? Barra Drop-Up inferior: CARD TYPE | Elemento | EDITION
            DeckDropUpBar(
              openDropUp: service.openDropUp,
              selectedCardType: service.selectedCardType,
              selectedElement: service.selectedElement,
              selectedEdition: service.selectedEdition,
              onToggleDropUp: service.toggleDropUp,
            ),
          ],
        );
      },
    );
  }
}

/// Grade fixa de 2 linhas × 4 colunas (8 cartas por página, sem scroll vertical)
/// mantendo o alinhamento uniforme mesmo em páginas parcialmente preenchidas.
class _FixedGrimoireGrid extends StatelessWidget {
  final List<DeckCatalogCard> cards;
  final String? selectedCardId;
  final int Function(String cardId) copiesInDeckFor;
  final ValueChanged<DeckCatalogCard> onInspectCard;
  final ValueChanged<String> onSelectCard;

  const _FixedGrimoireGrid({
    required this.cards,
    required this.selectedCardId,
    required this.copiesInDeckFor,
    required this.onInspectCard,
    required this.onSelectCard,
  });

  @override
  Widget build(BuildContext context) {
    final spacingX = 7.w;
    final spacingY = 6.r;

    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 4; col++) ...[
                  Expanded(
                    child: _buildSlot(row * 4 + col),
                  ),
                  if (col < 3) SizedBox(width: spacingX),
                ],
              ],
            ),
          ),
          if (row == 0) SizedBox(height: spacingY),
        ],
      ],
    );
  }

  Widget _buildSlot(int index) {
    if (index >= cards.length) {
      return const SizedBox.shrink();
    }
    final card = cards[index];
    return CatalogCardTile(
      card: card,
      isSelected: selectedCardId == card.id,
      copiesInDeck: copiesInDeckFor(card.id),
      onTap: () => onInspectCard(card),
      onSelect: () => onSelectCard(card.id),
    );
  }
}

class _ReactionToggleChip extends StatefulWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _ReactionToggleChip({
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_ReactionToggleChip> createState() => _ReactionToggleChipState();
}

class _ReactionToggleChipState extends State<_ReactionToggleChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isActive;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 25.r,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: active
                ? null
                : Color(_isHovered ? 0xCC251A48 : 0xB3120B24),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x522994F2), Color(0x3812448C)],
                  )
                : null,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: active
                  ? const Color(0xCC7DD4FF)
                  : Colors.white.withValues(alpha: _isHovered ? 0.36 : 0.24),
              width: 1.1,
            ),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x442994F2),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 6.r,
                height: 6.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? const Color(0xFF7DD4FF)
                      : const Color(0x887DD4FF),
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                'reaction',
                style: AppTypography.bubbleButton(
                  size: 10.5,
                  color: active ? Colors.white : const Color(0xFFD8D0EC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
