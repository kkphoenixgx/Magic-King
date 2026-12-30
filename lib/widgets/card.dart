import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameCard extends StatelessWidget {
  final double width;

  const GameCard({
    super.key,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round().clamp(96, 341);

    return RepaintBoundary(
      child: Image.asset(
        'assets/images/welcome_card.png',
        width: width,
        height: 134.h,
        cacheWidth: cacheWidth,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
