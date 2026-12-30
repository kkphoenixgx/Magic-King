import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/configurations/components/toggle_setting_tile.dart';

/// Partial direito da tela de Configurações (`GRÁFICOS, IDIOMA & CONTA`).
class GeneralSettingsPanelPartial extends StatelessWidget {
  final bool vanGoghAnimations;
  final bool confirmDubAction;
  final String selectedLanguage;
  final ValueChanged<bool> onVanGoghChanged;
  final ValueChanged<bool> onConfirmDubChanged;
  final VoidCallback onLanguageTap;
  final VoidCallback onCreditsTap;
  final VoidCallback onLogoutTap;

  const GeneralSettingsPanelPartial({
    super.key,
    required this.vanGoghAnimations,
    required this.confirmDubAction,
    required this.selectedLanguage,
    required this.onVanGoghChanged,
    required this.onConfirmDubChanged,
    required this.onLanguageTap,
    required this.onCreditsTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xE6231747),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'GRÁFICOS, IDIOMA & CONTA',
            style: AppTypography.uiBold(
              size: 14.5,
              color: const Color(0xFF54C2FF),
            ),
          ),
          ToggleSettingTile(
            title: 'Animações Van Gogh (60 FPS)',
            subtitle: 'Cartas flutuantes e partículas na tela',
            value: vanGoghAnimations,
            onChanged: onVanGoghChanged,
          ),
          ToggleSettingTile(
            title: 'Confirmar ação DUB',
            subtitle: 'Evita ativar aceleração do ciclo sem querer',
            value: confirmDubAction,
            onChanged: onConfirmDubChanged,
          ),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onLanguageTap,
              child: Container(
                height: 42.r,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E2059),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Idioma: $selectedLanguage',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 12,
                          color: const Color(0xFFFFF9EE),
                        ),
                      ),
                    ),
                    Icon(
                      AppIcons.chevronDown,
                      size: 15.r,
                      color: const Color(0xFFFFE169),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40.r,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onCreditsTap,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF322361),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Text(
                          'Créditos & Regras',
                          style: AppTypography.uiBold(
                            size: 11.5,
                            color: const Color(0xFFD7CAF5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onLogoutTap,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A1A34),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: const Color(0x88FF788B),
                            width: AppStroke.bubble,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              AppIcons.logOut,
                              size: 13.r,
                              color: const Color(0xFFFF9EAE),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Sair',
                              style: AppTypography.uiBold(
                                size: 11.5,
                                color: const Color(0xFFFF9EAE),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
