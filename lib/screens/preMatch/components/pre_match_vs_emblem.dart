import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/preMatch/services/pre_match_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Coluna central `VS` da `Sala de Duelo`: medalhão Combate, brasão cruzado
/// com auras em nanquim, selo Bubble Magenta `VS` e timer reativo `00:18`.
class PreMatchVsEmblem extends StatelessWidget {
  final ValueListenable<int>? remainingSecondsListenable;
  final String? formattedTimer;

  const PreMatchVsEmblem({
    super.key,
    this.remainingSecondsListenable,
    this.formattedTimer,
  });

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final emblemDim = 58.r;
    final emblemCachePx =
        AppServices.instance.imageCachePolicy.bucketDimension(emblemDim, dpr);

    return SizedBox(
      width: 78.w,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ElementMedallionBadge(
            assetPath: ElementAssets.combate,
            size: 18,
          ),
          SizedBox(height: 6.r),
          SizedBox(
            width: 68.r,
            height: 68.r,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: ExcalidrawAuraBackdrop(
                    variant: ExcalidrawAuraVariant.archetype,
                  ),
                ),
                RepaintBoundary(
                  child: Image.asset(
                    'assets/images/GameTypeArtRanked.png',
                    width: emblemDim,
                    height: emblemDim,
                    cacheWidth: emblemCachePx,
                    cacheHeight: emblemCachePx,
                    filterQuality: FilterQuality.medium,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 6.r),
          Container(
            width: 48.w,
            height: 28.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.bubblePrimaryGradient,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.85),
                width: 1.1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66C70D8E),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Text(
              'VS',
              style: AppTypography.sectionTitle(
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 6.r),
          if (remainingSecondsListenable != null)
            ValueListenableBuilder<int>(
              valueListenable: remainingSecondsListenable!,
              builder: (context, seconds, _) {
                return Text(
                  PreMatchService.formatSeconds(seconds),
                  style: AppTypography.bubbleButton(
                    size: 11,
                    color: const Color(0xFFE7DDFC),
                  ),
                );
              },
            )
          else
            Text(
              formattedTimer ?? '00:00',
              style: AppTypography.bubbleButton(
                size: 11,
                color: const Color(0xFFE7DDFC),
              ),
            ),
        ],
      ),
    );
  }
}
