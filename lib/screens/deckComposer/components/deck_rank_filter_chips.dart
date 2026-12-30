import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';

/// Seletor de raridade em duas linhas (`Bronze / Prata` e `Ouro / Platina / Rainbow`)
/// na barra lateral esquerda do Deck Composer.
class DeckRankFilterChips extends StatelessWidget {
  final DeckCardRank? selectedRank;
  final ValueChanged<DeckCardRank> onToggleRank;

  const DeckRankFilterChips({
    super.key,
    required this.selectedRank,
    required this.onToggleRank,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 22.r,
          child: Row(
            children: [
              Text(
                'Rank',
                style: AppTypography.uiBold(
                  size: 9,
                  color: const Color(0xFFC7C0DA),
                ),
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: _RankChip(
                  rank: DeckCardRank.bronze,
                  isSelected: selectedRank == DeckCardRank.bronze,
                  onTap: () => onToggleRank(DeckCardRank.bronze),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _RankChip(
                  rank: DeckCardRank.silver,
                  isSelected: selectedRank == DeckCardRank.silver,
                  onTap: () => onToggleRank(DeckCardRank.silver),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.r),
        SizedBox(
          height: 22.r,
          child: Row(
            children: [
              Expanded(
                child: _RankChip(
                  rank: DeckCardRank.gold,
                  isSelected: selectedRank == DeckCardRank.gold,
                  onTap: () => onToggleRank(DeckCardRank.gold),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _RankChip(
                  rank: DeckCardRank.platinum,
                  isSelected: selectedRank == DeckCardRank.platinum,
                  onTap: () => onToggleRank(DeckCardRank.platinum),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _RankChip(
                  rank: DeckCardRank.rainbow,
                  isSelected: selectedRank == DeckCardRank.rainbow,
                  onTap: () => onToggleRank(DeckCardRank.rainbow),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankChip extends StatefulWidget {
  final DeckCardRank rank;
  final bool isSelected;
  final VoidCallback onTap;

  const _RankChip({
    required this.rank,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_RankChip> createState() => _RankChipState();
}

class _RankChipState extends State<_RankChip> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          decoration: BoxDecoration(
            color: active
                ? null
                : const Color(0xB32B1D4A)
                    .withValues(alpha: _isHovered ? 0.88 : 0.70),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xCC8F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: active ? const Color(0xDDFFFFFF) : widget.rank.borderColor,
              width: active ? 1.1 : AppStroke.hairline,
            ),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x44C70D8E),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.rank.label,
              maxLines: 1,
              style: AppTypography.uiBold(
                size: 8.5,
                color: active ? Colors.white : widget.rank.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
