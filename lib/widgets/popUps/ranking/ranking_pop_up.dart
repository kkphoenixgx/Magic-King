import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/popUps/ranking/services/ranking_pop_up_service.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Pop-up de Ranking Global (`06 · Pop-ups, Modais e Selects — Bloco 3`).
///
/// Consome somente a interface [IRankingPopUpService].
class RankingPopUp extends StatefulWidget {
  final IRankingPopUpService? service;

  const RankingPopUp({
    super.key,
    this.service,
  });

  @override
  State<RankingPopUp> createState() => _RankingPopUpState();
}

class _RankingPopUpState extends State<RankingPopUp> {
  late final IRankingPopUpService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? RankingPopUpService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 410,
      maxHeight: 356,
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          final self = _service.selfEntry;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //? Cabeçalho
              SizedBox(
                height: 32.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.ranked,
                          size: 18.r,
                          color: const Color(0xFFFFE169),
                        ),
                        SizedBox(width: 7.w),
                        Text(
                          _service.seasonTitle,
                          style: AppTypography.sectionTitle(
                            size: 19,
                            color: const Color(0xFFEAE4F8),
                          ),
                        ),
                      ],
                    ),
                    StarryCloseButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.r),

              //? Top 5 da temporada
              Expanded(
                child: ListView.separated(
                  itemCount: _service.topEntries.length,
                  separatorBuilder: (_, _) => SizedBox(height: 6.r),
                  itemBuilder: (context, index) {
                    return _RankingRowTile(entry: _service.topEntries[index])
                        .animate()
                        .fadeIn(
                          delay: (index * 45).ms,
                          duration: 220.ms,
                        )
                        .slideX(begin: -0.05, end: 0);
                  },
                ),
              ),
              SizedBox(height: 10.r),

              //? Rodapé com posição do próprio jogador
              Container(
                height: 44.r,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0x3333E8B2),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: const Color(0xFF66FFCC),
                    width: AppStroke.bubble,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            '#${self.position}',
                            style: AppTypography.stat(
                              size: 13,
                              color: const Color(0xFF33E8B2),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              self.playerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: 12,
                                color: const Color(0xFFFFF9EE),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        '${self.divisionLabel} · ${self.lpLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bubbleButton(
                          size: 11,
                          color: const Color(0xFFEAE4F8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 200.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}

class _RankingRowTile extends StatelessWidget {
  final RankingEntry entry;

  const _RankingRowTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isFirst = entry.position == 1;
    final badgeBg = switch (entry.position) {
      2 => const Color(0xFFD7CAF5),
      >= 4 => const Color(0xFF54C2FF),
      _ => Colors.white.withValues(alpha: 0.12),
    };
    final badgeTextColor =
        (entry.position == 2 || entry.position >= 4)
            ? const Color(0xFF120B24)
            : Colors.white;
    final lpColor = switch (entry.position) {
      2 => const Color(0xFFD7CAF5),
      >= 4 => const Color(0xFF54C2FF),
      _ => const Color(0xFFEAE4F8),
    };

    return Container(
      height: 42.r,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: isFirst ? const Color(0x2EFFE169) : const Color(0xFF1E143D),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: isFirst ? 0.53 : 0.20),
          width: isFirst ? AppStroke.bubble : AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 30.w,
                  height: 24.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Text(
                    '#${entry.position}',
                    style:
                        AppTypography.stat(size: 11.5, color: badgeTextColor),
                  ),
                ),
                SizedBox(width: 9.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.playerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 11.5,
                          color: const Color(0xFFFFF9EE),
                        ),
                      ),
                      Text(
                        entry.divisionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bubbleButton(
                          size: 9,
                          color: const Color(0xFFCBBDF0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            entry.lpLabel,
            style: AppTypography.stat(size: 13, color: lpColor),
          ),
        ],
      ),
    );
  }
}
