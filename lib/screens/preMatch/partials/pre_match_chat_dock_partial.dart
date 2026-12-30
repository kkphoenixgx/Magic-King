import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Dock inferior da `Sala de Duelo`: chat rápido com chips (`Boa sorte!`,
/// `Pronto!`, `Só um seg...`) e CTA principal Bubble Magenta `INICIAR DUELO`.
class PreMatchChatDockPartial extends StatelessWidget {
  final String latestChatMessage;
  final List<String> quickChatPresets;
  final String ctaSubtitle;
  final ValueChanged<String> onSendQuickChat;
  final VoidCallback onStartDuel;

  const PreMatchChatDockPartial({
    super.key,
    required this.latestChatMessage,
    required this.quickChatPresets,
    required this.ctaSubtitle,
    required this.onSendQuickChat,
    required this.onStartDuel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54.r,
      child: Row(
        children: [
          //? Caixa de chat rápido
          Expanded(
            child: Container(
              height: 54.r,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.r),
              decoration: BoxDecoration(
                color: const Color(0xCC1B1034),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                  width: AppStroke.hairline,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          latestChatMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBody(
                            size: 9.5,
                            color: const Color(0xFFD8D0EC),
                          ).copyWith(height: 1.0),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0;
                                  i < quickChatPresets.length;
                                  i++) ...[
                                MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () =>
                                        onSendQuickChat(quickChatPresets[i]),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 2.5.r,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xCC2C1D54),
                                        borderRadius:
                                            BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.24),
                                          width: AppStroke.hairline,
                                        ),
                                      ),
                                      child: Text(
                                        quickChatPresets[i],
                                        style: AppTypography.bubbleButton(
                                          size: 9.5,
                                          color: const Color(0xFFEAE4F8),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (i < quickChatPresets.length - 1)
                                  SizedBox(width: 6.w),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => onSendQuickChat(quickChatPresets.first),
                      child: Container(
                        width: 30.r,
                        height: 30.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xCC2C1D54),
                          borderRadius: BorderRadius.circular(7.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.26),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Icon(
                          AppIcons.send,
                          size: 14.r,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),

          //? CTA Principal Bubble Magenta: INICIAR DUELO
          _StartDuelCtaButton(
            subtitle: ctaSubtitle,
            onTap: onStartDuel,
          ),
        ],
      ),
    );
  }
}

class _StartDuelCtaButton extends StatefulWidget {
  final String subtitle;
  final VoidCallback onTap;

  const _StartDuelCtaButton({
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_StartDuelCtaButton> createState() => _StartDuelCtaButtonState();
}

class _StartDuelCtaButtonState extends State<_StartDuelCtaButton> {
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
          scale: _isPressed ? 0.96 : (_isHovered ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutBack,
          child: SizedBox(
            width: 212.w,
            height: 54.r,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 212.w,
                  height: 54.r,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    gradient: AppColors.bubblePrimaryGradient,
                    borderRadius: AppRadius.buttonBorder,
                    border: Border.all(
                      color: AppColors.borderGlassWhite,
                      width: AppStroke.bubble,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.bubbleMagentaGlow,
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppIcons.classic,
                            size: 16.r,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'INICIAR DUELO',
                                style: AppTypography.bubbleButton(
                                  size: 16.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 8.5,
                          color: Colors.white.withValues(alpha: 0.90),
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned.fill(
                  child: BubbleHighlightsOverlay(
                    strokeWidth: 1.5,
                    inset: 4.5,
                    cornerSpan: 9.0,
                    pillSize: Size(8.5, 4.5),
                  ),
                ),
                Positioned.fill(
                  child: SketchyImpactTicksOverlay(
                    strokeWidth: 2.5,
                    isHovered: _isHovered,
                    isPressed: _isPressed,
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
