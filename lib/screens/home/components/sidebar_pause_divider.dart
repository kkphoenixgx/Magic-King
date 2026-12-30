import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Divisor artesanal com símbolo de pausa animado (`||`) entre linhas
/// onduladas em nanquim fluido.
class SidebarPauseDivider extends StatefulWidget {
  const SidebarPauseDivider({super.key});

  @override
  State<SidebarPauseDivider> createState() => _SidebarPauseDividerState();
}

class _SidebarPauseDividerState extends State<SidebarPauseDivider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          const Expanded(
            child: SketchyWaveLine(waves: 4),
          ),
          SizedBox(width: 6.w),
          SizedBox(
            width: 14.w,
            height: 12.r,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PauseMarkPainter(progress: _controller),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          const Expanded(
            child: SketchyWaveLine(waves: 4),
          ),
        ],
      ),
    );
  }
}

class _PauseMarkPainter extends CustomPainter {
  final Animation<double> progress;

  const _PauseMarkPainter({required this.progress}) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress.value * 2 * math.pi;
    final shiftL = math.sin(phase) * 0.9;
    final shiftR = math.sin(phase + math.pi) * 0.9;

    final paint = Paint()
      ..color = const Color(0xFFD7D0EB)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final leftBar = Path()
      ..moveTo(size.width * 0.30, (size.height * 0.12) + shiftL)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.52,
        size.width * 0.30,
        (size.height * 0.88) + shiftL,
      );

    final rightBar = Path()
      ..moveTo(size.width * 0.70, (size.height * 0.14) + shiftR)
      ..quadraticBezierTo(
        size.width * 0.76,
        size.height * 0.50,
        size.width * 0.70,
        (size.height * 0.86) + shiftR,
      );

    canvas.drawPath(leftBar, paint);
    canvas.drawPath(rightBar, paint);
  }

  @override
  bool shouldRepaint(covariant _PauseMarkPainter oldDelegate) => false;
}
