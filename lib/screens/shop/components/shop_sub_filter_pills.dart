import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';

/// Linha de sub-filtros da vitrine (`Todas`, `Versos`, `Cartas`, `Ondas`, `Efeitos`).
class ShopSubFilterPills extends StatelessWidget {
  final ShopSubFilter activeFilter;
  final ValueChanged<ShopSubFilter> onSelectFilter;

  const ShopSubFilterPills({
    super.key,
    required this.activeFilter,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < ShopSubFilter.values.length; i++) ...[
          _SubFilterChip(
            filter: ShopSubFilter.values[i],
            isSelected: activeFilter == ShopSubFilter.values[i],
            onTap: () => onSelectFilter(ShopSubFilter.values[i]),
          ),
          if (i < ShopSubFilter.values.length - 1) SizedBox(width: 6.w),
        ],
      ],
    );
  }
}

class _SubFilterChip extends StatefulWidget {
  final ShopSubFilter filter;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubFilterChip({
    required this.filter,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SubFilterChip> createState() => _SubFilterChipState();
}

class _SubFilterChipState extends State<_SubFilterChip> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 28.r,
          padding: EdgeInsets.symmetric(horizontal: 11.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? null
                : Color(_isHovered ? 0xCC312357 : 0xB324193D),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: active
                  ? const Color(0xDDFFFFFF)
                  : Colors.white.withValues(alpha: _isHovered ? 0.30 : 0.17),
              width: active ? 1.1 : AppStroke.hairline,
            ),
          ),
          child: Text(
            widget.filter.label,
            style: AppTypography.uiBold(
              size: 10,
              color: active ? Colors.white : const Color(0xFFC7C0DA),
            ),
          ),
        ),
      ),
    );
  }
}
