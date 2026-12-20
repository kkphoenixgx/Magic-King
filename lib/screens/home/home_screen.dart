import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/screens/configurations/configurations_screen.dart';
import 'package:magic_king/screens/deckComposer/deck_composer_screen.dart';
import 'package:magic_king/screens/field/field_screen.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart'; 
import 'package:magic_king/screens/shop/shop_sceen.dart';
import 'package:magic_king/screens/story/story_screen.dart';
import 'package:magic_king/widgets/home_green_buttons.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final double btnHeight = 0.12.sh;
  final double btnWidth  = 0.1.sw;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 18, 13),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            color: const Color(0xFF011812),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HomeGreenButtons(text: "Classic", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const FieldScreen(mode: GameMode.classic) )); }),
                HomeGreenButtons(text: "Rank", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const FieldScreen(mode: GameMode.ranked) )); }),
                HomeGreenButtons(text: "Story", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const StoryScreen() )); }),
                HomeGreenButtons(text: "Shop", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const ShopSceen() )); }),                
                HomeGreenButtons(text: "Config", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const ConfigurationsScreen() )); }),
                HomeGreenButtons(text: "Deck", width: btnWidth, height: btnHeight, onTap: (){ Navigator.push(context, MaterialPageRoute(builder: (context) => const DeckComposerScreen() )); }),
              ]
            )
          ),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              
                JadeWaveWidget(
                  height: 0.45.sh,
                  children: [
                  
                    Positioned(
                      bottom: 30,
                      left: 20,
                      right: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xff24E5B2).withValues(alpha: 0.5)),
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.black.withValues(alpha: 0.3),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                          
                            Row(
                              children: [
                                const Icon(Icons.person, color: Colors.white, size: 24,),
                                const SizedBox(width: 8,),
                                Text("×12", style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),),
                              ],
                            ),
                          
                            Text("CUSTOM", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5),),
                          
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.white,),
                              onPressed: () { print("Adicionar modo customizado"); },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                    Positioned(
                      bottom: 8,
                      right: 10,
                      child: Row(
                        children: [
                          Text(
                            "RANKING",
                            style: TextStyle(color: Colors.white.withOpacity(0.7), fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(width: 5,),
                          Icon(Icons.content_cut, color: Colors.white.withOpacity(0.7), size: 16,),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      )
    );
  }
}