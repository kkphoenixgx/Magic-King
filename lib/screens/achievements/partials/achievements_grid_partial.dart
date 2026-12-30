import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/screens/achievements/components/achievement_card_component.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';

/// Partial da grade 2×3 de conquistas na tela de Conquistas.
class AchievementsGridPartial extends StatelessWidget {
  final List<AchievementItem> items;
  final ValueChanged<String> onClaimTap;

  const AchievementsGridPartial({
    super.key,
    required this.items,
    required this.onClaimTap,
  });

  @override
  Widget build(BuildContext context) {
    final topRow = items.take(3).toList();
    final bottomRow = items.skip(3).take(3).toList();

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < topRow.length; i++) ...[
                Expanded(
                  child: AchievementCardComponent(
                    item: topRow[i],
                    onClaimTap: () => onClaimTap(topRow[i].id),
                  ).animate().fadeIn(
                        delay: (i * 55).ms,
                        duration: 240.ms,
                      ).slideY(begin: 0.06, end: 0),
                ),
                if (i < topRow.length - 1) SizedBox(width: 10.w),
              ],
            ],
          ),
        ),
        SizedBox(height: 10.r),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < bottomRow.length; i++) ...[
                Expanded(
                  child: AchievementCardComponent(
                    item: bottomRow[i],
                    onClaimTap: () => onClaimTap(bottomRow[i].id),
                  ).animate().fadeIn(
                        delay: ((i + 3) * 55).ms,
                        duration: 240.ms,
                      ).slideY(begin: 0.06, end: 0),
                ),
                if (i < bottomRow.length - 1) SizedBox(width: 10.w),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
