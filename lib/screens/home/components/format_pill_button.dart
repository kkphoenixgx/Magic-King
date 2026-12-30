import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/excalidraw_heart_icon.dart';

/// Pílula interativa de formato de partida (`Bullet`, `Rapid` ou `Normal`),
/// renderizando HP com [ExcalidrawHeartIcon] e pulso tátil suave ao trocar de modo.
class FormatPillButton extends StatefulWidget {
  final HomeMatchFormat format;
  final bool isSelected;
  final Object? modeChangeTrigger;
  final VoidCallback onTap;

  const FormatPillButton({
    super.key,
    required this.format,
    required this.isSelected,
    this.modeChangeTrigger,
    required this.onTap,
  });

  @override
  State<FormatPillButton> createState() => _FormatPillButtonState();
}

class _FormatPillButtonState extends State<FormatPillButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 1.0,
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.045)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.045, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 55,
      ),
    ]).animate(_pulseController);
  }

  @override
  void didUpdateWidget(covariant FormatPillButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.modeChangeTrigger != null &&
        widget.modeChangeTrigger != oldWidget.modeChangeTrigger &&
        !MediaQuery.disableAnimationsOf(context)) {
      _pulseController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pill = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40.r,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            gradient: widget.isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCC8F0365), Color(0xCC630246)],
                  )
                : null,
            color: widget.isSelected ? null : const Color(0xE6251A48),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: widget.isSelected
                  ? Colors.white.withValues(alpha: 0.87)
                  : Colors.white.withValues(alpha: _isHovered ? 0.42 : 0.20),
              width: widget.isSelected ? AppStroke.bubble : AppStroke.hairline,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.format.label,
                style: AppTypography.uiBold(
                  size: widget.isSelected ? 13 : 11.5,
                  color: widget.isSelected
                      ? Colors.white
                      : const Color(0xFFFFF6E3),
                ),
              ),
              FormatSpecRow(
                cardCount: widget.format.cardCount,
                playerHp: widget.format.playerHp,
                heartSize: 11.5,
                heartGap: 2.5,
                beatTrigger: widget.modeChangeTrigger,
                textStyle: AppTypography.bubbleButton(
                  size: 9.5,
                  color: widget.isSelected
                      ? Colors.white
                      : const Color(0xFFBFAEE8),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.modeChangeTrigger == null) return pill;

    return ScaleTransition(
      scale: _pulseScale,
      child: pill,
    );
  }
}
