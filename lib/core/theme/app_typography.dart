import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/theme/app_colors.dart';

/// Sistema tipográfico oficial do Magic King (escala 915×412 via `flutter_screenutil`).
///
/// - **Rock Salt:** exclusivo do logo `"Magic King"`.
/// - **Philosopher Bold:** títulos de telas, modos e cabeçalhos.
/// - **Excalifont (`ExcalidrawFont`):** assinatura dos Bubblebuttons e badges artesanais.
/// - **Space Grotesk:** UI, menus, descrições, filtros e números legíveis.
abstract final class AppTypography {
  static const String excalifontFamily = 'ExcalidrawFont';

  /// Logo principal `"Magic King"` (Welcome & Sidebar).
  static TextStyle brandLogo({double size = 34, Color color = AppColors.textPrimary}) {
    return GoogleFonts.rockSalt(
      fontSize: size.sp,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  /// Títulos de modo na Home (ex.: `DUELO CLÁSSICO`, `ARENA RANQUEADA`).
  static TextStyle heroTitle({double size = 31, Color color = AppColors.textPrimary}) {
    return GoogleFonts.philosopher(
      fontSize: size.sp,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: color,
    );
  }

  /// Cabeçalhos de telas e modais (ex.: `PERFIL DO DUELISTA`, `RANKING GLOBAL`).
  static TextStyle sectionTitle({double size = 18, Color color = AppColors.textPrimary}) {
    return GoogleFonts.philosopher(
      fontSize: size.sp,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.0,
      color: color,
    );
  }

  /// Texto de botões estilo Bubble (`JOGAR`, `PLAY`, `RANKING`, `CUSTOM`).
  static TextStyle bubbleButton({double size = 19, Color color = AppColors.textPrimary}) {
    return TextStyle(
      fontFamily: excalifontFamily,
      fontSize: size.sp,
      fontWeight: FontWeight.w400,
      color: color,
    );
  }

  /// Rótulos de UI, abas da sidebar e nomes em negrito.
  static TextStyle uiBold({double size = 13, Color color = AppColors.textPrimary}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size.sp,
      fontWeight: FontWeight.w700,
      color: color,
    );
  }

  /// Descrições, subtítulos e corpo de texto.
  static TextStyle uiBody({double size = 12, Color color = AppColors.textSecondary}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size.sp,
      fontWeight: FontWeight.w500,
      height: 1.4,
      color: color,
    );
  }

  /// Números e estatísticas (`340`, `4,850`, `1,420 LP`) com largura tabular.
  static TextStyle stat({double size = 13.5, Color color = AppColors.textPrimary}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size.sp,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color,
    );
  }
}
