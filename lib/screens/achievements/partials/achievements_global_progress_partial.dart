import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Partial do indicador global de progresso no topo da tela de Conquistas.
class AchievementsGlobalProgressPartial extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final double progress;

  const AchievementsGlobalProgressPartial({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF241947),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$completedCount / $totalCount Concluídas',
            style: AppTypography.stat(
              size: 11,
              color: const Color(0xFFFFF9EE),
            ),
          ),
          SizedBox(width: 10.w),
          Container(
            width: 110.w,
            height: 10.r,
            padding: EdgeInsets.all(1.5.r),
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
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.progressGradient,
                    borderRadius: BorderRadius.circular(3.r),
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
