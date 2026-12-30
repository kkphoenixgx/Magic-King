import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/components/deck_rank_filter_chips.dart';
import 'package:magic_king/screens/deckComposer/components/deck_stat_input_row.dart';
import 'package:magic_king/screens/deckComposer/components/saved_deck_list_tile.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Coluna esquerda do Deck Composer (`Sidebar/DeckRail`): cabeçalho com voltar,
/// busca textual, filtros de raridade e atributos (`M`, `T`, `W`), lista
/// `Meus decks` e rodapé de renomear + salvar.
class DeckFinderSidebarPartial extends StatefulWidget {
  final IDeckComposerService service;
  final VoidCallback onBack;

  const DeckFinderSidebarPartial({
    super.key,
    required this.service,
    required this.onBack,
  });

  @override
  State<DeckFinderSidebarPartial> createState() =>
      _DeckFinderSidebarPartialState();
}

class _DeckFinderSidebarPartialState extends State<DeckFinderSidebarPartial> {
  late final TextEditingController _searchController;
  late final TextEditingController _manaController;
  late final TextEditingController _tempoController;
  late final TextEditingController _waitController;
  late final TextEditingController _deckNameController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.service.searchQuery);
    _manaController = TextEditingController(text: widget.service.manaFilter);
    _tempoController = TextEditingController(text: widget.service.tempoFilter);
    _waitController = TextEditingController(text: widget.service.waitFilter);
    _deckNameController = TextEditingController(
      text: widget.service.deckNameDraft,
    );
    widget.service.addListener(_syncControllers);
  }

  @override
  void didUpdateWidget(covariant DeckFinderSidebarPartial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_syncControllers);
      widget.service.addListener(_syncControllers);
      _syncControllers();
    }
  }

  void _syncControllers() {
    _syncControllerText(_searchController, widget.service.searchQuery);
    _syncControllerText(_manaController, widget.service.manaFilter);
    _syncControllerText(_tempoController, widget.service.tempoFilter);
    _syncControllerText(_waitController, widget.service.waitFilter);
    _syncControllerText(_deckNameController, widget.service.deckNameDraft);
  }

  void _syncControllerText(TextEditingController controller, String target) {
    if (controller.text == target) return;
    controller.value = TextEditingValue(
      text: target,
      selection: TextSelection.collapsed(offset: target.length),
    );
  }

  @override
  void dispose() {
    widget.service.removeListener(_syncControllers);
    _searchController.dispose();
    _manaController.dispose();
    _tempoController.dispose();
    _waitController.dispose();
    _deckNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xD4231747), Color(0xE3191036)],
        ),
        border: Border(
          right: BorderSide(
            color: Color(0x33FFFFFF),
            width: AppStroke.bubble,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 194.w,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.r, 11.w, 10.r),
            child: ListenableBuilder(
              listenable: widget.service,
              builder: (context, _) {
                final service = widget.service;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //? Header: Voltar + Coroa + Deck Composer
                    Container(
                      height: 28.r,
                      padding: EdgeInsets.only(bottom: 4.r),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0x22FFFFFF),
                            width: AppStroke.hairline,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Tooltip(
                            message: 'Voltar',
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: widget.onBack,
                                child: Container(
                                  width: 24.r,
                                  height: 24.r,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xB32E2059),
                                    borderRadius: BorderRadius.circular(6.r),
                                    border: Border.all(
                                      color: const Color(0x55FFFFFF),
                                      width: AppStroke.hairline,
                                    ),
                                  ),
                                  child: Icon(
                                    AppIcons.arrowLeft,
                                    size: 13.r,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Image.asset(
                            'assets/images/magic_king_logo.png',
                            width: 18.r,
                            height: 18.r,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(width: 5.w),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Deck Composer',
                                maxLines: 1,
                                style: AppTypography.sectionTitle(
                                  size: 13.5,
                                  color: Colors.white,
                                ).copyWith(letterSpacing: 0.2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 3.r),
                    const SketchyWaveLine(waves: 8),
                    SizedBox(height: 4.r),

                    //? Barra de busca de cartas
                    Container(
                      height: 26.r,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: const Color(0xB3120B24),
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: const Color(0x38FFFFFF),
                          width: AppStroke.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: service.updateSearchQuery,
                              maxLines: 1,
                              cursorColor: const Color(0xFF33E8B2),
                              style: AppTypography.uiBody(
                                size: 9.5,
                                color: Colors.white,
                              ).copyWith(height: 1.0),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Buscar carta...',
                                hintStyle: AppTypography.uiBody(
                                  size: 9.5,
                                  color: const Color(0xFFA698CC),
                                ).copyWith(height: 1.0),
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            AppIcons.search,
                            size: 12.r,
                            color: const Color(0xFFD8D0EC),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6.r),

                    //? Filtro de Rank em 2 linhas
                    DeckRankFilterChips(
                      selectedRank: service.selectedRank,
                      onToggleRank: service.toggleRank,
                    ),
                    SizedBox(height: 6.r),

                    //? Filtros numéricos Mana / Tempo / Wait
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 4.r),
                      decoration: const BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(
                            color: Color(0x1EFFFFFF),
                            width: AppStroke.hairline,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DeckStatInputRow(
                            label: 'Mana (M):',
                            labelColor: const Color(0xFF54C2FF),
                            hintText: '1 - 5',
                            controller: _manaController,
                            onChanged: service.updateManaFilter,
                          ),
                          SizedBox(height: 4.r),
                          DeckStatInputRow(
                            label: 'Tempo (T):',
                            labelColor: const Color(0xFF33E8B2),
                            hintText: '2',
                            controller: _tempoController,
                            onChanged: service.updateTempoFilter,
                          ),
                          SizedBox(height: 4.r),
                          DeckStatInputRow(
                            label: 'Wait (W):',
                            labelColor: const Color(0xFFDF9EFF),
                            hintText: '1',
                            controller: _waitController,
                            onChanged: service.updateWaitFilter,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6.r),

                    //? Lista Meus decks
                    Text(
                      'Meus decks',
                      style: AppTypography.uiBold(
                        size: 9.5,
                        color: const Color(0xFFD8D0EC),
                      ),
                    ),
                    SizedBox(height: 5.r),
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: service.savedDecks.length,
                        separatorBuilder: (_, _) => SizedBox(height: 5.r),
                        itemBuilder: (context, index) {
                          final deck = service.savedDecks[index];
                          return SavedDeckListTile(
                            deck: deck,
                            isSelected: deck.id == service.activeDeck.id,
                            onTap: () => service.selectSavedDeck(deck.id),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 6.r),

                    //? Rodapé: Nome do deck + botão save Bubble Magenta
                    SizedBox(
                      height: 30.r,
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 30.r,
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.symmetric(horizontal: 7.w),
                              decoration: BoxDecoration(
                                color: const Color(0xCC120B24),
                                borderRadius: BorderRadius.circular(7.r),
                                border: Border.all(
                                  color: const Color(0x44FFFFFF),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: TextField(
                                controller: _deckNameController,
                                onChanged: service.updateDeckNameDraft,
                                onSubmitted: (_) => service.saveCurrentDeck(),
                                maxLines: 1,
                                cursorColor: const Color(0xFF4DFFBE),
                                style: AppTypography.uiBody(
                                  size: 9.5,
                                  color: Colors.white,
                                ).copyWith(height: 1.0),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: 'Nome do deck',
                                  hintStyle: AppTypography.uiBody(
                                    size: 9.5,
                                    color: const Color(0xFFA698CC),
                                  ).copyWith(height: 1.0),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              StarryBubbleButton(
                                label: 'save',
                                width: 56,
                                height: 30,
                                fontSize: 11.5,
                                padding: EdgeInsets.symmetric(horizontal: 6.w),
                                onTap: service.saveCurrentDeck,
                              ),
                              const Positioned.fill(
                                child: SketchyImpactTicksOverlay(
                                  strokeWidth: 2.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
