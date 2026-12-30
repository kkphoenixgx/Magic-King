import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Cartão numérico compacto de estatística pós-partida (`24 Dano Total`,
/// `3× DUBs`, `11 Cartas`).
class PostMatchStatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const PostMatchStatBox({
    super.key,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.r),
      decoration: BoxDecoration(
        color: const Color(0x99160E2E),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.stat(
                size: 16,
                color: valueColor,
              ),
            ),
          ),
          SizedBox(height: 2.r),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.uiBody(
                size: 8.5,
                color: const Color(0xFFB8A6E8),
              ).copyWith(height: 1.0),
            ),
          ),
        ],
      ),
    );
  }
}
