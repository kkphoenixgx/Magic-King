import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';

/// Mapeamento canônico de slug/nome de elemento para seu asset PNG oficial
/// rasterizado dos SVGs artesanais (`docs/design/elements/svg/*.svg`).
abstract final class ElementAssets {
  static const String abismo = 'assets/images/elements/abismo.png';
  static const String agua = 'assets/images/elements/agua.png';
  static const String arcano = 'assets/images/elements/arcano.png';
  static const String combate = 'assets/images/elements/combate.png';
  static const String cura = 'assets/images/elements/cura.png';
  static const String defensivo = 'assets/images/elements/defensivo.png';
  static const String fogo = 'assets/images/elements/fogo.png';
  static const String gelo = 'assets/images/elements/gelo.png';
  static const String infinito = 'assets/images/elements/infinito.png';
  static const String luz = 'assets/images/elements/luz.png';
  static const String magico = 'assets/images/elements/magico.png';
  static const String montaria = 'assets/images/elements/montaria.png';
  static const String natureza = 'assets/images/elements/natureza.png';
  static const String noturno = 'assets/images/elements/noturno.png';
  static const String primordial = 'assets/images/elements/primordial.png';
  static const String raio = 'assets/images/elements/raio.png';
  static const String tempo = 'assets/images/elements/tempo.png';
  static const String terra = 'assets/images/elements/terra.png';
  static const String vento = 'assets/images/elements/vento.png';
}

/// Medalhão circular luminoso exibindo o ícone artesanal de um elemento do
/// Magic King (usado em cartas, decks, loja e órbitas dos brasões).
class ElementMedallionBadge extends StatelessWidget {
  final String assetPath;
  final double size;
  final Color glowColor;
  final double borderWidth;
  final bool showGlow;

  const ElementMedallionBadge({
    super.key,
    required this.assetPath,
    this.size = 16,
    this.glowColor = const Color(0x66C7EEFF),
    this.borderWidth = 1.2,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final dim = size.r;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheDim = (dim * dpr).round().clamp(24, 128);

    return Container(
      width: dim,
      height: dim,
      padding: EdgeInsets.all((size * 0.14).r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xF5F6F2FF),
        border: Border.all(
          color: const Color(0xE614101C),
          width: borderWidth,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: glowColor,
                  blurRadius: (size * 0.45).clamp(4.0, 10.0),
                  spreadRadius: 0.5,
                ),
              ]
            : null,
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        cacheWidth: cacheDim,
        cacheHeight: cacheDim,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// Fileira compacta de medalhões de elementos (usada em cartas do catálogo,
/// cabeçalho dos cards da Loja, seletor de deck e aba `Elemento`).
class ElementMedallionRow extends StatelessWidget {
  final List<String> assetPaths;
  final double size;
  final double gap;
  final Color glowColor;
  final bool showGlow;

  const ElementMedallionRow({
    super.key,
    required this.assetPaths,
    this.size = 15,
    this.gap = 3,
    this.glowColor = const Color(0x55FFFFFF),
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < assetPaths.length; i++) ...[
          ElementMedallionBadge(
            assetPath: assetPaths[i],
            size: size,
            glowColor: glowColor,
            borderWidth: size <= 14 ? 1.0 : 1.2,
            showGlow: showGlow,
          ),
          if (i < assetPaths.length - 1) SizedBox(width: gap.w),
        ],
      ],
    );
  }
}

/// Ponto orbital configurável para um medalhão de elemento ao redor de um palco.
@immutable
class OrbitalMedallionAnchor {
  final String assetPath;
  final double alignmentX;
  final double alignmentY;
  final double size;
  final double phaseOffset;

  const OrbitalMedallionAnchor({
    required this.assetPath,
    required this.alignmentX,
    required this.alignmentY,
    this.size = 18,
    this.phaseOffset = 0.0,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OrbitalMedallionAnchor &&
            runtimeType == other.runtimeType &&
            assetPath == other.assetPath &&
            alignmentX == other.alignmentX &&
            alignmentY == other.alignmentY &&
            size == other.size &&
            phaseOffset == other.phaseOffset;
  }

  @override
  int get hashCode => Object.hash(
        assetPath,
        alignmentX,
        alignmentY,
        size,
        phaseOffset,
      );
}

/// Camada animada de medalhões de elementos flutuando e oscilando suavemente
/// ao redor de pontos focais (Brasão da Home, Preview da Loja e slot Arquétipo).
class OrbitingElementMedallions extends StatefulWidget {
  final List<OrbitalMedallionAnchor> anchors;
  final Color glowColor;

  const OrbitingElementMedallions({
    super.key,
    required this.anchors,
    this.glowColor = const Color(0x667DD4FF),
  });

  @override
  State<OrbitingElementMedallions> createState() =>
      _OrbitingElementMedallionsState();
}

class _OrbitingElementMedallionsState extends State<OrbitingElementMedallions>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<Widget> _cachedMedallions;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    );
    _cachedMedallions = _buildMedallions();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void didUpdateWidget(covariant OrbitingElementMedallions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.anchors, widget.anchors) ||
        oldWidget.glowColor != widget.glowColor) {
      _cachedMedallions = _buildMedallions();
    }
  }

  List<Widget> _buildMedallions() {
    return [
      for (final anchor in widget.anchors)
        RepaintBoundary(
          child: ElementMedallionBadge(
            assetPath: anchor.assetPath,
            size: anchor.size,
            glowColor: widget.glowColor,
            borderWidth: 1.2,
          ),
        ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Flow(
        clipBehavior: Clip.none,
        delegate: _OrbitalMedallionsFlowDelegate(
          anchors: widget.anchors,
          animation: _controller,
        ),
        children: _cachedMedallions,
      ),
    );
  }
}

class _OrbitalMedallionsFlowDelegate extends FlowDelegate {
  final List<OrbitalMedallionAnchor> anchors;
  final Animation<double> animation;

  _OrbitalMedallionsFlowDelegate({
    required this.anchors,
    required this.animation,
  }) : super(repaint: animation);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return constraints.loosen();
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final phase = animation.value * 2 * math.pi;
    final parentSize = context.size;
    final count = math.min(context.childCount, anchors.length);

    for (var i = 0; i < count; i++) {
      final anchor = anchors[i];
      final childSize = context.getChildSize(i) ?? Size.zero;
      final baseX =
          (anchor.alignmentX + 1.0) * 0.5 * (parentSize.width - childSize.width);
      final baseY = (anchor.alignmentY + 1.0) *
          0.5 *
          (parentSize.height - childSize.height);
      final dx = math.cos(phase + anchor.phaseOffset) * 2.4;
      final dy = math.sin(phase + anchor.phaseOffset) * 3.2;

      context.paintChild(
        i,
        transform: Matrix4.translationValues(baseX + dx, baseY + dy, 0.0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitalMedallionsFlowDelegate oldDelegate) {
    return !listEquals(oldDelegate.anchors, anchors) ||
        oldDelegate.animation != animation;
  }
}
