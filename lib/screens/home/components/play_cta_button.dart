import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Componente CTA principal Bubble Magenta (`JOGAR` / `CRIAR SALA`) da Home.
///
/// Usa camada de glow traseira com `blurRadius` fixo modulada por
/// [FadeTransition] e isolada em [RepaintBoundary] para evitar re-rasterização
/// de blur a cada frame.
class PlayCtaButton extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool compactTitle;
  final VoidCallback onTap;

  const PlayCtaButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.compactTitle,
    required this.onTap,
  });

  @override
  State<PlayCtaButton> createState() => _PlayCtaButtonState();
}

class _PlayCtaButtonState extends State<PlayCtaButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late final AnimationController _glowController;
  late final CurvedAnimation _glowCurve;
  late final Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _glowCurve = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    );
    _glowOpacity = Tween<double>(begin: 0.55, end: 1.0).animate(_glowCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = shouldAnimateAmbient(context);
    if (animate) {
      if (!_glowController.isAnimating) {
        _glowController.repeat(reverse: true);
      }
    } else if (_glowController.isAnimating) {
      _glowController.stop();
    }
  }

  @override
  void dispose() {
    _glowCurve.dispose();
    _glowController.dispose();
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
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedScale(
            scale: _isPressed ? 0.97 : (_isHovered ? 1.03 : 1.0),
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOutBack,
            child: SizedBox(
              width: 188.w,
              height: 56.r,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  //? Camada traseira de glow com blurRadius fixo (20) e FadeTransition
                  Positioned.fill(
                    child: IgnorePointer(
                      child: FadeTransition(
                        opacity: _glowOpacity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: AppRadius.buttonBorder,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.bubbleMagentaGlow,
                                blurRadius: 20,
                                spreadRadius: _isHovered ? 2.0 : 0.8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 188.w,
                    height: 56.r,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      gradient: AppColors.bubblePrimaryGradient,
                      borderRadius: AppRadius.buttonBorder,
                      border: Border.all(
                        color: AppColors.borderGlassWhite,
                        width: AppStroke.bubble,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.play,
                          size: 20.w,
                          color: Colors.white,
                        ),
                        SizedBox(width: 9.w),
                        Flexible(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.22),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: Column(
                              key: ValueKey<String>(
                                '${widget.title}_${widget.subtitle}',
                              ),
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    widget.title,
                                    style: AppTypography.bubbleButton(
                                      size: widget.compactTitle ? 15.5 : 21,
                                      color: Colors.white,
                                    ).copyWith(
                                      letterSpacing: 1.0,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                                Text(
                                  widget.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBold(
                                    size: 9.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Positioned.fill(
                    child: BubbleHighlightsOverlay(
                      strokeWidth: 1.6,
                      inset: 5.0,
                      cornerSpan: 10.0,
                      pillSize: Size(9.0, 5.0),
                    ),
                  ),
                  Positioned.fill(
                    child: SketchyImpactTicksOverlay(
                      strokeWidth: 2.5,
                      isHovered: _isHovered,
                      isPressed: _isPressed,
                    ),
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
