import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Banner superior `Trilha Diária do Reino` com pontuação (`70 / 100 pts`),
/// saldos, barra animada e marcos resgatáveis (`20 ✓`, `50 ✓`, `70 ★`, `100 💎`).
class MissionsTrailBanner extends StatelessWidget {
  final IMissionsHubService service;

  const MissionsTrailBanner({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (service.dailyPoints / service.maxDailyPoints).clamp(0.0, 1.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.r),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xD91A2B5C), Color(0xE6161036)],
            ),
            borderRadius: BorderRadius.circular(11.r),
            border: Border.all(
              color: const Color(0x7754C2FF),
              width: 1.1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Trilha Diária do Reino',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle(
                              size: 14.5,
                              color: Colors.white,
                            ).copyWith(letterSpacing: 0.2),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 7.w,
                            vertical: 2.r,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x442994F2),
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(
                              color: const Color(0x887DD4FF),
                              width: AppStroke.hairline,
                            ),
                          ),
                          child: Text(
                            '${service.dailyPoints} / ${service.maxDailyPoints} pts',
                            style: AppTypography.bubbleButton(
                              size: 10,
                              color: const Color(0xFFB8E6FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/diamond-icon.png',
                        width: 14.r,
                        height: 13.r,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        service.formatNumber(service.dimasBalance),
                        style: AppTypography.stat(size: 11, color: Colors.white),
                      ),
                      SizedBox(width: 10.w),
                      Image.asset(
                        'assets/images/coin-icon.png',
                        width: 14.r,
                        height: 14.r,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        service.formatNumber(service.coinsBalance),
                        style: AppTypography.stat(size: 11, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 10.r),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 8.r,
                      decoration: BoxDecoration(
                        color: const Color(0xFF221A44),
                        borderRadius: BorderRadius.circular(5.r),
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: progress),
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF2994F2),
                                    Color(0xFF63FFD0),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < service.milestones.length; i++) ...[
                        _MilestoneChip(
                          milestone: service.milestones[i],
                          isClaimable: service.isMilestoneClaimable(
                            service.milestones[i],
                          ),
                          onTap: () => service.claimMilestone(
                            service.milestones[i].threshold,
                          ),
                        ),
                        if (i < service.milestones.length - 1)
                          SizedBox(width: 5.w),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: SketchyBorderOverlay(
            radius: 11.r,
            strokeWidth: 2.0,
            doubleStroke: false,
          ),
        ),
      ],
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  final MissionMilestone milestone;
  final bool isClaimable;
  final VoidCallback onTap;

  const _MilestoneChip({
    required this.milestone,
    required this.isClaimable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final claimed = milestone.isClaimed;
    final suffix = claimed ? ' ✓' : (isClaimable ? ' ★' : '');

    return MouseRegion(
      cursor: isClaimable ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: isClaimable ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 22.r,
          padding: EdgeInsets.symmetric(horizontal: 7.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isClaimable
                ? null
                : (claimed
                    ? const Color(0x3814B88A)
                    : const Color(0xB31B1238)),
            gradient: isClaimable
                ? const LinearGradient(
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: isClaimable
                  ? const Color(0xDDFFFFFF)
                  : (claimed
                      ? const Color(0xAA63FFD0)
                      : Colors.white.withValues(alpha: 0.22)),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${milestone.threshold}$suffix',
                style: AppTypography.bubbleButton(
                  size: 9.5,
                  color: isClaimable
                      ? Colors.white
                      : (claimed
                          ? const Color(0xFF9EFFE0)
                          : const Color(0xFFC4B6E3)),
                ),
              ),
              if (!claimed && !isClaimable && milestone.isDimasMilestone) ...[
                SizedBox(width: 3.w),
                Icon(
                  AppIcons.dima,
                  size: 9.r,
                  color: const Color(0xFF54C2FF),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
