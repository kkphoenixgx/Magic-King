import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/match_format.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/components/format_pill_button.dart';
import 'package:magic_king/screens/home/components/mode_progress_banner.dart';
import 'package:magic_king/screens/home/components/mode_ribbon_badge.dart';
import 'package:magic_king/screens/home/components/orbital_hero_crest.dart';
import 'package:magic_king/screens/home/services/home_service.dart';

/// Partial do palco central da Home: coluna editorial do modo + seletor de
/// formato à esquerda (oculto no Modo História) e emblema orbital + banner de
/// progresso à direita.
class HomeHeroStagePartial extends StatelessWidget {
  final HomeModeContent content;
  final AppModeStyle style;
  final HomeMatchFormat selectedFormat;
  final MatchFormat? selectedMatchFormat;
  final bool? showFormatSelector;
  final ValueChanged<HomeMatchFormat> onFormatSelected;

  const HomeHeroStagePartial({
    super.key,
    required this.content,
    required this.style,
    required this.selectedFormat,
    this.selectedMatchFormat,
    this.showFormatSelector,
    required this.onFormatSelected,
  });

  @override
  Widget build(BuildContext context) {
    final shouldShowFormats = showFormatSelector ??
        (content.mode != GameMode.story && content.mode != GameMode.custom);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          //? Coluna esquerda: Ribbon, Título, Descrição e Formatos
          Expanded(
            flex: 57,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        ?currentChild,
                      ],
                    );
                  },
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(-0.08, 0.04),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: Column(
                    key: ValueKey<String>(content.mode.name),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ModeRibbonBadge(
                        text: content.ribbonText,
                        icon: content.ribbonIcon,
                        style: style,
                      ),
                      SizedBox(height: 8.r),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          content.heroTitle,
                          style: AppTypography.heroTitle(
                            size: 31,
                            color: const Color(0xFFFFF9EE),
                          ).copyWith(letterSpacing: 1.0),
                        ),
                      ),
                      SizedBox(height: 8.r),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 356.w),
                        child: Text(
                          content.heroDescription,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.uiBody(
                            size: 12,
                            color: const Color(0xFFE7DDFC),
                          ).copyWith(
                            shadows: const [
                              Shadow(
                                color: Color(0xCC120B24),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.14),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: shouldShowFormats
                        ? Padding(
                            key: const ValueKey<String>('home_format_pills'),
                            padding: EdgeInsets.only(top: 12.r),
                            child: Wrap(
                              spacing: 8.w,
                              runSpacing: 6.r,
                              children: [
                                for (final format in HomeMatchFormat.values)
                                  FormatPillButton(
                                    format: format,
                                    isSelected: selectedMatchFormat != null
                                        ? selectedMatchFormat ==
                                            format.toMatchFormat
                                        : selectedFormat == format,
                                    modeChangeTrigger: content.mode,
                                    onTap: () => onFormatSelected(format),
                                  ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<String>('home_format_pills_hidden'),
                          ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 12.w),

          //? Coluna direita: Arte centralizada nos anéis orbitais + Progresso
          Expanded(
            flex: 43,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: OrbitalHeroCrest(
                    mode: content.mode,
                    assetPath: style.heroArtAsset,
                    style: style,
                    artSize: content.progressBanner == null ? 156 : 138,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: content.progressBanner == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey<String>(content.progressBanner!.title),
                          padding: EdgeInsets.only(top: 6.r),
                          child: ModeProgressBanner(
                            data: content.progressBanner!,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
