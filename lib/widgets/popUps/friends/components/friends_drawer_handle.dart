import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Puxador vertical translúcido ancorado na borda direita da Home para abrir
/// e recolher o `FriendsDrawer` sem sair do lobby (`07 - Fluxo MLBB · 01`).
class FriendsDrawerHandle extends StatefulWidget {
  final bool isOpen;
  final bool hasOnlineFriends;
  final VoidCallback onTap;

  const FriendsDrawerHandle({
    super.key,
    required this.isOpen,
    required this.hasOnlineFriends,
    required this.onTap,
  });

  @override
  State<FriendsDrawerHandle> createState() => _FriendsDrawerHandleState();
}

class _FriendsDrawerHandleState extends State<FriendsDrawerHandle> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.isOpen ? 'Fechar Amigos' : 'Abrir Amigos',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24.w,
            height: 62.r,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _isHovered
                    ? const [Color(0xEE2B1C54), Color(0xF5191038)]
                    : const [Color(0xD91E133D), Color(0xEB120A2A)],
              ),
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(10.r),
              ),
              border: Border.all(
                color: const Color(0x8863FFD0),
                width: AppStroke.hairline,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedRotation(
                  turns: widget.isOpen ? 0.0 : 0.5,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    AppIcons.chevronRight,
                    size: 13.r,
                    color: Colors.white,
                  ),
                ),
                if (widget.hasOnlineFriends) ...[
                  SizedBox(height: 5.r),
                  Container(
                    width: 6.r,
                    height: 6.r,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF33E8B2),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x8833E8B2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
