import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Slider interativo com barra gradiente *Starry Glass* para controle de volume.
class StarryVolumeSlider extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const StarryVolumeSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  void _updateFromDx(double dx, double width) {
    if (width <= 0) return;
    onChanged((dx / width).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final percent = '${(value * 100).round()}%';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTypography.uiBold(
                size: 12,
                color: const Color(0xFFFFF9EE),
              ),
            ),
            Text(
              percent,
              style: AppTypography.bubbleButton(
                size: 11.5,
                color: const Color(0xFF33E8B2),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.r),
        LayoutBuilder(
          builder: (context, constraints) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) =>
                    _updateFromDx(details.localPosition.dx, constraints.maxWidth),
                onHorizontalDragUpdate: (details) =>
                    _updateFromDx(details.localPosition.dx, constraints.maxWidth),
                child: Container(
                  width: double.infinity,
                  height: 14.r,
                  padding: EdgeInsets.all(2.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF140C29),
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xFF33E8B2), Color(0xFF54C2FF)],
                          ),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
