import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Painel central `CARTA DESTAQUE · MVP` da tela Pós-Partida com carta
/// flutuante inclinada, medalhões de elementos e auras em nanquim.
class PostMatchMvpCardPanel extends StatefulWidget {
  final PostMatchSummary summary;
  final VoidCallback onInspectMvp;

  const PostMatchMvpCardPanel({
    super.key,
    required this.summary,
    required this.onInspectMvp,
  });

  @override
  State<PostMatchMvpCardPanel> createState() => _PostMatchMvpCardPanelState();
}

class _PostMatchMvpCardPanelState extends State<PostMatchMvpCardPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final policy = AppServices.instance.imageCachePolicy;
    final cardCacheWidth = policy.bucketDimension(82.w, dpr);
    final cardCacheHeight = policy.bucketDimension(118.r, dpr);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onInspectMvp,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.r),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x88146E63), Color(0xCC12142B)],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: const Color(0xAA4DFFBE),
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  //? Chip CARTA DESTAQUE · MVP
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 3.r,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x4414B88A),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: const Color(0xAA63FFD0),
                        width: AppStroke.hairline,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.sparkles,
                          size: 11.r,
                          color: const Color(0xFF9EFFE0),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'CARTA DESTAQUE · MVP',
                          style: AppTypography.uiBold(
                            size: 8.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  //? Palco da carta MVP flutuante + auras em nanquim + medalhões
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        const Positioned.fill(
                          child: ExcalidrawAuraBackdrop(
                            variant: ExcalidrawAuraVariant.shopPreview,
                          ),
                        ),
                        const Positioned.fill(
                          child: OrbitingElementMedallions(
                            glowColor: Color(0x6663FFD0),
                            anchors: [
                              OrbitalMedallionAnchor(
                                assetPath: ElementAssets.combate,
                                alignmentX: -0.62,
                                alignmentY: 0.14,
                                size: 15,
                                phaseOffset: 0.0,
                              ),
                              OrbitalMedallionAnchor(
                                assetPath: ElementAssets.tempo,
                                alignmentX: 0.64,
                                alignmentY: 0.10,
                                size: 15,
                                phaseOffset: 2.8,
                              ),
                            ],
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _floatController,
                          builder: (context, child) {
                            final dy =
                                math.sin(_floatController.value * math.pi) *
                                    -4.0;
                            return Transform.translate(
                              offset: Offset(0, dy),
                              child: child,
                            );
                          },
                          child: RepaintBoundary(
                            child: Transform.rotate(
                              angle: -4 * math.pi / 180,
                              child: Container(
                                width: 82.w,
                                height: 118.r,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: const Color(0xEEFFFFFF),
                                    width: 1.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x6663FFD0),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6.5.r),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        'assets/images/welcome_card.png',
                                        cacheWidth: cardCacheWidth,
                                        cacheHeight: cardCacheHeight,
                                        filterQuality: FilterQuality.medium,
                                        fit: BoxFit.cover,
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Padding(
                                          padding: EdgeInsets.only(bottom: 8.r),
                                          child: ElementMedallionRow(
                                            assetPaths:
                                                summary.mvpElementAssetPaths,
                                            size: 16,
                                            gap: 3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  //? Nome e destaque da carta MVP
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        summary.mvpCardName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sectionTitle(
                          size: 15.5,
                          color: Colors.white,
                        ).copyWith(letterSpacing: 0.2),
                      ),
                      Text(
                        summary.mvpCardSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBody(
                          size: 9,
                          color: const Color(0xFFD8D0EC),
                        ).copyWith(height: 1.15),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: SketchyBorderOverlay(
                radius: 12.r,
                strokeWidth: 2.0,
                doubleStroke: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
