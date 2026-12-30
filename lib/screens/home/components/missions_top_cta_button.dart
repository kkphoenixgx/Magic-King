import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Botão-pílula dedicado de **Missões** na barra superior da Home.
///
/// Ligeiramente maior que os botões quadrados de ícone (`38.r`), com gradiente
/// dourado/violeta chamativo, ícone de pergaminho de missões e bolinha vermelha
/// pulsante (`#FF3B66`) no canto superior direito quando há missões pendentes.
class MissionsTopCtaButton extends StatefulWidget {
  final int pendingCount;
  final VoidCallback onTap;

  const MissionsTopCtaButton({
    super.key,
    required this.pendingCount,
    required this.onTap,
  });

  @override
  State<MissionsTopCtaButton> createState() => _MissionsTopCtaButtonState();
}

class _MissionsTopCtaButtonState extends State<MissionsTopCtaButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseScale = Tween<double>(begin: 1.0, end: 1.65).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );
    _pulseOpacity = Tween<double>(begin: 0.72, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulseAnimation();
  }

  @override
  void didUpdateWidget(covariant MissionsTopCtaButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendingCount != widget.pendingCount) {
      _syncPulseAnimation();
    }
  }

  void _syncPulseAnimation() {
    final shouldPulse = widget.pendingCount > 0 && shouldAnimateAmbient(context);
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPending = widget.pendingCount > 0;
    final badgeText =
        widget.pendingCount > 9 ? '9+' : widget.pendingCount.toString();

    return Tooltip(
      message: 'Missões',
      child: MouseRegion(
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
            scale: _isPressed ? 0.96 : (_isHovered ? 1.04 : 1.0),
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  height: 38.r,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF7B2FBF),
                        Color(0xFFB354A6),
                        Color(0xFFD98B1E),
                      ],
                      stops: [0.0, 0.52, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: const Color(0xFFFFE169).withValues(
                        alpha: _isHovered ? 0.96 : 0.78,
                      ),
                      width: AppStroke.bubble,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB733).withValues(
                          alpha: _isHovered ? 0.42 : 0.26,
                        ),
                        blurRadius: 10,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.missions,
                        size: 16.5.r,
                        color: const Color(0xFFFFF6D1),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Missões',
                        style: AppTypography.bubbleButton(
                          size: 12,
                          color: Colors.white,
                        ).copyWith(letterSpacing: 0.3),
                      ),
                    ],
                  ),
                ),
                if (hasPending)
                  Positioned(
                    top: -4.r,
                    right: -4.r,
                    child: RepaintBoundary(
                      child: SizedBox(
                        key: const ValueKey<String>('missions_attention_dot'),
                        width: 17.r,
                        height: 17.r,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (shouldAnimateAmbient(context))
                              AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _pulseScale.value,
                                    child: Opacity(
                                      opacity: _pulseOpacity.value,
                                      child: child,
                                    ),
                                  );
                                },
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFFF3B66),
                                  ),
                                  child: SizedBox.expand(),
                                ),
                              ),
                            Container(
                              width: 16.r,
                              height: 16.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFF3B66),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.4,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x99FF3B66),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Text(
                                badgeText,
                                style: AppTypography.uiBold(
                                  size: 8.5,
                                  color: Colors.white,
                                ).copyWith(height: 1.0),
                              ),
                            ),
                          ],
                        ),
                      ),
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
