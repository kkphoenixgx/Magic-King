import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';

/// Rodapé de barra de progresso / status resgatado dentro do card de conquista.
class AchievementProgressFooter extends StatelessWidget {
  final AchievementItem item;
  final bool isClaimed;

  const AchievementProgressFooter({
    super.key,
    required this.item,
    required this.isClaimed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isClaimed) ...[
                  Icon(
                    AppIcons.check,
                    size: 11.r,
                    color: const Color(0xFF33E8B2),
                  ),
                  SizedBox(width: 4.w),
                ],
                Text(
                  isClaimed ? 'Resgatado' : 'Progresso',
                  style: AppTypography.uiBold(
                    size: 9,
                    color: isClaimed
                        ? const Color(0xFF33E8B2)
                        : const Color(0xFFB8A6E8),
                  ),
                ),
              ],
            ),
            Text(
              item.progressText,
              style: AppTypography.bubbleButton(
                size: 9.5,
                color: const Color(0xFF33E8B2),
              ),
            ),
          ],
        ),
        SizedBox(height: 3.r),
        Container(
          width: double.infinity,
          height: 9.r,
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
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: item.progressRatio),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return FractionallySizedBox(
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF33E8B2),
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
