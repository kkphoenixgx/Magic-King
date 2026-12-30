import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/components/sidebar_pause_divider.dart';
import 'package:magic_king/screens/shop/components/shop_category_button.dart';
import 'package:magic_king/screens/shop/components/shop_daily_offer_card.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Coluna esquerda da `Loja Real` (`Sidebar/ShopRail`): cabeçalho com botão
/// voltar, linha ondulada em nanquim, `Finder...`, categorias (`Skins`,
/// `Packs`, `Wardrobe`, `Dimas`), divisor `||` e `Oferta Diária · -30%`.
class ShopSidebarPartial extends StatefulWidget {
  final IShopService service;
  final VoidCallback onBack;

  const ShopSidebarPartial({
    super.key,
    required this.service,
    required this.onBack,
  });

  @override
  State<ShopSidebarPartial> createState() => _ShopSidebarPartialState();
}

class _ShopSidebarPartialState extends State<ShopSidebarPartial> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.service.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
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
          width: 166.w,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.r, 10.w, 10.r),
            child: ListenableBuilder(
              listenable: widget.service,
              builder: (context, _) {
                final service = widget.service;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //? Cabeçalho: Voltar + Coroa + Loja Real + linha ondulada nanquim
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                                        borderRadius:
                                            BorderRadius.circular(6.r),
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
                                cacheWidth: 64,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Loja Real',
                                    maxLines: 1,
                                    style: AppTypography.sectionTitle(
                                      size: 15,
                                      color: Colors.white,
                                    ).copyWith(letterSpacing: 0.2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 3.r),
                        const SketchyWaveLine(waves: 7),
                      ],
                    ),

                    //? Campo Finder...
                    Container(
                      height: 28.r,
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
                              cursorColor: const Color(0xFFDF9EFF),
                              style: AppTypography.uiBody(
                                size: 9.5,
                                color: Colors.white,
                              ).copyWith(height: 1.0),
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Finder...',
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

                    //? 4 categorias principais
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < ShopCategory.values.length; i++) ...[
                          ShopCategoryButton(
                            category: ShopCategory.values[i],
                            isSelected:
                                service.activeCategory == ShopCategory.values[i],
                            onTap: () =>
                                service.selectCategory(ShopCategory.values[i]),
                          ),
                          if (i < ShopCategory.values.length - 1)
                            SizedBox(height: 6.r),
                        ],
                      ],
                    ),

                    //? Divisor artesanal ||
                    const SidebarPauseDivider(),

                    //? Oferta Diária · -30%
                    ShopDailyOfferCard(
                      countdownLabel: service.dailyOfferCountdown,
                      onTap: service.claimDailyCoinBonus,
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
