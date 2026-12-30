import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Slot centralizado da Carta Arquétipo (`50×50`) cercado por halo radial e
/// anel orbital tracejado em rotação suave, fiel à composição de `magic_king_home.fig`.
class DeckArchetypeSlot extends StatefulWidget {
  final DeckArchetypeOption? archetype;
  final VoidCallback onTap;

  const DeckArchetypeSlot({
    super.key,
    required this.archetype,
    required this.onTap,
  });

  @override
  State<DeckArchetypeSlot> createState() => _DeckArchetypeSlotState();
}

class _DeckArchetypeSlotState extends State<DeckArchetypeSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final equipped = widget.archetype;
    final accent = equipped?.accentColor ?? const Color(0xFFFFFFFF);

    return SizedBox(
      height: 58.r,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          //? Halo radial magenta/jade acoplado ao centro exato do slot
          IgnorePointer(
            child: OverflowBox(
              maxWidth: 112.r,
              maxHeight: 112.r,
              child: Container(
                width: 112.r,
                height: 112.r,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    stops: [0.0, 0.55, 1.0],
                    colors: [
                      Color(0x38C70D8E),
                      Color(0x2433E8B2),
                      Color(0x00160F2E),
                    ],
                  ),
                ),
              ),
            ),
          ),

          //? Anel orbital tracejado girando lentamente ao redor do Arquétipo
          IgnorePointer(
            child: OverflowBox(
              maxWidth: 78.r,
              maxHeight: 78.r,
              child: RepaintBoundary(
                child: RotationTransition(
                  turns: _orbitController,
                  child: CustomPaint(
                    size: Size(78.r, 78.r),
                    painter: const _ArchetypeOrbitPainter(),
                  ),
                ),
              ),
            ),
          ),

          //? Auras verticais e estrelinhas em nanquim ladeando o slot Arquétipo
          IgnorePointer(
            child: OverflowBox(
              maxWidth: 132.w,
              maxHeight: 68.r,
              child: SizedBox(
                width: 132.w,
                height: 64.r,
                child: const ExcalidrawAuraBackdrop(
                  variant: ExcalidrawAuraVariant.archetype,
                ),
              ),
            ),
          ),

          //? 4 medalhões de elementos flutuando ao redor do Arquétipo
          IgnorePointer(
            child: OverflowBox(
              maxWidth: 162.w,
              maxHeight: 74.r,
              child: SizedBox(
                width: 158.w,
                height: 70.r,
                child: const OrbitingElementMedallions(
                  glowColor: Color(0x66DF9EFF),
                  anchors: [
                    OrbitalMedallionAnchor(
                      assetPath: ElementAssets.magico,
                      alignmentX: -0.74,
                      alignmentY: -0.78,
                      size: 14,
                      phaseOffset: 0.0,
                    ),
                    OrbitalMedallionAnchor(
                      assetPath: ElementAssets.tempo,
                      alignmentX: 0.72,
                      alignmentY: -0.74,
                      size: 14,
                      phaseOffset: 1.6,
                    ),
                    OrbitalMedallionAnchor(
                      assetPath: ElementAssets.arcano,
                      alignmentX: -0.90,
                      alignmentY: 0.68,
                      size: 14,
                      phaseOffset: 3.1,
                    ),
                    OrbitalMedallionAnchor(
                      assetPath: ElementAssets.primordial,
                      alignmentX: 0.88,
                      alignmentY: 0.70,
                      size: 14,
                      phaseOffset: 4.7,
                    ),
                  ],
                ),
              ),
            ),
          ),

          //? Slot interativo 50×50
          Tooltip(
            message: equipped != null
                ? 'Arquétipo: ${equipped.name} · Toque para trocar'
                : 'Selecionar Carta Arquétipo',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: GestureDetector(
                onTap: widget.onTap,
                child: AnimatedScale(
                  scale: _isHovered ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 130),
                  curve: Curves.easeOutBack,
                  child: SizedBox(
                    width: 50.r,
                    height: 50.r,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 50.r,
                          height: 50.r,
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: equipped != null
                                  ? [
                                      equipped.accentColor.withValues(alpha: 0.42),
                                      const Color(0xCC231747),
                                    ]
                                  : const [Color(0x778F0365), Color(0xCC231747)],
                            ),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color: equipped != null
                                  ? equipped.accentColor.withValues(alpha: 0.90)
                                  : const Color(0xDDFFFFFF),
                              width: AppStroke.bubble,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (equipped?.accentColor ??
                                        const Color(0xFFC70D8E))
                                    .withValues(alpha: _isHovered ? 0.55 : 0.34),
                                blurRadius: _isHovered ? 18 : 14,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                AppIcons.sparkles,
                                size: 16.r,
                                color: accent,
                              ),
                              SizedBox(height: 2.r),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  equipped?.shortLabel ?? 'Arquetype',
                                  maxLines: 1,
                                  style: AppTypography.bubbleButton(
                                    size: 7.5,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned.fill(
                          child: SketchyBorderOverlay(
                            radius: 6.r,
                            strokeWidth: 2.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchetypeOrbitPainter extends CustomPainter {
  const _ArchetypeOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const segments = 16;
    const sweep = (2 * math.pi) / segments;
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.56,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArchetypeOrbitPainter oldDelegate) => false;
}

/// Modal compacto para equipar ou remover uma das 3 Cartas Arquétipo oficiais.
class ArchetypePickerModal extends StatelessWidget {
  final String? selectedArchetypeId;

  const ArchetypePickerModal({
    super.key,
    required this.selectedArchetypeId,
  });

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 360,
      maxHeight: 280,
      padding: EdgeInsets.all(14.r),
      borderColor: const Color(0xAAFFFFFF),
      borderWidth: AppStroke.bubble,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.sparkles,
                size: 16.r,
                color: const Color(0xFFFFE169),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'CARTA ARQUÉTIPO',
                  style: AppTypography.sectionTitle(
                    size: 14.5,
                    color: Colors.white,
                  ),
                ),
              ),
              StarryCloseButton(
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          SizedBox(height: 10.r),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: DeckArchetypeOption.all.length,
              separatorBuilder: (_, _) => SizedBox(height: 6.r),
              itemBuilder: (context, index) {
                final option = DeckArchetypeOption.all[index];
                final active = option.id == selectedArchetypeId;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(
                      active ? '' : option.id,
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.r,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? option.accentColor.withValues(alpha: 0.22)
                            : const Color(0x992E2059),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: active
                              ? option.accentColor
                              : Colors.white.withValues(alpha: 0.22),
                          width: active ? 1.2 : AppStroke.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.sparkles,
                            size: 16.r,
                            color: option.accentColor,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  option.name,
                                  style: AppTypography.uiBold(
                                    size: 11,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  option.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    size: 9,
                                    color: const Color(0xFFD8D0EC),
                                  ).copyWith(height: 1.2),
                                ),
                              ],
                            ),
                          ),
                          if (active)
                            Icon(
                              AppIcons.check,
                              size: 14.r,
                              color: option.accentColor,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 160.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}
