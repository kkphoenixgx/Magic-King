import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/achievements/partials/achievements_global_progress_partial.dart';
import 'package:magic_king/screens/achievements/partials/achievements_grid_partial.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/missionsHub/components/mission_row_tile.dart';
import 'package:magic_king/screens/missionsHub/components/missions_trail_banner.dart';
import 'package:magic_king/screens/missionsHub/partials/missions_sidebar_partial.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

/// Hub unificado de **Missões & Conquistas** (`07 - Fluxo MLBB · 04`):
/// reúne `Diárias`, `Semanais`, `Conquistas` (compondo o grid existente de
/// [IAchievementsService]) e `Temporada I`, com `Trilha Diária do Reino` e
/// botão `RESGATAR TUDO`.
class MissionsHubScreen extends StatefulWidget {
  final MissionsHubTab initialTab;
  final IMissionsHubService? service;
  final IAchievementsService? achievementsService;

  const MissionsHubScreen({
    super.key,
    this.initialTab = MissionsHubTab.diarias,
    this.service,
    this.achievementsService,
  });

  @override
  State<MissionsHubScreen> createState() => _MissionsHubScreenState();
}

class _MissionsHubScreenState extends State<MissionsHubScreen> {
  late final IMissionsHubService _service;
  late final bool _ownsService;
  late final IAchievementsService _achievementsService;
  late final bool _ownsAchievementsService;

  @override
  void initState() {
    super.initState();
    _ownsService = false;
    _service = widget.service ?? AppServices.instance.missionsHub;
    if (widget.service == null && _service.activeTab != widget.initialTab) {
      _service.selectTab(widget.initialTab);
    }
    _ownsAchievementsService = false;
    _achievementsService =
        widget.achievementsService ?? AppServices.instance.achievements;
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    if (_ownsAchievementsService) {
      _achievementsService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/purple_vangogh_bg.jpg',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xA6140D2C),
                  Color(0x88141538),
                  Color(0xCC0D1E45),
                ],
              ),
            ),
          ),

          //? Onda safira fluida na base das missões
          Positioned(
            left: 162.w,
            right: 0,
            bottom: 0,
            height: 120.r,
            child: const IgnorePointer(
              child: JadeWaveWidget(style: AppModeStyle.story),
            ),
          ),

          ListenableBuilder(
            listenable: Listenable.merge([_service, _achievementsService]),
            builder: (context, _) {
              final tab = _service.activeTab;

              return Row(
                children: [
                  MissionsSidebarPartial(
                    activeTab: tab,
                    dailyClaimableBadge: _service.claimableDailyBadgeCount,
                    resetLabel: _service.dailyResetLabel,
                    onSelectTab: _service.selectTab,
                    onBack: () => Navigator.of(context).maybePop(),
                  ).animate().fadeIn(duration: 220.ms).slideX(
                        begin: -0.06,
                        end: 0,
                        curve: Curves.easeOutCubic,
                      ),
                  Expanded(
                    child: SafeArea(
                      left: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.r,
                        ),
                        child: tab == MissionsHubTab.conquistas
                            ? _buildAchievementsTabContent()
                            : _buildMissionsTabContent(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMissionsTabContent() {
    final missions = _service.visibleMissions;
    final totalClaimable = _service.totalClaimableCount;

    return Column(
      children: [
        MissionsTrailBanner(service: _service),
        SizedBox(height: 8.r),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: missions.length,
            separatorBuilder: (_, _) => SizedBox(height: 7.r),
            itemBuilder: (context, index) {
              final mission = missions[index];
              return MissionRowTile(
                mission: mission,
                onClaim: () => _service.claimMission(mission.id),
                onGoPlay: () => Navigator.of(context).pop(mission.jumpTarget),
              );
            },
          ),
        ),
        SizedBox(height: 8.r),
        SizedBox(
          height: 44.r,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  totalClaimable > 0
                      ? _buildClaimableSummary(totalClaimable)
                      : (_service.lastFeedback ??
                          'Todas as recompensas disponíveis já foram resgatadas!'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 9.5,
                    color: const Color(0xFFE7DDFC),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  StarryBubbleButton(
                    label: totalClaimable > 0
                        ? 'RESGATAR TUDO ($totalClaimable)'
                        : 'TUDO RESGATADO',
                    icon: AppIcons.gift,
                    width: 210,
                    height: 42,
                    fontSize: 13.5,
                    onTap: totalClaimable > 0
                        ? _service.claimAllAvailable
                        : null,
                  ),
                  if (totalClaimable > 0)
                    const Positioned.fill(
                      child: SketchyImpactTicksOverlay(strokeWidth: 2.4),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _buildClaimableSummary(int totalClaimable) {
    final rewardsLabel = totalClaimable == 1
        ? '1 recompensa pronta'
        : '$totalClaimable recompensas prontas';
    final missionsCount = _service.claimableMissionsCount;
    final milestonesCount = _service.claimableMilestonesCount;
    final missionsLabel =
        missionsCount == 1 ? '1 missão' : '$missionsCount missões';
    if (_service.activeTab != MissionsHubTab.diarias) {
      return '$rewardsLabel ($missionsLabel)';
    }
    final milestonesLabel =
        milestonesCount == 1 ? '1 marco' : '$milestonesCount marcos';
    return '$rewardsLabel ($missionsLabel + $milestonesLabel da Trilha)';
  }

  Widget _buildAchievementsTabContent() {
    return Column(
      children: [
        AchievementsGlobalProgressPartial(
          completedCount: _achievementsService.completedCount,
          totalCount: _achievementsService.totalCount,
          progress: _achievementsService.globalProgress,
        ),
        SizedBox(height: 10.r),
        Expanded(
          child: AchievementsGridPartial(
            items: _achievementsService.items,
            onClaimTap: _achievementsService.claimAchievement,
          ),
        ),
      ],
    );
  }
}
