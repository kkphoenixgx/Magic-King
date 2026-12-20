import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:magic_king/widgets/card.dart';
import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardBackground extends StatefulWidget{
  const CardBackground({super.key});
  @override
  State<StatefulWidget> createState() => _CardBackgroundState();
}

class _CardBackgroundState extends State<CardBackground> with SingleTickerProviderStateMixin {

  final int columns = 9;
  final int cardInColumns = 15;
  final List<double> columnsSpeed = const [0.8, 0.6, 0.8, 0.5, 0.8, 1.0, 0.7, 0.9, 0.9];
  
  double get bricksOffset => 215.0.h;
  double get verticalColumnGap => 40.0.h;
  double get horizontalGap => 230.0.h;


  late Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier(0.0);

  @override
  void initState() {
    super.initState();

    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMilliseconds / 1000.0;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }




  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi/-4,
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        
        child: Row( 
          mainAxisAlignment: MainAxisAlignment.center, 
          
          children: [
            for (int i = 0; i < columns; i++)
              Align(
                widthFactor: 1,
                child: ValueListenableBuilder<double>(
                  valueListenable: _time,
                  builder: (context, timeValue, child) {

                    double scrollOffset = _time.value * columnsSpeed[i % columnsSpeed.length] * 40;

                    double totalCardStride = 350.0.h + (verticalColumnGap * 2);
                    double loopedOffset = scrollOffset % totalCardStride;

                    double brickShift = (i % 2 != 0) ? bricksOffset : 0.0;

                    return Transform.translate(
                      offset: Offset(0, brickShift + loopedOffset), 
                      child: child
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int j = 0; j < cardInColumns; j++)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: verticalColumnGap, horizontal: 0.0), 
                          child: GameCard(width: horizontalGap),
                          // child: Container(color: Colors.red, child: GameCard(width: horizontalGap) ),
                        )

                    ]
                  )
                )
              )
          ]
        ),
      )
    );
  }

}