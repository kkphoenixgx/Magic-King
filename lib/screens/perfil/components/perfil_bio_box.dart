import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Caixa interativa de Bio exibida no cartão de identidade do Perfil.
class PerfilBioBox extends StatelessWidget {
  final String bio;
  final VoidCallback onEditTap;

  const PerfilBioBox({
    super.key,
    required this.bio,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onEditTap,
        child: Container(
          height: 52.r,
          padding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 6.r,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF160E2E),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: const Color(0xFF39286B),
              width: 1.6,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BIO',
                      style: AppTypography.uiBold(
                        size: 9,
                        color: const Color(0xFF33E8B2),
                      ),
                    ),
                    SizedBox(height: 2.r),
                    Text(
                      '"$bio"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bubbleButton(
                        size: 11.5,
                        color: const Color(0xFFE7DDFC),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                AppIcons.pencil,
                size: 14.r,
                color: const Color(0xFFB8A6E8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
