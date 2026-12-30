import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/components/shop_item_card.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';

/// Grade central 2×3 de itens da `Loja Real` com estado vazio elegante e faixa
/// efêmera de confirmação ao comprar/equipar.
class ShopCatalogGridPartial extends StatelessWidget {
  final IShopService service;

  const ShopCatalogGridPartial({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final items = service.filteredItems;
        final selectedId = service.selectedItem?.id;

        return Stack(
          children: [
            if (items.isEmpty)
              Center(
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
                    'Nenhum item encontrado para este filtro.',
                    textAlign: TextAlign.center,
                    style: AppTypography.uiBody(
                      size: 10.5,
                      color: const Color(0xFFD8D0EC),
                    ),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final gapX = 8.w;
                  final gapY = 8.r;
                  final tileW = (constraints.maxWidth - (gapX * 2)) / 3;
                  final tileH = (constraints.maxHeight - gapY) / 2;
                  final ratio = (tileW > 0 && tileH > 0)
                      ? (tileW / tileH).clamp(0.65, 1.35)
                      : 0.88;

                  return GridView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: gapX,
                      mainAxisSpacing: gapY,
                      childAspectRatio: ratio,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ShopItemCard(
                        item: item,
                        isSelected: item.id == selectedId,
                        formattedPrice: item.formattedRealPriceBrl ??
                            service.formatNumber(item.price),
                        onTap: () => service.selectItem(item.id),
                      );
                    },
                  );
                },
              ),

            //? Faixa efêmera de feedback (compra, equipamento ou saldo)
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
                          vertical: 3.5.r,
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
          ],
        );
      },
    );
  }
}
