import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Cabeçalho da marca na barra lateral da Home (Coroa + Magic King).
class SidebarBrandHeader extends StatelessWidget {
  const SidebarBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 6.r),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF39286B), width: 2.0),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.sharpBorder,
            child: Image.asset(
              'assets/images/magic_king_logo.png',
              width: 30.w,
              height: 30.w,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'MAGIC KING',
                    style: AppTypography.brandLogo(
                      size: 11.5,
                      color: const Color(0xFFEAE4F8),
                    ).copyWith(letterSpacing: 0.5),
                  ),
                ),
                Text(
                  'Reino do Tempo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 8.5,
                    color: const Color(0xFFB8A6E8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
