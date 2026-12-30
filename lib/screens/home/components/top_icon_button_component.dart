import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Botão quadrado compacto de ícone para atalhos da barra superior da Home.
class TopIconButtonComponent extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final bool showOnlineDot;
  final VoidCallback onTap;

  const TopIconButtonComponent({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.tooltip,
    required this.onTap,
    this.showOnlineDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 36.r,
            height: 36.r,
            child: Stack(
              children: [
                Container(
                  width: 36.r,
                  height: 36.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF322361),
                    borderRadius: AppRadius.sharpBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Icon(icon, size: 16.r, color: iconColor),
                ),
                if (showOnlineDot)
                  Positioned(
                    top: 3.r,
                    right: 4.r,
                    child: Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF33E8B2),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: AppStroke.hairline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
