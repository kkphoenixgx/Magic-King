import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Linha individual de missão no `MissionsHubScreen` com dupla de medalhões de
/// elementos, barra de progresso ou status concluído, pílula de recompensa e
/// botão `Resgatar` / `Ir Jogar` / `Resgatada`.
class MissionRowTile extends StatelessWidget {
  final MissionEntry mission;
  final VoidCallback onClaim;
  final VoidCallback onGoPlay;

  const MissionRowTile({
    super.key,
    required this.mission,
    required this.onClaim,
    required this.onGoPlay,
  });

  @override
  Widget build(BuildContext context) {
    final claimable = mission.isClaimable;
    final claimed = mission.isClaimed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.r),
      decoration: BoxDecoration(
        gradient: claimable
            ? const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0x66146E63), Color(0x88153344)],
              )
            : null,
        color: claimable ? null : const Color(0xB31E133D),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: claimable
              ? const Color(0xAA4DFFBE)
              : Colors.white.withValues(alpha: 0.16),
          width: claimable ? 1.1 : AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          //? Emblema composto de 2 medalhões de elementos
          SizedBox(
            width: 34.r,
            height: 34.r,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 30.r,
                  height: 30.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xCC160E2E),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: claimable
                          ? const Color(0x8863FFD0)
                          : Colors.white.withValues(alpha: 0.22),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: ElementMedallionBadge(
                    assetPath: mission.primaryElementAsset,
                    size: 19,
                    showGlow: false,
                    borderWidth: 1.0,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: ElementMedallionBadge(
                    assetPath: mission.secondaryElementAsset,
                    size: 13,
                    showGlow: false,
                    borderWidth: 1.0,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),

          //? Título + linha de status ou barra de progresso
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  mission.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 10.5,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3.r),
                if (mission.isCompleted)
                  Text(
                    mission.completedSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBold(
                      size: 8.8,
                      color: const Color(0xFF7EFFD9),
                    ),
                  )
                else
                  Row(
                    children: [
                      SizedBox(
                        width: 128.w,
                        height: 6.r,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF281B4F),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: mission.progressRatio,
                            child: Container(
                              decoration: BoxDecoration(
                                color: mission.progressColor,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${mission.currentProgress} / ${mission.targetProgress}',
                        style: AppTypography.uiBold(
                          size: 8.8,
                          color: const Color(0xFFC4B6E3),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),

          //? Pílula de recompensa (+150 / +25)
          Container(
            width: 58.w,
            height: 24.r,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            decoration: BoxDecoration(
              color: const Color(0xCC160E2E),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: AppStroke.hairline,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  mission.isDimasReward
                      ? 'assets/images/diamond-icon.png'
                      : 'assets/images/coin-icon.png',
                  width: 12.r,
                  height: 12.r,
                ),
                SizedBox(width: 4.w),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '+${mission.rewardAmount}',
                      style: AppTypography.bubbleButton(
                        size: 10,
                        color: mission.isDimasReward
                            ? const Color(0xFFB8E6FF)
                            : const Color(0xFFFFE169),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 7.w),

          //? Ação: Resgatar | Resgatada | Ir Jogar
          MouseRegion(
            cursor:
                claimed ? SystemMouseCursors.basic : SystemMouseCursors.click,
            child: GestureDetector(
              onTap: claimed ? null : (claimable ? onClaim : onGoPlay),
              child: Container(
                width: 72.w,
                height: 26.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: claimable
                      ? const Color(0xFF149E7A)
                      : (claimed
                          ? const Color(0x4414B88A)
                          : const Color(0xCC2C1D54)),
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: claimable
                        ? const Color(0xDD7EFFD9)
                        : Colors.white.withValues(alpha: 0.24),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Text(
                  claimed
                      ? 'Resgatada'
                      : (claimable ? 'Resgatar' : 'Ir Jogar'),
                  style: AppTypography.uiBold(
                    size: 9.5,
                    color: claimed ? const Color(0xFF9EFFE0) : Colors.white,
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
