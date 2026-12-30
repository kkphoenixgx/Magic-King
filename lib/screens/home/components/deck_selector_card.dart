import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Componente de cartão seletor de Deck ativo exibido no dock inferior da Home.
class DeckSelectorCard extends StatefulWidget {
  final HomeDeckSummary deck;
  final VoidCallback onTap;

  const DeckSelectorCard({
    super.key,
    required this.deck,
    required this.onTap,
  });

  @override
  State<DeckSelectorCard> createState() => _DeckSelectorCardState();
}

class _DeckSelectorCardState extends State<DeckSelectorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: 258.w,
          height: 52.r,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 258.w,
                height: 52.r,
          padding: EdgeInsets.symmetric(horizontal: 9.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF2332361), Color(0xF5211542)],
            ),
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
                    Container(
                      width: 38.w,
                      height: 36.r,
                      decoration: BoxDecoration(
                        color: const Color(0xFF33E8B2),
                        borderRadius: AppRadius.sharpBorder,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: AppStroke.hairline,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppIcons.deck,
                            size: 12.w,
                            color: const Color(0xFF120B24),
                          ),
                          Text(
                            widget.deck.countBadge,
                            style: AppTypography.bubbleButton(
                              size: 10.5,
                              color: const Color(0xFF120B24),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.deck.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.uiBold(
                              size: 12,
                              color: const Color(0xFFFFF9EE),
                            ),
                          ),
                          Text(
                            widget.deck.archetype,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bubbleButton(
                              size: 9.5,
                              color: const Color(0xFFEAE4F8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 6.w),
                    ElementMedallionRow(
                      assetPaths: widget.deck.elementAssetPaths,
                      size: 16,
                      gap: 3.5,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 6.w),
              Container(
                width: 26.w,
                height: 26.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.40),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Icon(
                  AppIcons.chevronDown,
                  size: 14.w,
                  color: Colors.white,
                ),
              ),
            ],
          ),
              ),
              Positioned.fill(
                child: SketchyBorderOverlay(
                  radius: 8.r,
                  strokeWidth: 2.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
