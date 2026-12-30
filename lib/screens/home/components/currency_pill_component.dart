import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Componente de pílula de moeda (Diamantes ou Moedas) com botão rápido `+`.
class CurrencyPillComponent extends StatelessWidget {
  final String assetPath;
  final double iconWidth;
  final double iconHeight;
  final String value;
  final Color plusBackground;
  final Color plusIconColor;
  final Color plusBorderColor;
  final VoidCallback onTap;

  const CurrencyPillComponent({
    super.key,
    required this.assetPath,
    required this.iconWidth,
    required this.iconHeight,
    required this.value,
    required this.plusBackground,
    required this.plusIconColor,
    required this.plusBorderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36.r,
          padding: EdgeInsets.only(left: 10.w, right: 5.w),
          decoration: BoxDecoration(
            color: const Color(0xF2241947),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                assetPath,
                width: iconWidth,
                height: iconHeight,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 6.w),
              Text(
                value,
                style: AppTypography.stat(
                  size: 13.5,
                  color: const Color(0xFFFFF9EE),
                ),
              ),
              SizedBox(width: 6.w),
              Container(
                width: 21.w,
                height: 21.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: plusBackground,
                  border: Border.all(
                    color: plusBorderColor,
                    width: AppStroke.hairline,
                  ),
                ),
                child: Icon(
                  AppIcons.add,
                  size: 11.w,
                  color: plusIconColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
