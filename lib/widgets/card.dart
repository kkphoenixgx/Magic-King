import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GameCard extends StatelessWidget {
  final double width;

  const GameCard({
    super.key,
    required this.width
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/welcome_card.png',
      width: width,
      height: 350.h,
    );
  }
}