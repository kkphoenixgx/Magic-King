import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/postMatch/components/post_match_stat_box.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';

/// Painel esquerdo `PROGRESSÃO DA LIGA` da tela Pós-Partida (barras animadas
/// de LP e XP + 3 métricas principais do duelo).
class PostMatchProgressionPartial extends StatelessWidget {
  final PostMatchSummary summary;

  const PostMatchProgressionPartial({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xC2211442), Color(0xD9150C2B)],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PROGRESSÃO DA LIGA',
                    style: AppTypography.uiBold(
                      size: 9.5,
                      color: const Color(0xFF63FFD0),
                    ),
                  ),
                  Text(
                    summary.divisionLabel,
                    style: AppTypography.bubbleButton(
                      size: 11,
                      color: const Color(0xFFFFE169),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.r),

              //? Barra de LP
              _AnimatedProgressMeter(
                leftLabel: summary.lpProgressLabel,
                rightLabel: summary.lpDeltaLabel,
                rightColor: summary.isVictory
                    ? const Color(0xFF63FFD0)
                    : const Color(0xFFFF9EB0),
                progress: summary.lpProgress,
                gradient: summary.isVictory
                    ? const LinearGradient(
                        colors: [Color(0xFF14B88A), Color(0xFF63FFD0)],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFD93B58), Color(0xFFFF9EB0)],
                      ),
              ),
              SizedBox(height: 10.r),

              //? Barra de XP
              _AnimatedProgressMeter(
                leftLabel: summary.xpProgressLabel,
                rightLabel: summary.xpDeltaLabel,
                rightColor: const Color(0xFFDF9EFF),
                progress: summary.xpProgress,
                gradient: const LinearGradient(
                  colors: [Color(0xFF9E4DFF), Color(0xFFDF9EFF)],
                ),
              ),
            ],
          ),

          //? Grid de 3 estatísticas da partida
          Row(
            children: [
              Expanded(
                child: PostMatchStatBox(
                  value: '${summary.totalDamage}',
                  label: 'Dano Total',
                  valueColor: const Color(0xFFFF788B),
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: PostMatchStatBox(
                  value: '${summary.dubTriggers}×',
                  label: 'DUBs',
                  valueColor: const Color(0xFF63FFD0),
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: PostMatchStatBox(
                  value: '${summary.cardsPlayed}',
                  label: 'Cartas',
                  valueColor: const Color(0xFF54C2FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedProgressMeter extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final Color rightColor;
  final double progress;
  final LinearGradient gradient;

  const _AnimatedProgressMeter({
    required this.leftLabel,
    required this.rightLabel,
    required this.rightColor,
    required this.progress,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                leftLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBold(size: 9.5, color: Colors.white),
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              rightLabel,
              style: AppTypography.uiBold(size: 9.5, color: rightColor),
            ),
          ],
        ),
        SizedBox(height: 4.r),
        Container(
          height: 8.r,
          decoration: BoxDecoration(
            color: const Color(0xFF281B4F),
            borderRadius: BorderRadius.circular(5.r),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: progress.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
