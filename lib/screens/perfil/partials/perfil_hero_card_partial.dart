import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/perfil/components/perfil_avatar_badge.dart';
import 'package:magic_king/screens/perfil/components/perfil_bio_box.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';

/// Partial superior do Perfil: identidade do duelista (avatar, nome, ID, Elo e Bio).
class PerfilHeroCardPartial extends StatelessWidget {
  final ProfileIdentity identity;
  final bool idCopied;
  final VoidCallback onCopyIdTap;
  final VoidCallback onEditBioTap;

  const PerfilHeroCardPartial({
    super.key,
    required this.identity,
    required this.idCopied,
    required this.onCopyIdTap,
    required this.onEditBioTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120.r,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: const Color(0xE6231747),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          PerfilAvatarBadge(level: identity.level),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              identity.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.uiBold(
                                size: 20,
                                color: const Color(0xFFFFF9EE),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: onCopyIdTap,
                              child: Container(
                                height: 24.r,
                                padding: EdgeInsets.symmetric(horizontal: 9.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF160E2E),
                                  borderRadius: AppRadius.sharpBorder,
                                  border: Border.all(
                                    color: idCopied
                                        ? const Color(0xFF33E8B2)
                                        : Colors.white.withValues(alpha: 0.53),
                                    width: AppStroke.bubble,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      idCopied
                                          ? 'ID COPIADO!'
                                          : 'ID ${identity.idCode}',
                                      style: AppTypography.bubbleButton(
                                        size: 11,
                                        color: idCopied
                                            ? const Color(0xFF33E8B2)
                                            : const Color(0xFFEAE4F8),
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    Icon(
                                      idCopied ? AppIcons.check : AppIcons.copy,
                                      size: 11.r,
                                      color: idCopied
                                          ? const Color(0xFF33E8B2)
                                          : const Color(0xFFFFE169),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      height: 28.r,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: const Color(0x3354C2FF),
                        borderRadius: AppRadius.sharpBorder,
                        border: Border.all(
                          color: const Color(0xFF8CE0FF),
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.ranked,
                            size: 12.r,
                            color: const Color(0xFFFFE169),
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            identity.eloLabel,
                            style: AppTypography.stat(
                              size: 11.5,
                              color: const Color(0xFFFFF9EE),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                PerfilBioBox(bio: identity.bio, onEditTap: onEditBioTap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
