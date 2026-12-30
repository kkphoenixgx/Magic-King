import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/achievements/components/achievement_progress_footer.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Card individual de conquista (`05 - Config, Conquistas e Report · Col/Achievements`).
class AchievementCardComponent extends StatelessWidget {
  final AchievementItem item;
  final VoidCallback onClaimTap;

  const AchievementCardComponent({
    super.key,
    required this.item,
    required this.onClaimTap,
  });

  @override
  Widget build(BuildContext context) {
    final isClaimable = item.status == AchievementStatus.claimable;
    final isClaimed = item.status == AchievementStatus.claimed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: isClaimable
            ? const Color(0xF22B224C)
            : const Color(0xE6211642),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: isClaimable
              ? Colors.white.withValues(alpha: 0.53)
              : (isClaimed
                  ? const Color(0x6633E8B2)
                  : Colors.white.withValues(alpha: 0.20)),
          width: isClaimable ? AppStroke.bubble : AppStroke.hairline,
        ),
        boxShadow: isClaimable
            ? const [
                BoxShadow(
                  color: Color(0x33C70D8E),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isClaimable
                      ? const Color(0xFF33E8B2)
                      : const Color(0xFF322361),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: isClaimable ? 0.35 : 0.20,
                    ),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Icon(
                  item.icon,
                  size: 16.r,
                  color: isClaimable
                      ? const Color(0xFF120B24)
                      : const Color(0xFF33E8B2),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBold(
                        size: 12.5,
                        color: const Color(0xFFFFF9EE),
                      ),
                    ),
                    Text(
                      item.rewardLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bubbleButton(
                        size: 9.5,
                        color: const Color(0xFFEAE4F8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBody(
              size: 10,
              color: const Color(0xFFD7CAF5),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: isClaimable
                ? StarryBubbleButton(
                    key: ValueKey<String>('claim_${item.id}'),
                    label: item.claimButtonLabel,
                    height: 30,
                    width: double.infinity,
                    fontSize: 11.5,
                    onTap: onClaimTap,
                  )
                : AchievementProgressFooter(
                    key: ValueKey<String>('prog_${item.id}_${item.status.name}'),
                    item: item,
                    isClaimed: isClaimed,
                  ),
          ),
        ],
      ),
        ),
        if (isClaimable)
          Positioned.fill(
            child: SketchyBorderOverlay(
              radius: 8.r,
              strokeWidth: 2.0,
              doubleStroke: false,
            ),
          ),
      ],
    );
  }
}
