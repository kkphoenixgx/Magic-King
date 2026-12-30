import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Card compacto de progresso exibido sob a arte do modo (Campanha ou Elo).
class ModeProgressBanner extends StatelessWidget {
  final HomeProgressBannerData data;

  const ModeProgressBanner({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248.w,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.r),
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: data.borderColor,
          width: AppStroke.bubble,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 11.5,
                    color: const Color(0xFFEAE4F8),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                data.trailingLabel,
                style: AppTypography.stat(
                  size: 11,
                  color: const Color(0xFFFFF6E3),
                ),
              ),
            ],
          ),
          SizedBox(height: 5.r),
          Container(
            width: double.infinity,
            height: 10.r,
            padding: EdgeInsets.all(1.5.w),
            decoration: BoxDecoration(
              color: const Color(0xFF140C29),
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
                width: AppStroke.hairline,
              ),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: data.progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: data.fillGradient,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
