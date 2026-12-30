import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Botão de categoria da barra lateral da `Loja Real` (`Skins`, `Packs`,
/// `Wardrobe`, `Dimas`) com destaque *Amethyst Bubble Glass* + contorno nanquim.
class ShopCategoryButton extends StatefulWidget {
  final ShopCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const ShopCategoryButton({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<ShopCategoryButton> createState() => _ShopCategoryButtonState();
}

class _ShopCategoryButtonState extends State<ShopCategoryButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          height: 38.r,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                height: 38.r,
                padding: EdgeInsets.symmetric(horizontal: 9.w),
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x52B84DFF), Color(0x386E1EA8)],
                        )
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _isHovered
                              ? const [Color(0xDD2E2052), Color(0xE6221740)]
                              : const [Color(0xCC24193D), Color(0xD91A122E)],
                        ),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: active
                        ? const Color(0xCCDF9EFF)
                        : Colors.white.withValues(
                            alpha: _isHovered ? 0.30 : 0.17,
                          ),
                    width: active ? AppStroke.bubble : AppStroke.hairline,
                  ),
                  boxShadow: active
                      ? const [
                          BoxShadow(
                            color: Color(0x44B84DFF),
                            blurRadius: 14,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.category.icon,
                      size: 14.r,
                      color: active ? Colors.white : widget.category.iconColor,
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: Text(
                        widget.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: active ? 13 : 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (active) ...[
                const Positioned.fill(
                  child: BubbleHighlightsOverlay(
                    strokeWidth: 1.3,
                    inset: 3.5,
                    cornerSpan: 7.5,
                    pillSize: Size(7.0, 4.0),
                  ),
                ),
                Positioned.fill(
                  child: SketchyBorderOverlay(
                    radius: 8.r,
                    strokeWidth: 2.1,
                    doubleStroke: false,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
