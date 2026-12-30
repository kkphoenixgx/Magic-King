import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Cartão individual de item na grade 2×3 da `Loja Real`.
///
/// Quando selecionado, assume acabamento *Jade Glass* luminoso, emblema de
/// olho (`Vendo`) e borda dupla desenhada à mão (`SketchyBorderOverlay`).
class ShopItemCard extends StatefulWidget {
  final ShopItem item;
  final bool isSelected;
  final String formattedPrice;
  final VoidCallback onTap;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.formattedPrice,
    required this.onTap,
  });

  @override
  State<ShopItemCard> createState() => _ShopItemCardState();
}

class _ShopItemCardState extends State<ShopItemCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.isSelected) {
      _floatController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ShopItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !_floatController.isAnimating) {
      _floatController.repeat(reverse: true);
    } else if (!widget.isSelected && _floatController.isAnimating) {
      _floatController.stop();
      _floatController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected;
    final item = widget.item;

    final statusLabel = active
        ? 'Vendo'
        : (item.isEquipped
            ? 'Equipado'
            : (item.isOwned ? 'Na coleção' : 'Ver >'));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered ? 1.025 : 1.0),
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutBack,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.62, 1.0],
                          colors: [
                            Color(0x85149E7A),
                            Color(0x9E17474D),
                            Color(0xC2140F33),
                          ],
                        )
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _isHovered
                              ? const [Color(0xB8291952), Color(0xCC1A0E3A)]
                              : const [Color(0x9E1F1240), Color(0xB8140A2E)],
                        ),
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(
                    color: active
                        ? const Color(0xE64DFFBE)
                        : const Color(0x33E0CCFF),
                    width: active ? 1.4 : AppStroke.hairline,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: active
                          ? const Color(0x4424E5B2)
                          : const Color(0x44000000),
                      blurRadius: active ? 16 : 12,
                      offset: active ? Offset.zero : const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //? Cabeçalho: Tag + medalhões de elementos + selo de visualização
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            height: 16.r,
                            padding: EdgeInsets.symmetric(horizontal: 5.w),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xB3120B24),
                              borderRadius: BorderRadius.circular(4.r),
                              border: Border.all(
                                color: item.accentColor.withValues(alpha: 0.60),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Text(
                              item.tag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: 7.5,
                                color: item.accentColor,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.elementAssetPaths.isNotEmpty)
                              ElementMedallionRow(
                                assetPaths: item.elementAssetPaths,
                                size: 14.5,
                                gap: 2.5,
                                showGlow: active,
                                glowColor:
                                    item.accentColor.withValues(alpha: 0.55),
                              ),
                            if (active) ...[
                              SizedBox(width: 4.w),
                              Container(
                                width: 16.r,
                                height: 16.r,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF24E5B2),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Icon(
                                  AppIcons.eye,
                                  size: 10.r,
                                  color: const Color(0xFF120B24),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),

                    //? Arte central do item (levita suavemente quando selecionado)
                    Expanded(
                      child: Center(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _floatController,
                            builder: (context, child) {
                              final dy = active
                                  ? math.sin(_floatController.value * math.pi) *
                                      -2.6
                                  : 0.0;
                              return Transform.translate(
                                offset: Offset(0, dy),
                                child: child,
                              );
                            },
                            child: _ShopItemThumbnail(item: item),
                          ),
                        ),
                      ),
                    ),

                    //? Rodapé: Nome + Preço + status
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBold(
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2.r),
                        SizedBox(
                          height: 18.r,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!item.isRealMoneyPack) ...[
                                      Image.asset(
                                        item.currency == ShopCurrency.dimas
                                            ? 'assets/images/diamond-icon.png'
                                            : 'assets/images/coin-icon.png',
                                        width: 13.r,
                                        height: 13.r,
                                        cacheWidth: 64,
                                        fit: BoxFit.contain,
                                      ),
                                      SizedBox(width: 4.w),
                                    ],
                                    Flexible(
                                      child: Text(
                                        item.isOwned && item.price == 0
                                            ? 'Grátis'
                                            : widget.formattedPrice,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bubbleButton(
                                          size: 11,
                                          color: item.isRealMoneyPack
                                              ? const Color(0xFF66FFCC)
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                statusLabel,
                                style: AppTypography.uiBold(
                                  size: 8,
                                  color: active
                                      ? const Color(0xFF66FFCC)
                                      : const Color(0xFFA698CC),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (active)
                Positioned.fill(
                  child: SketchyBorderOverlay(
                    radius: 9.r,
                    strokeWidth: 2.2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopItemThumbnail extends StatelessWidget {
  final ShopItem item;

  const _ShopItemThumbnail({required this.item});

  @override
  Widget build(BuildContext context) {
    return switch (item.visualKind) {
      ShopItemVisualKind.cardBack => Container(
          width: 44.w,
          height: 62.r,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: const Color(0xCCFFFFFF),
              width: AppStroke.hairline,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: Image.asset(
              item.assetPath ?? 'assets/images/welcome_card.png',
              cacheWidth: 160,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ShopItemVisualKind.assetImage => Image.asset(
          item.assetPath ?? 'assets/images/magic_king_logo.png',
          width: 56.r,
          height: 56.r,
          cacheWidth: 160,
          fit: BoxFit.contain,
        ),
      ShopItemVisualKind.iconBox => Container(
          width: 50.r,
          height: 50.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x88120B24),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: item.accentColor.withValues(alpha: 0.42),
              width: AppStroke.hairline,
            ),
          ),
          child: Icon(
            item.icon ?? AppIcons.sparkles,
            size: 24.r,
            color: item.accentColor,
          ),
        ),
    };
  }
}
