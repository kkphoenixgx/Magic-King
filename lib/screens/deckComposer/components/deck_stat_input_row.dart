import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Campo compacto de filtro numérico/textual usado na barra lateral (`Mana`,
/// `Tempo`, `Wait`) e na barra superior (`Dano`, `Vida`).
class DeckStatInputRow extends StatelessWidget {
  final String label;
  final Color labelColor;
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final double inputWidth;
  final double height;
  final double labelFontSize;
  final bool spaceBetween;

  const DeckStatInputRow({
    super.key,
    required this.label,
    required this.labelColor,
    required this.hintText,
    required this.controller,
    required this.onChanged,
    this.inputWidth = 92,
    this.height = 20,
    this.labelFontSize = 9,
    this.spaceBetween = true,
  });

  @override
  Widget build(BuildContext context) {
    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.uiBold(
        size: labelFontSize,
        color: labelColor,
      ),
    );

    return SizedBox(
      height: height.r,
      child: Row(
        mainAxisSize: spaceBetween ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: spaceBetween
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          if (spaceBetween) Flexible(child: labelWidget) else labelWidget,
          SizedBox(width: 5.w),
          Container(
            width: inputWidth.w,
            height: height.r,
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            decoration: BoxDecoration(
              color: const Color(0xB3120B24),
              borderRadius: BorderRadius.circular(4.5.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: AppStroke.hairline,
              ),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              maxLines: 1,
              cursorColor: labelColor,
              style: AppTypography.uiBody(
                size: 9,
                color: Colors.white,
              ).copyWith(height: 1.0),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: hintText,
                hintStyle: AppTypography.uiBody(
                  size: 8.8,
                  color: const Color(0xFFA698CC),
                ).copyWith(height: 1.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
