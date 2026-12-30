import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Coluna esquerda do `MissionsHubScreen`: Voltar, título `Missões`, 4 abas
/// (`Diárias`, `Semanais`, `Conquistas`, `Temporada I`) e timer `Renova Diárias`.
class MissionsSidebarPartial extends StatelessWidget {
  final MissionsHubTab activeTab;
  final int dailyClaimableBadge;
  final String resetLabel;
  final ValueChanged<MissionsHubTab> onSelectTab;
  final VoidCallback onBack;

  const MissionsSidebarPartial({
    super.key,
    required this.activeTab,
    required this.dailyClaimableBadge,
    required this.resetLabel,
    required this.onSelectTab,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xD4201442), Color(0xE8160E2E)],
        ),
        border: Border(
          right: BorderSide(
            color: Color(0x33FFFFFF),
            width: AppStroke.bubble,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 162.w,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.r, 10.w, 10.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                //? Header: Voltar + Coroa + Missões
                SizedBox(
                  height: 28.r,
                  child: Row(
                    children: [
                      Tooltip(
                        message: 'Voltar',
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: onBack,
                            child: Container(
                              width: 24.r,
                              height: 24.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xB32E2059),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: const Color(0x55FFFFFF),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Icon(
                                AppIcons.arrowLeft,
                                size: 13.r,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Image.asset(
                        'assets/images/magic_king_logo.png',
                        width: 18.r,
                        height: 18.r,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 5.w),
                      Expanded(
                        child: Text(
                          'Missões',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.sectionTitle(
                            size: 15.5,
                            color: Colors.white,
                          ).copyWith(letterSpacing: 0.2),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.r),

                //? 4 Abas laterais
                for (var i = 0; i < MissionsHubTab.values.length; i++) ...[
                  _MissionTabButton(
                    tab: MissionsHubTab.values[i],
                    isSelected: activeTab == MissionsHubTab.values[i],
                    badgeCount: MissionsHubTab.values[i] == MissionsHubTab.diarias
                        ? dailyClaimableBadge
                        : 0,
                    onTap: () => onSelectTab(MissionsHubTab.values[i]),
                  ),
                  if (i < MissionsHubTab.values.length - 1)
                    SizedBox(height: 7.r),
                ],

                const Spacer(),

                //? Rodapé: Renova Diárias
                Container(
                  padding: EdgeInsets.all(9.r),
                  decoration: BoxDecoration(
                    color: const Color(0xB3191036),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Renova Diárias',
                        style: AppTypography.uiBold(
                          size: 9,
                          color: const Color(0xFFD8D0EC),
                        ),
                      ),
                      SizedBox(height: 3.r),
                      Row(
                        children: [
                          Icon(
                            AppIcons.cycle,
                            size: 11.r,
                            color: const Color(0xFF63FFD0),
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            resetLabel,
                            style: AppTypography.bubbleButton(
                              size: 10.5,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MissionTabButton extends StatelessWidget {
  final MissionsHubTab tab;
  final bool isSelected;
  final int badgeCount;
  final VoidCallback onTap;

  const _MissionTabButton({
    required this.tab,
    required this.isSelected,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 38.r,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 38.r,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x522994F2), Color(0x3812448C)],
                        )
                      : null,
                  color: isSelected ? null : const Color(0xB3221545),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xCC7DD4FF)
                        : Colors.white.withValues(alpha: 0.16),
                    width: isSelected ? AppStroke.bubble : AppStroke.hairline,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      tab.icon,
                      size: 14.r,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFDF9EFF),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (badgeCount > 0)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5.5.w,
                          vertical: 1.5.r,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4D79),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: AppTypography.stat(
                            size: 8.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Positioned.fill(
                  child: SketchyBorderOverlay(
                    radius: 8.r,
                    strokeWidth: 2.0,
                    doubleStroke: false,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
