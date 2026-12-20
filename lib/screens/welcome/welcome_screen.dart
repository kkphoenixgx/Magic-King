import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:magic_king/screens/achievements/achievements_screen.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/welcome/partials/card_background.dart';
import 'package:magic_king/widgets/bubble_button.dart';


class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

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
                padding: EdgeInsets.all(20.0.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  
                  children: [
                    Transform.translate(
                      offset: Offset(0, -25.h),
                      child: 
                        Image.asset(
                          'assets/images/magic_king_logo.png',
                          width: 275.w,
                          height: 275.w,
                        ).animate().fade(duration: 800.ms, curve: Curves.easeOut).scale(delay: 200.ms, duration: 600.ms, curve: Curves.easeOutBack),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,

                      children: [
                        SizedBox(width: 70.w),
                        Text(
                          "Magic King",
                          style: GoogleFonts.rockSalt(
                            color: Colors.white,
                            fontSize: 80.h,
                            fontWeight: FontWeight.w800
                          )
                        ),

                        Image.asset(
                          'assets/images/staffIcon.png',
                          width: 150.w,
                          height: 150.w,
                        ) 
                      ],
                    ).animate().fade(delay: 600.ms, duration: 600.ms).slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack),
                    SizedBox(height: 25.h),

                    Bubblebutton(
                      text: "PLAY",
                      width: 300.w,
                      height: 75.h,
                      onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen() )); }, 
                      details: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/button_details/bubble_detail.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),

                      ]
                    ),
                    Bubblebutton(
                      text: "CONFIGURATIONS",
                      width: 350.w,
                      height: 75.h,
                      onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const ConfigurationsScreen() )); }, 
                      details: [
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),

                      ]
                    ),
                    Bubblebutton(
                      text: "ACHIEVEMENTS",
                      width: 400.w,
                      height: 75.h,
                      onTap: (){ 
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const AchievementsScreen() )); 
                      }, 
                      details: [
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/button_details/bubble_detail_circle.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-right-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Image.asset(
                            'assets/images/button_details/btn1-left-down.png',
                            width: 25.w,
                            height: 25.w,
                          )
                        ),

                      ]
                    ),
                  ]
                )
              )
            )
          ),
          
        ],
      ),
    );
  }
}
