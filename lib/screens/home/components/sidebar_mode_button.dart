import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Botão individual de seleção de modo na barra lateral da Home.
class SidebarModeButton extends StatefulWidget {
  final GameMode mode;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const SidebarModeButton({
    super.key,
    required this.mode,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<SidebarModeButton> createState() => _SidebarModeButtonState();
}

class _SidebarModeButtonState extends State<SidebarModeButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late final AnimationController _gemFloatController;

  @override
  void initState() {
    super.initState();
    _gemFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.isSelected) {
      _gemFloatController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant SidebarModeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !_gemFloatController.isAnimating) {
      _gemFloatController.repeat(reverse: true);
    } else if (!widget.isSelected && _gemFloatController.isAnimating) {
      _gemFloatController.stop();
      _gemFloatController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _gemFloatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppModeStyle.forMode(widget.mode);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final gemDim = 23.r;
    final gemCachePx =
        AppServices.instance.imageCachePolicy.bucketDimension(gemDim, dpr);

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
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 40.r,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  gradient: widget.isSelected
                      ? style.glassFill
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xCC24193D),
                            Color(0xD91A122E),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: widget.isSelected
                        ? style.glassBorder
                        : Colors.white.withValues(
                            alpha: _isHovered ? 0.35 : 0.19,
                          ),
                    width: widget.isSelected
                        ? AppStroke.bubble
                        : AppStroke.hairline,
                  ),
                  boxShadow: widget.isSelected
                      ? [
                          BoxShadow(
                            color: style.glassGlow,
                            blurRadius: 14,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            widget.icon,
                            size: 16.r,
                            color: widget.isSelected
                                ? Colors.white
                                : style.iconAccent,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: widget.isSelected ? 13.5 : 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6.w),
                    AnimatedBuilder(
                      animation: _gemFloatController,
                      builder: (context, child) {
                        final dy = widget.isSelected
                            ? math.sin(_gemFloatController.value * math.pi) *
                                -2.2
                            : 0.0;
                        final scale = widget.isSelected
                            ? 1.0 +
                                (math.sin(_gemFloatController.value * math.pi) *
                                    0.06)
                            : 1.0;
                        return Transform.translate(
                          offset: Offset(0, dy),
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: RepaintBoundary(
                        child: Image.asset(
                          style.gemAsset,
                          width: gemDim,
                          height: gemDim,
                          cacheWidth: gemCachePx,
                          cacheHeight: gemCachePx,
                          filterQuality: FilterQuality.medium,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.isSelected) ...[
                const Positioned.fill(
                  child: BubbleHighlightsOverlay(
                    strokeWidth: 1.35,
                    inset: 3.5,
                    cornerSpan: 8.5,
                    pillSize: Size(7.5, 4.0),
                  ),
                ),
                Positioned.fill(
                  child: SketchyBorderOverlay(
                    radius: 8.r,
                    strokeWidth: 2.1,
                    doubleStroke: false,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
