import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_tokens.dart';

/// Raios de borda, espessuras e espaçamentos do Magic King (base 4/8px · 915×412).
abstract final class AppRadius {
  static double get sharp => AppTokenNumbers.radiusSharp.r; // 6
  static double get button => AppTokenNumbers.radiusBtn.r; // 9
  static double get card => AppTokenNumbers.radiusCard.r; // 10
  static double get modal => AppTokenNumbers.radiusModal.r; // 12

  static BorderRadius get sharpBorder => BorderRadius.circular(sharp);
  static BorderRadius get buttonBorder => BorderRadius.circular(button);
  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get modalBorder => BorderRadius.circular(modal);
}

abstract final class AppStroke {
  static const double hairline = AppTokenNumbers.strokeHairline; // 1.0
  static const double bubble = AppTokenNumbers.strokeBubble; // 1.2
  static const double wave = AppTokenNumbers.strokeWave; // 2.0
}

abstract final class AppSpacing {
  static double get xs => AppTokenNumbers.spaceXs.w; // 4
  static double get sm => AppTokenNumbers.spaceSm.w; // 8
  static double get md => AppTokenNumbers.spaceMd.w; // 12
  static double get lg => AppTokenNumbers.spaceLg.w; // 16
  static double get xl => AppTokenNumbers.spaceXl.w; // 24

  /// SafeArea padrão em Mobile Landscape (`915×412`).
  static EdgeInsets get screenPadding => EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 12.h,
      );
}
