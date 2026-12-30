import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';

/// Painel sólido e tátil da HUD do Campo de Batalha.
///
/// Respeita estritamente a diretriz visual de zero glassmorphism fora da faixa
/// central `D3`: preenchimento fosco de alto contraste, contorno grosso
/// `#100C18`, sombra de contato curta e borda interna de acento opcional.
class FieldSolidPanel extends StatelessWidget {
  final Widget? child;
  final Color color;
  final Gradient? gradient;
  final Color borderColor;
  final double borderWidth;
  final Color? innerAccentBorder;
  final double innerAccentWidth;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final BoxConstraints? constraints;
  final List<BoxShadow>? boxShadow;
  final Clip clipBehavior;

  const FieldSolidPanel({
    super.key,
    this.child,
    this.color = FieldColors.panelSurface,
    this.gradient,
    this.borderColor = FieldColors.inkOutline,
    this.borderWidth = 2.2,
    this.innerAccentBorder,
    this.innerAccentWidth = 1.2,
    this.borderRadius,
    this.padding,
    this.width,
    this.height,
    this.alignment,
    this.constraints,
    this.boxShadow,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.maybeOf(context);
    final scale = metrics?.scaleMin ?? 1.0;

    final resolvedBorderWidth = (borderWidth * scale).clamp(1.4, 3.6);
    final resolvedRadius =
        borderRadius ?? BorderRadius.circular(12.0 * scale);
    final resolvedShadows = boxShadow ??
        [
          BoxShadow(
            color: FieldColors.contactShadow,
            offset: Offset(0, 3.0 * scale),
            blurRadius: 6.0 * scale,
          ),
        ];

    Widget? content = child;
    if (innerAccentBorder != null) {
      final accentStroke = (innerAccentWidth * scale).clamp(0.9, 2.2);
      final innerRadius = _shrinkBorderRadius(
        resolvedRadius,
        resolvedBorderWidth,
      );
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: innerRadius,
          border: Border.all(
            color: innerAccentBorder!,
            width: accentStroke,
          ),
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      alignment: alignment,
      constraints: constraints,
      padding: innerAccentBorder == null ? padding : null,
      clipBehavior: clipBehavior,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: borderColor,
          width: resolvedBorderWidth,
        ),
        boxShadow: resolvedShadows,
      ),
      child: content,
    );
  }

  BorderRadius _shrinkBorderRadius(BorderRadius radius, double delta) {
    Radius shrink(Radius r) => Radius.elliptical(
          math.max(0.0, r.x - delta),
          math.max(0.0, r.y - delta),
        );

    return BorderRadius.only(
      topLeft: shrink(radius.topLeft),
      topRight: shrink(radius.topRight),
      bottomLeft: shrink(radius.bottomLeft),
      bottomRight: shrink(radius.bottomRight),
    );
  }
}

/// Botão magenta sólido estilo bolha (`DUB ALL` / `dub all`) da alça e da
/// gaveta do Ciclo Temporal.
///
/// Mantém preenchimento sólido (zero glassmorphism), brilho de bolha branco
/// suave no canto superior direito, texto em `ExcalidrawFont` perfeitamente
/// centralizado, resposta tátil (`scale 0.96`) e estado desabilitado sem
/// `AnimatedOpacity` / `saveLayer`.
class FieldDubBubbleButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final double fontSize;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double borderWidth;

  const FieldDubBubbleButton({
    super.key,
    this.label = 'DUB\nALL',
    this.onTap,
    this.enabled = true,
    this.fontSize = 12,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.borderWidth = 2.0,
  });

  @override
  State<FieldDubBubbleButton> createState() => _FieldDubBubbleButtonState();
}

class _FieldDubBubbleButtonState extends State<FieldDubBubbleButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  bool get _isInteractive => widget.enabled && widget.onTap != null;

  void _handleTapDown(TapDownDetails _) {
    if (!_isInteractive) return;
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
    if (_isInteractive) {
      widget.onTap?.call();
    }
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.maybeOf(context);
    final scale = metrics?.scaleMin ?? 1.0;

    final interactive = _isInteractive;
    final fillColor = !interactive
        ? FieldColors.dubDisabledFill
        : _isPressed
            ? FieldColors.dubMagentaPressed
            : _isHovered
                ? const Color(0xFFD61489)
                : FieldColors.dubMagenta;
    final textColor = interactive ? Colors.white : FieldColors.dubDisabledText;
    final resolvedRadius =
        widget.borderRadius ?? BorderRadius.circular(10.0 * scale);
    final resolvedStroke = (widget.borderWidth * scale).clamp(1.4, 3.2);
    final resolvedPadding = widget.padding ??
        EdgeInsets.symmetric(
          horizontal: 6.0 * scale,
          vertical: 6.0 * scale,
        );

    final textStyle = metrics != null
        ? FieldTypography.handwritten(
            metrics,
            size: widget.fontSize,
            color: textColor,
          )
        : TextStyle(
            fontFamily: FieldTypography.excalifontFamily,
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w400,
            color: textColor,
            height: 1.05,
          );

    return Semantics(
      button: true,
      enabled: interactive,
      label: widget.label.replaceAll('\n', ' '),
      child: MouseRegion(
        cursor:
            interactive ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          child: AnimatedScale(
            scale: (_isPressed && interactive) ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOut,
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: resolvedRadius,
                border: Border.all(
                  color: FieldColors.inkOutline,
                  width: resolvedStroke,
                ),
                boxShadow: interactive
                    ? [
                        BoxShadow(
                          color: FieldColors.contactShadow,
                          offset: Offset(0, 3.0 * scale),
                          blurRadius: 6.0 * scale,
                        ),
                      ]
                    : const [],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _DubBubbleHighlightPainter(
                          scale: scale,
                          enabled: interactive,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: resolvedPadding,
                    child: Center(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: textStyle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pinta o brilho de bolha branco suave no canto superior direito do botão
/// `DUB ALL`, sem blur nem glassmorphism.
class _DubBubbleHighlightPainter extends CustomPainter {
  final double scale;
  final bool enabled;

  final Paint _gleamPaint = Paint()..style = PaintingStyle.fill;

  _DubBubbleHighlightPainter({
    required this.scale,
    required this.enabled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final inset = (4.2 * scale).clamp(2.5, 7.0);
    final pillWidth = (7.2 * scale).clamp(4.0, 11.0);
    final pillHeight = (3.4 * scale).clamp(2.0, 5.5);
    final dotRadius = (1.3 * scale).clamp(0.9, 2.2);

    _gleamPaint.color = Colors.white.withValues(alpha: enabled ? 0.56 : 0.18);

    // Gota inclinada suave no canto superior direito.
    canvas.save();
    canvas.translate(
      size.width - inset - (pillWidth * 0.55),
      inset + (pillHeight * 0.65),
    );
    canvas.rotate(28 * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: pillWidth,
        height: pillHeight,
      ),
      _gleamPaint,
    );
    canvas.restore();

    // Micro-ponto luminoso complementar abaixo da gota.
    _gleamPaint.color = Colors.white.withValues(alpha: enabled ? 0.42 : 0.12);
    canvas.drawCircle(
      Offset(
        size.width - inset - (dotRadius * 1.1),
        inset + (pillHeight * 2.15),
      ),
      dotRadius,
      _gleamPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DubBubbleHighlightPainter oldDelegate) {
    return oldDelegate.scale != scale || oldDelegate.enabled != enabled;
  }
}
