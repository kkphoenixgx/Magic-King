import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';

/// Seletor dos 4 modos de capacidade do deck (`Bullet 12c`, `Rapid 20c`,
/// `Normal 25c`, `Custom 40c`).
class DeckModeSelectorRow extends StatelessWidget {
  final DeckFormatMode activeMode;
  final ValueChanged<DeckFormatMode> onSelectMode;

  const DeckModeSelectorRow({
    super.key,
    required this.activeMode,
    required this.onSelectMode,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28.r,
      child: Row(
        children: [
          for (var i = 0; i < DeckFormatMode.values.length; i++) ...[
            Expanded(
              child: _DeckModeTab(
                mode: DeckFormatMode.values[i],
                isSelected: activeMode == DeckFormatMode.values[i],
                onTap: () => onSelectMode(DeckFormatMode.values[i]),
              ),
            ),
            if (i < DeckFormatMode.values.length - 1) SizedBox(width: 4.w),
          ],
        ],
      ),
    );
  }
}

class _DeckModeTab extends StatefulWidget {
  final DeckFormatMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _DeckModeTab({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_DeckModeTab> createState() => _DeckModeTabState();
}

class _DeckModeTabState extends State<_DeckModeTab> {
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
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.r),
          decoration: BoxDecoration(
            color: active
                ? null
                : Color(_isHovered ? 0xCC1E143B : 0xB3120B24),
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: active
                  ? const Color(0xDDFFFFFF)
                  : Colors.white.withValues(alpha: _isHovered ? 0.30 : 0.18),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.mode.label,
                  maxLines: 1,
                  style: AppTypography.uiBold(
                    size: 8.5,
                    color: active ? Colors.white : const Color(0xFFD8D0EC),
                  ).copyWith(height: 1.05),
                ),
                Text(
                  widget.mode.capacityShortLabel,
                  maxLines: 1,
                  style: AppTypography.bubbleButton(
                    size: 7.5,
                    color: active
                        ? const Color(0xFFFFD6F3)
                        : const Color(0xFF8B81A8),
                  ).copyWith(height: 1.05),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Seletor compacto do modo de jogo vinculado ao deck (`Classic / Ranked / Custom / Story`).
class DeckGameModeSelectorRow extends StatelessWidget {
  final GameMode activeGameMode;
  final ValueChanged<GameMode> onSelectGameMode;

  static const List<GameMode> _orderedModes = [
    GameMode.classic,
    GameMode.ranked,
    GameMode.custom,
    GameMode.story,
  ];

  const DeckGameModeSelectorRow({
    super.key,
    required this.activeGameMode,
    required this.onSelectGameMode,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20.r,
      child: Row(
        children: [
          for (var i = 0; i < _orderedModes.length; i++) ...[
            Expanded(
              child: _DeckGameModeChip(
                mode: _orderedModes[i],
                isSelected: activeGameMode == _orderedModes[i],
                onTap: () => onSelectGameMode(_orderedModes[i]),
              ),
            ),
            if (i < _orderedModes.length - 1) SizedBox(width: 4.w),
          ],
        ],
      ),
    );
  }
}

class _DeckGameModeChip extends StatefulWidget {
  final GameMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _DeckGameModeChip({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_DeckGameModeChip> createState() => _DeckGameModeChipState();
}

class _DeckGameModeChipState extends State<_DeckGameModeChip> {
  bool _isHovered = false;

  String get _label => switch (widget.mode) {
        GameMode.classic => 'Classic',
        GameMode.ranked => 'Ranked',
        GameMode.custom => 'Custom',
        GameMode.story => 'Story',
      };

  IconData get _icon => switch (widget.mode) {
        GameMode.classic => AppIcons.classic,
        GameMode.ranked => AppIcons.ranked,
        GameMode.custom => AppIcons.custom,
        GameMode.story => AppIcons.story,
      };

  Color get _accent => switch (widget.mode) {
        GameMode.classic => const Color(0xFF33E8B2),
        GameMode.ranked => const Color(0xFFFFE169),
        GameMode.custom => const Color(0xFF54C2FF),
        GameMode.story => const Color(0xFFDF9EFF),
      };

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected;
    final accent = _accent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        key: ValueKey<String>('deck_game_mode_${widget.mode.name}'),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? accent.withValues(alpha: 0.24)
                : Color(_isHovered ? 0xCC1E143B : 0xA6120B24),
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: active
                  ? accent.withValues(alpha: 0.90)
                  : Colors.white.withValues(alpha: _isHovered ? 0.30 : 0.16),
              width: active ? 1.05 : AppStroke.hairline,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.32),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _icon,
                  size: 8.5.r,
                  color: active ? accent : const Color(0xFFA698CC),
                ),
                SizedBox(width: 2.5.w),
                Text(
                  _label,
                  maxLines: 1,
                  style: AppTypography.uiBold(
                    size: 7.5,
                    color: active ? Colors.white : const Color(0xFFD8D0EC),
                  ).copyWith(height: 1.0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
