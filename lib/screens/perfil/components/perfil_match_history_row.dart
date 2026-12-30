import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';

/// Linha individual de histórico de partida (`Last Plays`) no Perfil.
class PerfilMatchHistoryRow extends StatelessWidget {
  final ProfileMatchRecord record;

  const PerfilMatchHistoryRow({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = record.isVictory
        ? const Color(0xCC143B34)
        : const Color(0xCC3B172C);
    final borderColor = record.isVictory
        ? const Color(0x8833E8B2)
        : const Color(0x88FF788B);
    final tagColor = record.isVictory
        ? const Color(0xFF33E8B2)
        : const Color(0xFFFF6B81);
    final deltaColor = record.isVictory
        ? const Color(0xFF33E8B2)
        : const Color(0xFFFF8EA0);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62.w,
                height: 22.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tagColor,
                  borderRadius: AppRadius.sharpBorder,
                ),
                child: Text(
                  record.isVictory ? 'VITÓRIA' : 'DERROTA',
                  style: AppTypography.uiBold(
                    size: 10,
                    color: const Color(0xFF120B24),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      record.opponentName,
                      style: AppTypography.uiBold(
                        size: 11,
                        color: const Color(0xFFFFF9EE),
                      ).copyWith(height: 1.15),
                    ),
                    Text(
                      record.modeSummary,
                      style: AppTypography.uiBody(
                        size: 9,
                        color: const Color(0xFFCBBDF0),
                      ).copyWith(height: 1.15),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Text(
            record.deltaLabel,
            style: AppTypography.stat(size: 13, color: deltaColor),
          ),
        ],
      ),
    );
  }
}
