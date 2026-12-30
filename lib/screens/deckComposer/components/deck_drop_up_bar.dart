import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Barra inferior unificada de 3 abas Drop-Up (`CARD TYPE ^` | `Elemento ^` | `EDITION ^`).
class DeckDropUpBar extends StatelessWidget {
  final DeckDropUpKind? openDropUp;
  final DeckCardType? selectedCardType;
  final String? selectedElement;
  final String? selectedEdition;
  final ValueChanged<DeckDropUpKind> onToggleDropUp;

  const DeckDropUpBar({
    super.key,
    required this.openDropUp,
    required this.selectedCardType,
    required this.selectedElement,
    required this.selectedEdition,
    required this.onToggleDropUp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38.r,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xE02E2059), Color(0xEB1B1238)],
        ),
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(
          color: const Color(0xA6FFFFFF),
          width: 1.1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Row(
          children: [
            Expanded(
              child: _DropUpTabButton(
                label: selectedCardType?.label ?? 'CARD TYPE',
                isOpen: openDropUp == DeckDropUpKind.cardType,
                hasFilter: selectedCardType != null,
                showRightDivider: true,
                onTap: () => onToggleDropUp(DeckDropUpKind.cardType),
              ),
            ),
            Expanded(
              child: _DropUpTabButton(
                label: selectedElement ?? 'Elemento',
                isOpen: openDropUp == DeckDropUpKind.element,
                hasFilter: selectedElement != null,
                showRightDivider: true,
                trailingBadges: _resolveElementTabBadges(selectedElement),
                onTap: () => onToggleDropUp(DeckDropUpKind.element),
              ),
            ),
            Expanded(
              child: _DropUpTabButton(
                label: selectedEdition ?? 'EDITION',
                isOpen: openDropUp == DeckDropUpKind.edition,
                hasFilter: selectedEdition != null,
                showRightDivider: false,
                onTap: () => onToggleDropUp(DeckDropUpKind.edition),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static List<String> _resolveElementTabBadges(String? selectedElement) {
    if (selectedElement == null) {
      return const [
        ElementAssets.fogo,
        ElementAssets.agua,
        ElementAssets.magico,
      ];
    }
    for (final option in DeckElementOption.all) {
      if (option.name == selectedElement) {
        return [option.assetPath];
      }
    }
    return const [ElementAssets.fogo, ElementAssets.agua, ElementAssets.magico];
  }
}

class _DropUpTabButton extends StatefulWidget {
  final String label;
  final bool isOpen;
  final bool hasFilter;
  final bool showRightDivider;
  final List<String> trailingBadges;
  final VoidCallback onTap;

  const _DropUpTabButton({
    required this.label,
    required this.isOpen,
    required this.hasFilter,
    required this.showRightDivider,
    this.trailingBadges = const [],
    required this.onTap,
  });

  @override
  State<_DropUpTabButton> createState() => _DropUpTabButtonState();
}

class _DropUpTabButtonState extends State<_DropUpTabButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.isOpen || widget.hasFilter;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: highlighted
                ? null
                : (_isHovered
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.transparent),
            gradient: highlighted
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            border: widget.showRightDivider
                ? Border(
                    right: BorderSide(
                      color: Colors.white.withValues(
                        alpha: highlighted ? 0.34 : 0.18,
                      ),
                      width: AppStroke.hairline,
                    ),
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
              if (widget.trailingBadges.isNotEmpty) ...[
                SizedBox(width: 4.w),
                ElementMedallionRow(
                  assetPaths: widget.trailingBadges,
                  size: 13.5,
                  gap: 2,
                ),
              ],
              SizedBox(width: 4.w),
              AnimatedRotation(
                turns: widget.isOpen ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: Icon(
                  AppIcons.chevronUp,
                  size: 12.r,
                  color: highlighted ? Colors.white : const Color(0xFFD8D0EC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
