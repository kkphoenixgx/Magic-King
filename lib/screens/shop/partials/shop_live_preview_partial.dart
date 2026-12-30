import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/components/shop_live_preview_stage.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Painel direito de Preview ao Vivo da `Loja Real` (`Shop/LivePreviewPanel`):
/// chip de raridade, botão `Girar`, palco animado 3D com auras de nanquim,
/// título/descrição, caixa de preço e botão Bubble Magenta `COMPRAR` / `EQUIPAR`.
class ShopLivePreviewPartial extends StatelessWidget {
  final IShopService service;
  final ValueChanged<ShopItem>? onRequestRealMoneyCheckout;

  const ShopLivePreviewPartial({
    super.key,
    required this.service,
    this.onRequestRealMoneyCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final item = service.selectedItem;
        if (item == null) {
          return SizedBox(width: 248.w);
        }

        final isRealMoney = item.isRealMoneyPack;
        final isConversion = item.isCoinConversionPack;

        final ctaLabel = isRealMoney
            ? 'COMPRAR'
            : (isConversion
                ? 'CONVERTER'
                : (item.isEquipped
                    ? 'EQUIPADO'
                    : (item.isOwned ? 'EQUIPAR' : 'COMPRAR')));
        final ctaIcon = isRealMoney
            ? AppIcons.creditCard
            : (isConversion
                ? AppIcons.coins
                : (item.isEquipped
                    ? AppIcons.check
                    : (item.isOwned ? AppIcons.sparkles : AppIcons.shop)));
        final badgeText = isConversion ? 'Dimas → Moedas' : item.rarityLabel;
        final VoidCallback? ctaAction = item.isEquipped
            ? null
            : (isRealMoney
                ? () => onRequestRealMoneyCheckout?.call(item)
                : service.purchaseOrEquipSelected);

        return SizedBox(
          width: 248.w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 248.w,
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.55, 1.0],
                    colors: [
                      Color(0x8524144D),
                      Color(0x941A0D38),
                      Color(0xBD140A2E),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: const Color(0x52D6B8FF),
                    width: 1.1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //? Cabeçalho: Chip ÉPICO · VERSO + botão Girar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            height: 20.r,
                            padding: EdgeInsets.symmetric(horizontal: 7.w),
                            decoration: BoxDecoration(
                              color: item.accentColor.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(5.r),
                              border: Border.all(
                                color: item.accentColor.withValues(alpha: 0.80),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.sparkles,
                                  size: 10.r,
                                  color: const Color(0xFF66FFCC),
                                ),
                                SizedBox(width: 4.w),
                                Flexible(
                                  child: Text(
                                    badgeText,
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
                        SizedBox(width: 6.w),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: service.togglePreviewRotation,
                            child: Container(
                              height: 20.r,
                              padding: EdgeInsets.symmetric(horizontal: 7.w),
                              decoration: BoxDecoration(
                                color: const Color(0xB3120B24),
                                borderRadius: BorderRadius.circular(5.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIcons.rotateCw,
                                    size: 9.r,
                                    color: const Color(0xFFDF9EFF),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'Girar',
                                    style: AppTypography.uiBold(
                                      size: 8,
                                      color: const Color(0xFFD8D0EC),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.r),

                    //? Palco animado central com Preview 3D + Auras nanquim
                    Expanded(
                      child: ShopLivePreviewStage(
                        item: item,
                        isRotated: service.isPreviewRotated,
                      ),
                    ),
                    SizedBox(height: 4.r),

                    //? Título + descrição do item
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sectionTitle(
                            size: 16,
                            color: Colors.white,
                          ).copyWith(letterSpacing: 0.3),
                        ),
                        SizedBox(height: 2.r),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBody(
                            size: 9.5,
                            color: const Color(0xFFD8D0EC),
                          ).copyWith(height: 1.32),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.r),

                    //? Rodapé: Preço + CTA Bubble Magenta COMPRAR / CONVERTER
                    SizedBox(
                      height: 40.r,
                      child: Row(
                        children: [
                          Container(
                            width: isRealMoney ? 78.w : 68.w,
                            height: 40.r,
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            decoration: BoxDecoration(
                              color: const Color(0xCC120B24),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: isRealMoney
                                    ? const Color(0x8833E8B2)
                                    : (item.currency == ShopCurrency.dimas
                                        ? const Color(0x8854C2FF)
                                        : const Color(0x88FFE169)),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (!isRealMoney) ...[
                                  Image.asset(
                                    item.currency == ShopCurrency.dimas
                                        ? 'assets/images/diamond-icon.png'
                                        : 'assets/images/coin-icon.png',
                                    width: 15.r,
                                    height: 13.r,
                                    cacheWidth: 64,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 4.w),
                                ],
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isRealMoney
                                          ? (item.formattedRealPriceBrl ?? '')
                                          : (item.isOwned && item.price == 0
                                              ? '—'
                                              : service.formatNumber(
                                                  item.price,
                                                )),
                                      style: AppTypography.bubbleButton(
                                        size: 13,
                                        color: isRealMoney
                                            ? const Color(0xFF66FFCC)
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 7.w),
                          Expanded(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SizedBox.expand(
                                  child: StarryBubbleButton(
                                    label: ctaLabel,
                                    icon: ctaIcon,
                                    height: 40,
                                    fontSize: 14,
                                    onTap: ctaAction,
                                  ),
                                ),
                                const Positioned.fill(
                                  child: SketchyImpactTicksOverlay(
                                    strokeWidth: 2.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
      },
    );
  }
}
