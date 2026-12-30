import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/components/sidebar_brand_header.dart';
import 'package:magic_king/screens/home/components/sidebar_mode_button.dart';
import 'package:magic_king/screens/home/components/sidebar_pause_divider.dart';
import 'package:magic_king/screens/home/components/sidebar_realm_button.dart';

/// Partial da barra lateral fixa da Home (compondo marca, modos e atalhos).
class HomeSidebarPartial extends StatelessWidget {
  final GameMode selectedMode;
  final String deckCountBadge;
  final bool hasShopHighlight;
  final ValueChanged<GameMode> onModeSelected;
  final VoidCallback onDeckTap;
  final VoidCallback onShopTap;

  const HomeSidebarPartial({
    super.key,
    required this.selectedMode,
    required this.deckCountBadge,
    required this.onModeSelected,
    required this.onDeckTap,
    required this.onShopTap,
    this.hasShopHighlight = false,
  });

  static const List<({GameMode mode, String label, IconData icon})> _modeItems =
      [
    (mode: GameMode.classic, label: 'Classic', icon: AppIcons.classic),
    (mode: GameMode.story, label: 'Story', icon: AppIcons.story),
    (mode: GameMode.ranked, label: 'Rank', icon: AppIcons.ranked),
    (mode: GameMode.custom, label: 'Custom', icon: AppIcons.custom),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xEB231747), Color(0xF2191036)],
        ),
        border: Border(
          right: BorderSide(
            color: Colors.white.withValues(alpha: 0.20),
            width: 2.0,
          ),
        ),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 186.w,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.r, 12.w, 10.r),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SidebarBrandHeader(),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < _modeItems.length; i++) ...[
                      SidebarModeButton(
                        mode: _modeItems[i].mode,
                        label: _modeItems[i].label,
                        icon: _modeItems[i].icon,
                        isSelected: selectedMode == _modeItems[i].mode,
                        onTap: () => onModeSelected(_modeItems[i].mode),
                      ),
                      if (i < _modeItems.length - 1) SizedBox(height: 6.r),
                    ],
                  ],
                ),
                const SidebarPauseDivider(),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SidebarRealmButton(
                      label: 'Deck',
                      icon: AppIcons.deck,
                      iconColor: const Color(0xFFFFF9EE),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFCF42A3), Color(0xFF9E2178)],
                      ),
                      trailing: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.r,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF33E8B2),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Text(
                          deckCountBadge,
                          style: AppTypography.bubbleButton(
                            size: 11,
                            color: const Color(0xFF120B24),
                          ),
                        ),
                      ),
                      onTap: onDeckTap,
                    ),
                    SizedBox(height: 6.r),
                    SidebarRealmButton(
                      label: 'Loja',
                      icon: AppIcons.shop,
                      iconColor: const Color(0xFFFFE169),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF643DA6), Color(0xFF46287D)],
                      ),
                      trailing: Container(
                        width: 11.r,
                        height: 11.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasShopHighlight
                              ? const Color(0xFFFFE169)
                              : Colors.white.withValues(alpha: 0.12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.33),
                            width: AppStroke.hairline,
                          ),
                        ),
                      ),
                      onTap: onShopTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
