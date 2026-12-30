import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';

/// Palco animado de Preview ao Vivo da `Loja Real`: halo violeta/jade,
/// anéis orbitais tracejados em rotação oposta, auras de nanquim Excalidraw e
/// rotação 3D interativa ao acionar `Girar`.
class ShopLivePreviewStage extends StatefulWidget {
  final ShopItem item;
  final bool isRotated;

  const ShopLivePreviewStage({
    super.key,
    required this.item,
    required this.isRotated,
  });

  @override
  State<ShopLivePreviewStage> createState() => _ShopLivePreviewStageState();
}

class _ShopLivePreviewStageState extends State<ShopLivePreviewStage>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        //? Halo radial violeta/jade
        IgnorePointer(
          child: Container(
            width: 184.r,
            height: 184.r,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                stops: [0.0, 0.55, 1.0],
                colors: [
                  Color(0x75BF57FF),
                  Color(0x3029C79E),
                  Color(0x001A0D38),
                ],
              ),
            ),
          ),
        ),

        //? Anéis orbitais duplos em rotação contrária
        IgnorePointer(
          child: RepaintBoundary(
            child: RotationTransition(
              turns: _orbitController,
              child: CustomPaint(
                size: Size(156.r, 156.r),
                painter: const _PreviewOrbitRingPainter(
                  color: Color(0x57E5D1FF),
                  segments: 20,
                ),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _orbitController,
              builder: (_, child) {
                return Transform.rotate(
                  angle: -_orbitController.value * 2 * math.pi,
                  child: child,
                );
              },
              child: CustomPaint(
                size: Size(116.r, 116.r),
                painter: const _PreviewOrbitRingPainter(
                  color: Color(0x617AF0CC),
                  segments: 14,
                ),
              ),
            ),
          ),
        ),

        //? Auras, espirais e estrelinhas em nanquim (Excalidraw Magic Ink)
        const Positioned.fill(
          child: ExcalidrawAuraBackdrop(
            variant: ExcalidrawAuraVariant.shopPreview,
          ),
        ),

        //? 5 medalhões de elementos flutuando ao redor do Preview ao Vivo
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: OrbitingElementMedallions(
              key: ValueKey<String>('shop_orb_${widget.item.id}'),
              glowColor: widget.item.accentColor.withValues(alpha: 0.55),
              anchors: _buildPreviewAnchors(widget.item),
            ),
          ),
        ),

        //? Arte principal flutuante com rotação 3D ao clicar em "Girar"
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              final dy = math.sin(_floatController.value * math.pi) * -4.0;
              return Transform.translate(
                offset: Offset(0, dy),
                child: child,
              );
            },
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0.0,
                end: widget.isRotated ? math.pi : 0.0,
              ),
              duration: const Duration(milliseconds: 460),
              curve: Curves.easeInOutBack,
              builder: (context, angleY, _) {
                final showBack = angleY > (math.pi / 2);
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0016)
                    ..rotateY(angleY),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey('${widget.item.id}_$showBack'),
                      child: _PreviewHeroVisual(
                        item: widget.item,
                        showAlternateFace: showBack,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static List<OrbitalMedallionAnchor> _buildPreviewAnchors(ShopItem item) {
    const defaults = [
      ElementAssets.noturno,
      ElementAssets.magico,
      ElementAssets.luz,
      ElementAssets.infinito,
      ElementAssets.arcano,
    ];
    final pool = <String>[
      ...item.elementAssetPaths,
      for (final fallback in defaults)
        if (!item.elementAssetPaths.contains(fallback)) fallback,
    ];

    return [
      OrbitalMedallionAnchor(
        assetPath: pool[2],
        alignmentX: -0.02,
        alignmentY: -0.86,
        size: 16,
        phaseOffset: 0.0,
      ),
      OrbitalMedallionAnchor(
        assetPath: pool[0],
        alignmentX: -0.82,
        alignmentY: -0.10,
        size: 16,
        phaseOffset: 1.25,
      ),
      OrbitalMedallionAnchor(
        assetPath: pool[1],
        alignmentX: 0.82,
        alignmentY: -0.12,
        size: 16,
        phaseOffset: 2.50,
      ),
      OrbitalMedallionAnchor(
        assetPath: pool[3],
        alignmentX: -0.68,
        alignmentY: 0.54,
        size: 15,
        phaseOffset: 3.75,
      ),
      OrbitalMedallionAnchor(
        assetPath: pool[4],
        alignmentX: 0.68,
        alignmentY: 0.52,
        size: 15,
        phaseOffset: 5.00,
      ),
    ];
  }
}

class _PreviewHeroVisual extends StatelessWidget {
  final ShopItem item;
  final bool showAlternateFace;

  const _PreviewHeroVisual({
    required this.item,
    required this.showAlternateFace,
  });

  @override
  Widget build(BuildContext context) {
    if (item.visualKind == ShopItemVisualKind.cardBack) {
      return Transform.rotate(
        angle: (showAlternateFace ? 4 : -4) * math.pi / 180,
        child: Container(
          width: 84.w,
          height: 122.r,
          decoration: BoxDecoration(
            color: const Color(0xFF7E57A6),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: const Color(0xEEFFFFFF),
              width: 1.6,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55C70D8E),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6.5.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  item.assetPath ?? 'assets/images/welcome_card.png',
                  cacheWidth: 256,
                  fit: BoxFit.cover,
                ),
                if (showAlternateFace)
                  Container(
                    color: const Color(0x66120B24),
                    alignment: Alignment.center,
                    child: Icon(
                      AppIcons.sparkles,
                      size: 32.r,
                      color: const Color(0xFF66FFCC),
                    ),
                  )
                else
                  Center(
                    child: Image.asset(
                      'assets/images/magic_king_logo.png',
                      width: 40.r,
                      height: 40.r,
                      cacheWidth: 128,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    if (item.visualKind == ShopItemVisualKind.assetImage) {
      return Container(
        width: 102.r,
        height: 102.r,
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: const Color(0x88160E2E),
          shape: BoxShape.circle,
          border: Border.all(
            color: item.accentColor.withValues(alpha: 0.85),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: item.accentColor.withValues(alpha: 0.40),
              blurRadius: 22,
            ),
          ],
        ),
        child: Image.asset(
          item.assetPath ?? 'assets/images/magic_king_logo.png',
          cacheWidth: 256,
          fit: BoxFit.contain,
        ),
      );
    }

    return Container(
      width: 92.r,
      height: 92.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            item.accentColor.withValues(alpha: 0.34),
            const Color(0xCC160E2E),
          ],
        ),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: item.accentColor.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: item.accentColor.withValues(alpha: 0.38),
            blurRadius: 20,
          ),
        ],
      ),
      child: Icon(
        item.icon ?? AppIcons.sparkles,
        size: 42.r,
        color: item.accentColor,
      ),
    );
  }
}

class _PreviewOrbitRingPainter extends CustomPainter {
  final Color color;
  final int segments;

  const _PreviewOrbitRingPainter({
    required this.color,
    required this.segments,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final sweep = (2 * math.pi) / segments;
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.54,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewOrbitRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.segments != segments;
  }
}
