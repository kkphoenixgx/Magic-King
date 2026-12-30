import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';

/// Botão reutilizável no estilo *Starry Bubble Glass* com brilho de bolha,
/// borda fina luminosa e feedback suave de hover/press.
class StarryBubbleButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double fontSize;
  final bool useExcalifont;
  final LinearGradient gradient;
  final Color glowColor;
  final bool showBubbleHighlights;

  const StarryBubbleButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 38,
    this.width,
    this.padding,
    this.fontSize = 13.5,
    this.useExcalifont = true,
    this.gradient = AppColors.bubblePrimaryGradient,
    this.glowColor = AppColors.bubbleMagentaGlow,
    this.showBubbleHighlights = true,
  });

  /// Variante vermelha rubi para ações de alerta/reporte.
  factory StarryBubbleButton.danger({
    Key? key,
    required String label,
    required VoidCallback? onTap,
    IconData? icon,
    double height = 44,
    double? width,
    double fontSize = 15,
    bool useExcalifont = true,
  }) {
    return StarryBubbleButton(
      key: key,
      label: label,
      icon: icon,
      onTap: onTap,
      height: height,
      width: width,
      fontSize: fontSize,
      useExcalifont: useExcalifont,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xD6E03856), Color(0xE69E1A36)],
      ),
      glowColor: const Color(0x55E03856),
    );
  }

  @override
  State<StarryBubbleButton> createState() => _StarryBubbleButtonState();
}

class _StarryBubbleButtonState extends State<StarryBubbleButton> {
  static const double _disabledAlpha = 0.45;

  bool _isHovered = false;
  bool _isPressed = false;

  LinearGradient _effectiveGradient(double alphaFactor) {
    if (alphaFactor >= 0.999) return widget.gradient;
    return LinearGradient(
      begin: widget.gradient.begin,
      end: widget.gradient.end,
      stops: widget.gradient.stops,
      tileMode: widget.gradient.tileMode,
      transform: widget.gradient.transform,
      colors: [
        for (final c in widget.gradient.colors)
          c.withValues(alpha: c.a * alphaFactor),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final alphaFactor = enabled ? 1.0 : _disabledAlpha;
    final foregroundColor = Colors.white.withValues(alpha: alphaFactor);

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _isPressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered && enabled ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutBack,
          child: SizedBox(
            width: widget.width?.w,
            height: widget.height.r,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: widget.width?.w,
                  height: widget.height.r,
                  padding: widget.padding ??
                      EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    gradient: _effectiveGradient(alphaFactor),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.borderGlassWhite.withValues(
                        alpha: AppColors.borderGlassWhite.a * alphaFactor,
                      ),
                      width: AppStroke.bubble,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.glowColor.withValues(
                          alpha: widget.glowColor.a * alphaFactor,
                        ),
                        blurRadius: _isHovered && enabled ? 16 : 12,
                        spreadRadius: _isHovered && enabled ? 1 : 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: widget.width == null
                        ? MainAxisSize.min
                        : MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: (widget.fontSize + 1.5).r,
                          color: foregroundColor,
                        ),
                        SizedBox(width: 6.w),
                      ],
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            style: widget.useExcalifont
                                ? AppTypography.bubbleButton(
                                    size: widget.fontSize,
                                    color: foregroundColor,
                                  )
                                : AppTypography.uiBold(
                                    size: widget.fontSize,
                                    color: foregroundColor,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.showBubbleHighlights)
                  Positioned.fill(
                    child: BubbleHighlightsOverlay(
                      strokeWidth: 1.4,
                      inset: 4.0,
                      cornerSpan: 8.5,
                      pillSize: const Size(8.0, 4.2),
                      animate: enabled,
                      opacity: alphaFactor,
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
