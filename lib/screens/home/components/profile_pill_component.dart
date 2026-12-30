import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Componente de pílula de perfil do jogador (avatar, nível, nome, tag e XP).
class ProfilePillComponent extends StatelessWidget {
  final HomePlayerProfile profile;
  final VoidCallback onTap;

  const ProfilePillComponent({
    super.key,
    required this.profile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44.r,
          padding: EdgeInsets.only(left: 5.w, right: 14.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xF0332361),
                Color(0xF5221645),
              ],
            ),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36.w,
                height: 36.w,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 34.w,
                      height: 34.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xE624193D),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.53),
                          width: AppStroke.bubble,
                        ),
                      ),
                      child: Image.asset(
                        'assets/images/magic_king_logo.png',
                        width: 23.w,
                        height: 23.w,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned(
                      right: -1.w,
                      bottom: -1.r,
                      child: Container(
                        width: 19.r,
                        height: 15.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B81),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Text(
                          '${profile.level}',
                          style: AppTypography.stat(
                            size: 9,
                            color: const Color(0xFFFFF9EE),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 9.w),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.name,
                        style: AppTypography.uiBold(
                          size: 12.5,
                          color: const Color(0xFFFFF9EE),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        profile.tag,
                        style: AppTypography.bubbleButton(
                          size: 9.5,
                          color: const Color(0xFFEAE4F8),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.r),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 96.w,
                        height: 10.r,
                        padding: EdgeInsets.all(1.5.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF160E2E),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: profile.xpProgress.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: AppColors.progressGradient,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'XP',
                        style: AppTypography.uiBold(
                          size: 9,
                          color: const Color(0xFFD7CAF5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
