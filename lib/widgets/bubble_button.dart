import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Botão artesanal em estilo bolha usado na WelcomeScreen.
class Bubblebutton extends StatefulWidget {
  final String text;
  final double width;
  final double height;
  final double? fontSize;
  final double borderRadius;
  final double borderWidth;
  final double bottomSpacing;
  final VoidCallback onTap;
  final List<Widget> details;

  const Bubblebutton({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    this.fontSize,
    this.borderRadius = 18.0,
    this.borderWidth = 1.6,
    this.bottomSpacing = 10.0,
    required this.onTap,
    required this.details,
  });

  @override
  State<Bubblebutton> createState() => _BubblebuttonState();
}

class _BubblebuttonState extends State<Bubblebutton> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final resolvedFontSize = widget.fontSize ?? (widget.height * 0.34);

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
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.height * 0.36,
                    ),
                    decoration: BoxDecoration(
                      color: _isPressed
                          ? const Color(0xFFc70d8e).withValues(alpha: 0.92)
                          : (_isHovered
                              ? const Color(0xFFa60576).withValues(alpha: 0.88)
                              : const Color(0xFF8f0365).withValues(alpha: 0.84)),
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: Border.all(
                        color: Colors.white,
                        width: widget.borderWidth,
                      ),
                      boxShadow: (_isPressed || _isHovered)
                          ? [
                              BoxShadow(
                                color: const Color(0xFFc70d8e)
                                    .withValues(alpha: 0.5),
                                blurRadius: _isPressed ? 15 : 10,
                                spreadRadius: _isPressed ? 2 : 0,
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.text,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'ExcalidrawFont',
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: resolvedFontSize,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...widget.details,
                ],
              ),
            ),
          ),
        ),
        if (widget.bottomSpacing > 0) SizedBox(height: widget.bottomSpacing),
      ],
    ).animate().fade(duration: 400.ms).slideY(
          begin: 0.5,
          end: 0,
          curve: Curves.easeOutBack,
        );
  }
}