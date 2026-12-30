import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Item individual da lista `Meus decks` com destaque *Jade Glass* quando ativo.
class SavedDeckListTile extends StatefulWidget {
  final SavedDeckEntry deck;
  final bool isSelected;
  final VoidCallback onTap;

  const SavedDeckListTile({
    super.key,
    required this.deck,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<SavedDeckListTile> createState() => _SavedDeckListTileState();
}

class _SavedDeckListTileState extends State<SavedDeckListTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOutCubic,
              height: (active ? 28 : 25).r,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            color: active
                ? null
                : Color(_isHovered ? 0xCC2E2052 : 0xB324193D),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x5214B88A), Color(0x380A5C48)],
                  )
                : null,
            borderRadius: BorderRadius.circular(7.r),
            border: Border.all(
              color: active
                  ? const Color(0xCC4DFFBE)
                  : Colors.white.withValues(alpha: _isHovered ? 0.30 : 0.17),
              width: active ? AppStroke.bubble : AppStroke.hairline,
            ),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x3324E5B2),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.deck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: active
                      ? AppTypography.uiBold(size: 10, color: Colors.white)
                      : AppTypography.uiBody(
                          size: 9.5,
                          color: const Color(0xFFD8D0EC),
                        ).copyWith(height: 1.0),
                ),
              ),
              SizedBox(width: 4.w),
              ElementMedallionBadge(
                assetPath: widget.deck.elementAssetPath,
                size: 14.5,
                showGlow: active,
                glowColor: const Color(0x664DFFBE),
                borderWidth: 1.0,
              ),
              SizedBox(width: 4.w),
              Text(
                '×${widget.deck.cardIds.length}',
                style: AppTypography.bubbleButton(
                  size: active ? 9.5 : 9,
                  color: active
                      ? const Color(0xFF66FFCC)
                      : const Color(0xFFA698CC),
                ),
              ),
            ],
          ),
            ),
            if (active)
              Positioned.fill(
                child: SketchyBorderOverlay(
                  radius: 7.r,
                  strokeWidth: 2.0,
                  doubleStroke: false,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
