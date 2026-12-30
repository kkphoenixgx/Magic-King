import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Anel circular animado de contagem regressiva (12s) estilo MLBB para o modal
/// `PARTIDA ENCONTRADA!`.
class MatchFoundTimerRing extends StatelessWidget {
  final int remainingSeconds;
  final double progress;

  const MatchFoundTimerRing({
    super.key,
    required this.remainingSeconds,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76.r,
      height: 76.r,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF170E30),
        boxShadow: [
          BoxShadow(
            color: Color(0x66D93B58),
            blurRadius: 18,
          ),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: progress),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (context, animatedProgress, child) {
          return CustomPaint(
            painter: _CountdownArcPainter(progress: animatedProgress),
            child: child,
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${remainingSeconds}s',
              style: AppTypography.bubbleButton(
                size: 22,
                color: Colors.white,
              ).copyWith(height: 1.0),
            ),
            SizedBox(height: 1.r),
            Text(
              'ACEITAR',
              style: AppTypography.uiBold(
                size: 8,
                color: const Color(0xFFFFB8C8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownArcPainter extends CustomPainter {
  final double progress;

  const _CountdownArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 2.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.14)
        ..strokeWidth = 3.2,
    );

    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0xFFFF6B8B)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
