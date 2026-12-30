import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/missionsHub/missions_hub_screen.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';
import 'package:magic_king/screens/welcome/partials/card_background.dart';
import 'package:magic_king/widgets/bubble_button.dart';


class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _openAchievements(BuildContext context) async {
    final target = await Navigator.push<MissionJumpTarget>(
      context,
      MaterialPageRoute<MissionJumpTarget>(
        builder: (context) => const MissionsHubScreen(
          initialTab: MissionsHubTab.conquistas,
        ),
      ),
    );
    if (!context.mounted || target == null) return;

    final session = AppServices.instance.session;
    final navigator = Navigator.of(context);
    switch (target) {
      case MissionJumpTarget.classic:
        if (session.selectedFormat == MatchFormat.custom) {
          session.selectFormat(MatchFormat.normal);
        }
        session.selectMode(GameMode.classic);
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
        );
      case MissionJumpTarget.ranked:
        if (session.selectedFormat == MatchFormat.custom) {
          session.selectFormat(MatchFormat.normal);
        }
        session.selectMode(GameMode.ranked);
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
        );
      case MissionJumpTarget.story:
        session.selectMode(GameMode.story);
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
        );
      case MissionJumpTarget.deckComposer:
        navigator.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
        );
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const DeckComposerScreen()),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/purple_vangogh_bg.jpg',
              fit: BoxFit.cover,
              opacity: const AlwaysStoppedAnimation(0.35),
            ),
          ),
          const CardBackground(),

          Align(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 12.r,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/magic_king_logo.png',
                      width: 96.r,
                      height: 96.r,
                    )
                        .animate()
                        .fade(duration: 800.ms, curve: Curves.easeOut)
                        .scale(
                          delay: 200.ms,
                          duration: 600.ms,
                          curve: Curves.easeOutBack,
                        ),

                    SizedBox(height: 4.r),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(width: 24.r),
                        Text(
                          "Magic King",
                          style: GoogleFonts.rockSalt(
                            color: Colors.white,
                            fontSize: 34.r,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(width: 4.r),
                        Image.asset(
                          'assets/images/staffIcon.png',
                          width: 46.r,
                          height: 46.r,
                        ),
                      ],
                    )
                        .animate()
                        .fade(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack),

                    SizedBox(height: 12.r),

                    Bubblebutton(
                      text: "PLAY",
                      width: 185.w,
                      height: 44.r,
                      fontSize: 14.5.r,
                      borderRadius: 18.r,
                      borderWidth: 1.6,
                      bottomSpacing: 10.r,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => const HomeScreen(),
                          ),
                        );
                      },
                      details: [
                        Positioned(
                          top: 4.r,
                          right: 6.r,
                          child: Image.asset(
                            'assets/images/button_details/bubble_detail.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                        Positioned(
                          bottom: 3.r,
                          right: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                        Positioned(
                          bottom: 3.r,
                          left: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                      ],
                    ),
                    Bubblebutton(
                      text: "CONFIGURATIONS",
                      width: 222.w,
                      height: 44.r,
                      fontSize: 14.5.r,
                      borderRadius: 18.r,
                      borderWidth: 1.6,
                      bottomSpacing: 10.r,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ConfigurationsScreen(),
                          ),
                        );
                      },
                      details: [
                        Positioned(
                          bottom: 3.r,
                          right: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                        Positioned(
                          bottom: 3.r,
                          left: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                      ],
                    ),
                    Bubblebutton(
                      text: "ACHIEVEMENTS",
                      width: 260.w,
                      height: 44.r,
                      fontSize: 14.5.r,
                      borderRadius: 18.r,
                      borderWidth: 1.6,
                      bottomSpacing: 0,
                      onTap: () => _openAchievements(context),
                      details: [
                        Positioned(
                          top: 4.r,
                          right: 6.r,
                          child: Image.asset(
                            'assets/images/button_details/bubble_detail_circle.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                        Positioned(
                          bottom: 3.r,
                          right: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                        Positioned(
                          bottom: 3.r,
                          left: 4.r,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 16.r,
                            height: 16.r,
                          ),
                        ),
                      ],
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
