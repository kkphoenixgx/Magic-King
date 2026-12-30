import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Faixa/badge identificando o modo ativo no palco central da Home.
class ModeRibbonBadge extends StatelessWidget {
  final String text;
  final IconData icon;
  final AppModeStyle style;

  const ModeRibbonBadge({
    super.key,
    required this.text,
    required this.icon,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.r),
      decoration: BoxDecoration(
        color: style.ribbonFill,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(
          color: style.ribbonBorder,
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.w, color: Colors.white),
          SizedBox(width: 6.w),
          Text(
            text,
            style: AppTypography.uiBold(
              size: 10.5,
              color: Colors.white,
            ).copyWith(letterSpacing: 0.6),
          ),
        ],
      ),
    );
  }
}
