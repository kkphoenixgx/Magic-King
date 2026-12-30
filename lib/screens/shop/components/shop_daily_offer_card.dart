import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Cartão `Oferta Diária · -30%` na base da barra lateral da `Loja Real` com
/// pulso esmeralda contínuo indicando oferta ativa.
class ShopDailyOfferCard extends StatefulWidget {
  final String countdownLabel;
  final VoidCallback onTap;

  const ShopDailyOfferCard({
    super.key,
    required this.countdownLabel,
    required this.onTap,
  });

  @override
  State<ShopDailyOfferCard> createState() => _ShopDailyOfferCardState();
}

class _ShopDailyOfferCardState extends State<ShopDailyOfferCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late final AnimationController _beaconController;

  @override
  void initState() {
    super.initState();
    _beaconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_beaconController.isAnimating) {
        _beaconController.repeat();
      }
    } else if (_beaconController.isAnimating) {
      _beaconController.stop();
    }
  }

  @override
  void dispose() {
    _beaconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 54.r,
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x558F0365), Color(0xCC231747)],
              ),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: _isHovered ? 0.50 : 0.27),
                width: AppStroke.hairline,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Oferta Diária · -30%',
                          maxLines: 1,
                          style: AppTypography.uiBold(
                            size: 9.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    SizedBox(
                      width: 12.r,
                      height: 12.r,
                      child: RepaintBoundary(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedBuilder(
                              animation: _beaconController,
                              builder: (_, _) {
                                final t = _beaconController.value;
                                return Transform.scale(
                                  scale: 0.75 + (t * 1.15),
                                  child: Container(
                                    width: 6.r,
                                    height: 6.r,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF33E8B2)
                                            .withValues(
                                          alpha: (1.0 - t) * 0.85,
                                        ),
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            Container(
                              width: 6.r,
                              height: 6.r,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF33E8B2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x8833E8B2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      AppIcons.cycle,
                      size: 11.r,
                      color: const Color(0xFFDF9EFF),
                    ),
                    SizedBox(width: 5.w),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.countdownLabel,
                          maxLines: 1,
                          style: AppTypography.bubbleButton(
                            size: 10.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}
