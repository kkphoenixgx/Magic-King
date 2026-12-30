import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/screens/home/components/currency_pill_component.dart';
import 'package:magic_king/screens/home/components/missions_top_cta_button.dart';
import 'package:magic_king/screens/home/components/profile_pill_component.dart';
import 'package:magic_king/screens/home/components/top_icon_button_component.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Partial da barra superior da Home (perfil à esquerda e economia + ações
/// rápidas à direita).
class HomeTopBarPartial extends StatelessWidget {
  final HomePlayerProfile profile;
  final String formattedDiamonds;
  final String formattedCoins;
  final int pendingMissionsCount;
  final VoidCallback onProfileTap;
  final VoidCallback onDiamondsTap;
  final VoidCallback onCoinsTap;
  final VoidCallback onFriendsTap;
  final VoidCallback onAchievementsTap;
  final VoidCallback onConfigTap;

  const HomeTopBarPartial({
    super.key,
    required this.profile,
    required this.formattedDiamonds,
    required this.formattedCoins,
    this.pendingMissionsCount = 3,
    required this.onProfileTap,
    required this.onDiamondsTap,
    required this.onCoinsTap,
    required this.onFriendsTap,
    required this.onAchievementsTap,
    required this.onConfigTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46.r,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ProfilePillComponent(profile: profile, onTap: onProfileTap),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CurrencyPillComponent(
                    assetPath: 'assets/images/diamond-icon.png',
                    iconWidth: 19.r,
                    iconHeight: 15.r,
                    value: formattedDiamonds,
                    plusBackground: const Color(0xFF54C2FF),
                    plusIconColor: const Color(0xFF120B24),
                    plusBorderColor: Colors.white.withValues(alpha: 0.20),
                    onTap: onDiamondsTap,
                  ),
                  SizedBox(width: 7.w),
                  CurrencyPillComponent(
                    assetPath: 'assets/images/coin-icon.png',
                    iconWidth: 18.w,
                    iconHeight: 18.w,
                    value: formattedCoins,
                    plusBackground: Colors.white.withValues(alpha: 0.13),
                    plusIconColor: Colors.white,
                    plusBorderColor: Colors.white.withValues(alpha: 0.40),
                    onTap: onCoinsTap,
                  ),
                  SizedBox(width: 7.w),
                  TopIconButtonComponent(
                    icon: AppIcons.friends,
                    iconColor: const Color(0xFFFFF6E3),
                    tooltip: 'Amigos',
                    showOnlineDot: profile.hasOnlineFriends,
                    onTap: onFriendsTap,
                  ),
                  SizedBox(width: 7.w),
                  MissionsTopCtaButton(
                    pendingCount: pendingMissionsCount,
                    onTap: onAchievementsTap,
                  ),
                  SizedBox(width: 7.w),
                  TopIconButtonComponent(
                    icon: AppIcons.settings,
                    iconColor: const Color(0xFFFFF6E3),
                    tooltip: 'Configurações',
                    onTap: onConfigTap,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
