import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/services/home_service.dart';
import 'package:magic_king/widgets/excalidraw_heart_icon.dart';
import 'package:magic_king/widgets/popUps/selectMode/services/select_mode_pop_up_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Pop-up de Seleção de Modo & Deck (`06 · Pop-ups, Modais e Selects — Bloco 2`).
///
/// Depende exclusivamente da interface [ISelectModePopUpService].
class SelectModePopUp extends StatefulWidget {
  final ISelectModePopUpService? service;
  final ValueChanged<SelectModeResult>? onConfirm;
  final VoidCallback? onCreateDeck;

  const SelectModePopUp({
    super.key,
    this.service,
    this.onConfirm,
    this.onCreateDeck,
  });

  @override
  State<SelectModePopUp> createState() => _SelectModePopUpState();
}

class _SelectModePopUpState extends State<SelectModePopUp> {
  late final ISelectModePopUpService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? SelectModePopUpService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _handleConfirm() {
    final result = _service.buildResult();
    Navigator.of(context).pop(result);
    widget.onConfirm?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 440,
      maxHeight: 356,
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //? Header
              SizedBox(
                height: 32.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'SELECIONAR MODO & DECK',
                          style: AppTypography.sectionTitle(
                            size: 18,
                            color: const Color(0xFFEAE4F8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    StarryCloseButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              //? Par Classic / Ranked
              SizedBox(
                height: 108.r,
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeOptionCard(
                        title: 'CLASSIC',
                        description:
                            'Duelo livre nos 5 Dados sem arriscar pontos de liga.',
                        footer: 'Bullet · Rapid · Normal',
                        isSelected: _service.selectedMode == GameMode.classic,
                        accentColor: const Color(0xFF33E8B2),
                        activeBorderColor: const Color(0xFF6EFFD0),
                        activeGradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x4D33E8B2), Color(0x33129E74)],
                        ),
                        onTap: () => _service.selectMode(GameMode.classic),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _ModeOptionCard(
                        title: 'RANKED',
                        description:
                            'Dispute LP e suba no Ranking da Temporada!',
                        footer: _service.rankedLpLabel,
                        badgeLabel: _service.rankedDivisionLabel,
                        isSelected: _service.selectedMode == GameMode.ranked,
                        accentColor: const Color(0xFF54C2FF),
                        activeBorderColor: const Color(0xFF8CE0FF),
                        activeGradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x4D54C2FF), Color(0x33185499)],
                        ),
                        onTap: () => _service.selectMode(GameMode.ranked),
                      ),
                    ),
                  ],
                ),
              ),

              //? Formatos Bullet / Rapid / Normal
              SizedBox(
                height: 34.r,
                child: Row(
                  children: [
                    for (var i = 0; i < HomeMatchFormat.values.length; i++) ...[
                      Expanded(
                        child: _FormatChip(
                          format: HomeMatchFormat.values[i],
                          beatTrigger: _service.selectedMode,
                          isSelected:
                              _service.selectedFormat == HomeMatchFormat.values[i],
                          onTap: () =>
                              _service.selectFormat(HomeMatchFormat.values[i]),
                        ),
                      ),
                      if (i < HomeMatchFormat.values.length - 1)
                        SizedBox(width: 8.w),
                    ],
                  ],
                ),
              ),

              //? Faixa de seleção de Deck ativo
              Container(
                height: 82.r,
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF160E2E),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: const Color(0xFF39286B),
                    width: 1.6,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ESCOLHER DECK ATIVO (DECKS)',
                      style: AppTypography.uiBold(
                        size: 9.5,
                        color: const Color(0xFF33E8B2),
                      ),
                    ),
                    SizedBox(
                      height: 46.r,
                      child: Row(
                        children: [
                          for (final deck in _service.decks.take(3)) ...[
                            Expanded(
                              child: _DeckSlotTile(
                                title: deck.name,
                                countLabel: deck.countBadge,
                                isSelected: _service.selectedDeck.id == deck.id,
                                onTap: () => _service.selectDeckById(deck.id),
                              ),
                            ),
                            SizedBox(width: 6.w),
                          ],
                          Expanded(
                            child: _DeckSlotTile(
                              title: '+ Novo',
                              isSelected: false,
                              onTap: () {
                                Navigator.of(context).pop();
                                widget.onCreateDeck?.call();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              //? CTA Confirmar Modo
              StarryBubbleButton(
                label: 'CONFIRMAR MODO',
                icon: AppIcons.check,
                height: 40,
                width: double.infinity,
                fontSize: 15.5,
                onTap: _handleConfirm,
              ),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 200.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}

class _ModeOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final String footer;
  final String? badgeLabel;
  final bool isSelected;
  final Color accentColor;
  final Color activeBorderColor;
  final LinearGradient activeGradient;
  final VoidCallback onTap;

  const _ModeOptionCard({
    required this.title,
    required this.description,
    required this.footer,
    required this.isSelected,
    required this.accentColor,
    required this.activeBorderColor,
    required this.activeGradient,
    required this.onTap,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.all(11.r),
          decoration: BoxDecoration(
            gradient: isSelected ? activeGradient : null,
            color: isSelected ? null : const Color(0xFF1E143D),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: isSelected
                  ? activeBorderColor
                  : accentColor.withValues(alpha: 0.40),
              width: AppStroke.bubble,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: AppTypography.uiBold(
                      size: 15,
                      color: isSelected
                          ? const Color(0xFFFFF9EE)
                          : accentColor,
                    ),
                  ),
                  if (isSelected)
                    Container(
                      width: 20.r,
                      height: 20.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor,
                      ),
                      child: Icon(
                        AppIcons.check,
                        size: 11.r,
                        color: const Color(0xFF120B24),
                      ),
                    )
                  else if (badgeLabel != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 1.5.r,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.33),
                          width: AppStroke.hairline,
                        ),
                      ),
                      child: Text(
                        badgeLabel!,
                        style: AppTypography.bubbleButton(size: 8.5),
                      ),
                    ),
                ],
              ),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBody(
                  size: 9.8,
                  color: isSelected
                      ? const Color(0xFFD7FFF0)
                      : const Color(0xFFCBBDF0),
                ),
              ),
              Text(
                footer,
                style: AppTypography.bubbleButton(
                  size: 10,
                  color: isSelected
                      ? const Color(0xFFEAE4F8)
                      : accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatChip extends StatelessWidget {
  final HomeMatchFormat format;
  final Object? beatTrigger;
  final bool isSelected;
  final VoidCallback onTap;

  const _FormatChip({
    required this.format,
    required this.isSelected,
    required this.onTap,
    this.beatTrigger,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCC8F0365), Color(0xCC630246)],
                  )
                : null,
            color: isSelected ? null : const Color(0xFF181033),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.87)
                  : Colors.white.withValues(alpha: 0.20),
              width: isSelected ? AppStroke.bubble : AppStroke.hairline,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: FormatSpecRow(
              prefix: format.label,
              cardCount: format.cardCount,
              playerHp: format.playerHp,
              separator: ' / ',
              heartSize: 11.5,
              heartGap: 2.5,
              beatTrigger: beatTrigger,
              textStyle: AppTypography.uiBold(
                size: 10.5,
                color: isSelected ? Colors.white : const Color(0xFFB8A6E8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeckSlotTile extends StatelessWidget {
  final String title;
  final String? countLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const _DeckSlotTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.countLabel,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.all(4.r),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0x3333E8B2)
                : const Color(0xFF24184A),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF66FFCC)
                  : Colors.white.withValues(alpha: 0.20),
              width: isSelected ? 1.6 : AppStroke.hairline,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBold(
                  size: 9.5,
                  color: const Color(0xFFFFF9EE),
                ),
              ),
              if (countLabel != null)
                Text(
                  countLabel!,
                  style: AppTypography.bubbleButton(
                    size: 8.5,
                    color: const Color(0xFFEAE4F8),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
