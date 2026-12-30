import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Componente de botão de acesso ao Ranking com brasão e posição da temporada.
class RankingCrestButton extends StatefulWidget {
  final HomeRankingSummary ranking;
  final VoidCallback onTap;

  const RankingCrestButton({
    super.key,
    required this.ranking,
    required this.onTap,
  });

  @override
  State<RankingCrestButton> createState() => _RankingCrestButtonState();
}

class _RankingCrestButtonState extends State<RankingCrestButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final crestDim = 38.w;
    final crestCachePx =
        AppServices.instance.imageCachePolicy.bucketDimension(crestDim, dpr);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: Container(
            width: 140.w,
            height: 52.r,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xF21E5954), Color(0xF5123338)],
              ),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: _isHovered ? 0.85 : 0.65),
                width: 1.1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, child) {
                    final dy = math.sin(_floatController.value * math.pi) * -2.0;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    );
                  },
                  child: RepaintBoundary(
                    child: Image.asset(
                      'assets/images/Ranking.png',
                      width: crestDim,
                      height: crestDim,
                      cacheWidth: crestCachePx,
                      cacheHeight: crestCachePx,
                      filterQuality: FilterQuality.medium,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'RANKING',
                          style: AppTypography.bubbleButton(
                            size: 13,
                            color: const Color(0xFFEAE4F8),
                          ),
                        ),
                      ),
                      Text(
                        widget.ranking.dockSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.stat(
                          size: 10,
                          color: const Color(0xFFC7FFEE),
                        ),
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
