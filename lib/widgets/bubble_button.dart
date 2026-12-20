import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Bubblebutton extends StatefulWidget {
  final String text;
  final double width;
  final double height;
  final VoidCallback onTap;
  final List<Widget> details;
    
  const Bubblebutton({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    required this.onTap,
    required this.details
  });

  @override
  State<Bubblebutton> createState() => _BubblebuttonState();
}

class _BubblebuttonState extends State<Bubblebutton> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context){

    const space = 15.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,

      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) {
              setState(() => _isPressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => _isPressed = false),
            child: AnimatedScale(
              scale: _isPressed ? 1.05 : (_isHovered ? 1.02 : 1.0),
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOutBack,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    width: widget.width,
                    height: widget.height,
                    decoration: BoxDecoration(
                      color: _isPressed 
                          ? const Color(0xFFc70d8e).withValues(alpha: 0.9) 
                          : (_isHovered 
                              ? const Color(0xFFa60576).withValues(alpha: 0.85)
                              : const Color(0xFF8f0365).withValues(alpha: 0.8)),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white, width: 1),
                      boxShadow: (_isPressed || _isHovered) ? [
                        BoxShadow(
                          color: const Color(0xFFc70d8e).withValues(alpha: 0.5),
                          blurRadius: _isPressed ? 15 : 10,
                          spreadRadius: _isPressed ? 2 : 0,
                        )
                      ] : [],
                    ),
                    child: 
                      Center(child: Text(
                          widget.text,
                          style: TextStyle(
                            fontFamily: 'ExcalidrawFont',
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20.h
                          ),
                        )
                      ),
                  ),
                
                  ...widget.details,
                ]
              )
            )
          )
        ),
        const SizedBox(height: space)
      ]
    ).animate().fade(duration: 400.ms).slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack);
  }
}