import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Botão de atalho fixo do Reino (`Deck` ou `Loja`) na parte inferior da sidebar.
class SidebarRealmButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final LinearGradient gradient;
  final Widget trailing;
  final VoidCallback onTap;

  const SidebarRealmButton({
    super.key,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.gradient,
    required this.trailing,
    required this.onTap,
  });

  @override
  State<SidebarRealmButton> createState() => _SidebarRealmButtonState();
}

class _SidebarRealmButtonState extends State<SidebarRealmButton> {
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
          scale: _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: Container(
            height: 40.r,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: _isHovered ? 0.85 : 0.65),
                width: 1.1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x44000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(widget.icon, size: 16.r, color: widget.iconColor),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBold(
                            size: 13.5,
                            color: const Color(0xFFFFF9EE),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 6.w),
                widget.trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
