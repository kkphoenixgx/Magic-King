import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Avatar circular do duelista com coroa central, anel orbital tracejado em
/// rotação suave e badge de nível.
class PerfilAvatarBadge extends StatefulWidget {
  final int level;

  const PerfilAvatarBadge({
    super.key,
    required this.level,
  });

  @override
  State<PerfilAvatarBadge> createState() => _PerfilAvatarBadgeState();
}

class _PerfilAvatarBadgeState extends State<PerfilAvatarBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84.r,
      height: 84.r,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          //? Anel orbital sutil girando em volta do avatar
          IgnorePointer(
            child: OverflowBox(
              maxWidth: 96.r,
              maxHeight: 96.r,
              child: RepaintBoundary(
                child: RotationTransition(
                  turns: _orbitController,
                  child: CustomPaint(
                    size: Size(94.r, 94.r),
                    painter: const _AvatarOrbitRingPainter(),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 82.r,
            height: 82.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xE624193D),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.53),
                width: AppStroke.bubble,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4454C2FF),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/magic_king_logo.png',
              width: 54.r,
              height: 54.r,
              fit: BoxFit.contain,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 30.r,
              height: 20.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B81),
                borderRadius: AppRadius.sharpBorder,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.20),
                  width: AppStroke.hairline,
                ),
              ),
              child: Text(
                '${widget.level}',
                style: AppTypography.stat(
                  size: 11,
                  color: const Color(0xFFFFF9EE),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarOrbitRingPainter extends CustomPainter {
  const _AvatarOrbitRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x6654C2FF)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const dashes = 18;
    const sweep = (2 * math.pi) / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.48,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarOrbitRingPainter oldDelegate) => false;
}
