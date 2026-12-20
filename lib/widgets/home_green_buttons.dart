import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeGreenButtons extends StatelessWidget {
  
  final String text;
  final VoidCallback onTap;

  final double width;
  final double height;
  
  const HomeGreenButtons({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return 
    MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xff0A795C),
              Color(0xff12C295),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff12C295).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            onTap();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            // padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            // shape: RoundedRectangleBorder(
            //   borderRadius: BorderRadius.circular(30),
            // ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              // letterSpacing: 1.2,
            ),
          ),
        ),
      )

    );
  }
}