import 'package:flutter/material.dart';
import 'package:magic_king/core/theme/app_colors.dart';
import 'package:magic_king/core/theme/app_radius.dart';
import 'package:magic_king/core/theme/app_tokens.dart';

export 'app_colors.dart';
export 'app_radius.dart';
export 'app_tokens.dart';
export 'app_typography.dart';

/// Tema global do Magic King pronto para plugar no `MaterialApp`.
abstract final class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgStarryBase,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.bubbleMagenta,
        secondary: AppTokenColors.modeClassicGreen,
        surface: AppColors.surfaceGlassDark,
        onPrimary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceGlassPanel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(
            color: AppColors.borderSubtle,
            width: AppStroke.hairline,
          ),
        ),
      ),
    );
  }
}
