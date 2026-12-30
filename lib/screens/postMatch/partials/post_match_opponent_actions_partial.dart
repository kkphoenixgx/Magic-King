import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';

/// Painel direito `ADVERSÁRIO DA PARTIDA` com atalhos sociais diretos:
/// `Adicionar Amigo`, `Ver Replay & Deck` e `Reportar Jogador`.
class PostMatchOpponentActionsPartial extends StatelessWidget {
  final PostMatchSummary summary;
  final bool friendRequestSent;
  final VoidCallback onAddFriend;
  final VoidCallback onInspectReplay;
  final VoidCallback onReportOpponent;

  const PostMatchOpponentActionsPartial({
    super.key,
    required this.summary,
    required this.friendRequestSent,
    required this.onAddFriend,
    required this.onInspectReplay,
    required this.onReportOpponent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xC2211442), Color(0xD9150C2B)],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ADVERSÁRIO DA PARTIDA',
                style: AppTypography.uiBold(
                  size: 9.5,
                  color: const Color(0xFFDF9EFF),
                ),
              ),
              SizedBox(height: 8.r),

              //? Cartão do adversário
              Container(
                padding: EdgeInsets.all(9.r),
                decoration: BoxDecoration(
                  color: const Color(0xB3191032),
                  borderRadius: BorderRadius.circular(9.r),
                  border: Border.all(
                    color: const Color(0x55FF8CA3),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34.r,
                      height: 34.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xCC2C1330),
                        borderRadius: BorderRadius.circular(7.r),
                        border: Border.all(
                          color: const Color(0xAAFF788B),
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        summary.opponentInitial,
                        style: AppTypography.sectionTitle(
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${summary.opponentName} ${summary.opponentTag}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.sectionTitle(
                              size: 14,
                              color: Colors.white,
                            ).copyWith(letterSpacing: 0.1),
                          ),
                          Text(
                            summary.opponentSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBody(
                              size: 9,
                              color: const Color(0xFFC4B6E3),
                            ).copyWith(height: 1.1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          //? 3 botões de ação rápida
          Column(
            children: [
              _OpponentActionTile(
                icon: friendRequestSent ? AppIcons.check : AppIcons.userPlus,
                label:
                    friendRequestSent ? 'Convite Enviado' : 'Adicionar Amigo',
                fillColor: const Color(0x4414B88A),
                borderColor: const Color(0x884DFFBE),
                accentColor: const Color(0xFF9EFFE0),
                trailing: Icon(
                  AppIcons.chevronRight,
                  size: 13.r,
                  color: const Color(0xFF9EFFE0),
                ),
                onTap: onAddFriend,
              ),
              SizedBox(height: 6.r),
              _OpponentActionTile(
                icon: AppIcons.eye,
                label: 'Ver Replay & Deck',
                fillColor: const Color(0x99251748),
                borderColor: const Color(0x55A68CFF),
                accentColor: const Color(0xFFE7DDFC),
                trailing: Icon(
                  AppIcons.chevronRight,
                  size: 13.r,
                  color: const Color(0xFFD8D0EC),
                ),
                onTap: onInspectReplay,
              ),
              SizedBox(height: 6.r),
              _OpponentActionTile(
                icon: AppIcons.flag,
                label: 'Reportar Jogador',
                fillColor: const Color(0x449E1A36),
                borderColor: const Color(0x88FF788B),
                accentColor: const Color(0xFFFFB8C6),
                trailing: Text(
                  'Conduta',
                  style: AppTypography.uiBold(
                    size: 8.5,
                    color: const Color(0xFFFF8CA3),
                  ),
                ),
                onTap: onReportOpponent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpponentActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color fillColor;
  final Color borderColor;
  final Color accentColor;
  final Widget trailing;
  final VoidCallback onTap;

  const _OpponentActionTile({
    required this.icon,
    required this.label,
    required this.fillColor,
    required this.borderColor,
    required this.accentColor,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 32.r,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: borderColor,
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 13.r, color: accentColor),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
