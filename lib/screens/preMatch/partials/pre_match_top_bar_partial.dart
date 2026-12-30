import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/excalidraw_heart_icon.dart';

/// Cabeçalho da `Sala de Duelo`: Voltar, Coroa, título, badge do modo e
/// código da sala copiável (`#MK-7492`).
class PreMatchTopBarPartial extends StatelessWidget {
  final String modeBadgeLabel;
  final MatchFormat? matchFormat;
  final String roomCode;
  final bool roomCodeCopied;
  final VoidCallback onBack;
  final VoidCallback onCopyCode;

  const PreMatchTopBarPartial({
    super.key,
    required this.modeBadgeLabel,
    this.matchFormat,
    required this.roomCode,
    required this.roomCodeCopied,
    required this.onBack,
    required this.onCopyCode,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: 'Voltar',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onBack,
                      child: Container(
                        width: 28.r,
                        height: 28.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xCC281B4F),
                          borderRadius: BorderRadius.circular(7.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.30),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Icon(
                          AppIcons.arrowLeft,
                          size: 14.r,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Image.asset(
                  'assets/images/magic_king_logo.png',
                  width: 20.r,
                  height: 20.r,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Sala de Duelo',
                  style: AppTypography.sectionTitle(
                    size: 17,
                    color: Colors.white,
                  ).copyWith(letterSpacing: 0.2),
                ),
                SizedBox(width: 10.w),
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 3.5.r,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x44D93B58),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: const Color(0x99FF8CA3),
                        width: AppStroke.hairline,
                      ),
                    ),
                    child: matchFormat != null
                        ? FormatSpecRow(
                            prefix: modeBadgeLabel,
                            cardCount: matchFormat!.cardCount,
                            playerHp: matchFormat!.playerHp,
                            heartSize: 11,
                            heartGap: 2.5,
                            textStyle: AppTypography.uiBold(
                              size: 9,
                              color: const Color(0xFFFFD8E0),
                            ),
                          )
                        : Text(
                            modeBadgeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBold(
                              size: 9,
                              color: const Color(0xFFFFD8E0),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onCopyCode,
              child: Container(
                height: 28.r,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  color: const Color(0xCC211440),
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: roomCodeCopied
                        ? const Color(0xCC63FFD0)
                        : Colors.white.withValues(alpha: 0.24),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      roomCodeCopied ? 'Copiado! ' : 'Sala: ',
                      style: AppTypography.uiBody(
                        size: 9.5,
                        color: const Color(0xFFB8A6E8),
                      ).copyWith(height: 1.0),
                    ),
                    Text(
                      roomCode,
                      style: AppTypography.bubbleButton(
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      AppIcons.copy,
                      size: 11.r,
                      color: const Color(0xFF63FFD0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
