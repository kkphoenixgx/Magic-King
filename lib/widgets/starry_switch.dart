import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Switch tátil no estilo *Starry Bubble Glass* (usado em Configurações e
/// na criação de Sala Customizada).
class StarrySwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double width;
  final double height;

  const StarrySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 44,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    final knobSize = height - 8;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: width.r,
          height: height.r,
          padding: EdgeInsets.all(3.r),
          decoration: BoxDecoration(
            color: value ? const Color(0xFF33E8B2) : const Color(0xFF2E2059),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: AppStroke.hairline,
            ),
            boxShadow: value
                ? const [
                    BoxShadow(
                      color: Color(0x4433E8B2),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: knobSize.r,
              height: knobSize.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value
                    ? const Color(0xFFFFF9EE)
                    : const Color(0xFFB8A6E8),
                border: Border.all(
                  color: const Color(0xFF120B24),
                  width: 1.6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão fechar padronizado (`#FF6B81` quadrado suave) para todos os pop-ups
/// e modais do Magic King.
class StarryCloseButton extends StatefulWidget {
  final VoidCallback onTap;

  const StarryCloseButton({
    super.key,
    required this.onTap,
  });

  @override
  State<StarryCloseButton> createState() => _StarryCloseButtonState();
}

class _StarryCloseButtonState extends State<StarryCloseButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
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
          scale: _isPressed ? 0.92 : (_isHovered ? 1.06 : 1.0),
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: 30.r,
            height: 30.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B81),
              borderRadius: AppRadius.sharpBorder,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: AppStroke.hairline,
              ),
            ),
            child: Icon(
              AppIcons.close,
              size: 15.r,
              color: const Color(0xFF120B24),
            ),
          ),
        ),
      ),
    );
  }
}

/// Container base de pop-up/modal em Starry Bubble Glass com animação suave
/// de abertura (fade + scale outBack).
class StarryModalSurface extends StatelessWidget {
  final double width;
  final double? maxHeight;
  final LinearGradient gradient;
  final Color borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  const StarryModalSurface({
    super.key,
    required this.width,
    required this.child,
    this.maxHeight,
    this.gradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xF2281B4F), Color(0xFA191036)],
    ),
    this.borderColor = const Color(0x33FFFFFF),
    this.borderWidth = AppStroke.hairline,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.r),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width.w,
          maxHeight: (maxHeight ?? 368).r,
        ),
        child: Container(
          padding: padding ?? EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: borderColor,
              width: borderWidth,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xB3090514),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
