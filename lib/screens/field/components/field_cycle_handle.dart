import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';

/// Alça vertical sólida do Ciclo Temporal ancorada na borda direita
/// (`RF-UI-10`).
///
/// Exibe exclusivamente:
/// - seta `<` branca + rótulo `CICLO` em `#FFE169` (abre a gaveta);
/// - pílula vinho sólida `#5B1434` com a contagem numérica do oponente;
/// - pílula verde-jade sólida `#0B5A4C` com a contagem numérica do jogador;
/// - botão magenta `DUB ALL` centralizado horizontal e verticalmente.
///
/// Nunca exibe rótulos como `"OP"`, `"VC"` ou `"I:2"`.
class FieldCycleHandle extends StatelessWidget {
  final int opponentCount;
  final int playerCount;
  final bool dubAllEnabled;
  final VoidCallback onOpenDrawer;
  final VoidCallback onDubAllTap;

  const FieldCycleHandle({
    super.key,
    required this.opponentCount,
    required this.playerCount,
    required this.dubAllEnabled,
    required this.onOpenDrawer,
    required this.onDubAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final handleWidth = m.isPortrait ? m.w(41) : m.w(46);
    final pillHeight = m.r(m.isPortrait ? 25 : 26);
    final dubHeight = m.r(m.isPortrait ? 54 : 58);

    return FieldSolidPanel(
      width: handleWidth,
      color: FieldColors.panelSurface,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.3,
      borderRadius: BorderRadius.circular(m.r(11)),
      padding: EdgeInsets.symmetric(
        horizontal: m.r(4.0),
        vertical: m.r(7.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cabeçalho clicável (< + CICLO) e pílulas numéricas
          Tooltip(
            message: 'Abrir Ciclo Temporal',
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpenDrawer,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: m.r(13),
                      height: m.r(13),
                      child: CustomPaint(
                        painter: _CycleChevronLeftPainter(
                          color: Colors.white,
                          strokeWidth: (2.2 * m.scaleMin).clamp(1.6, 3.0),
                        ),
                      ),
                    ),
                    SizedBox(height: m.r(4.5)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'CICLO',
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: FieldTypography.ui(
                          m,
                          size: m.isPortrait ? 7.8 : 8.4,
                          fontWeight: FontWeight.w700,
                          color: FieldColors.goldHighlight,
                        ).copyWith(letterSpacing: 0.4),
                      ),
                    ),
                    SizedBox(height: m.r(7.5)),
                    _CycleNumericPill(
                      value: opponentCount,
                      fillColor: FieldColors.opponentFill,
                      accentColor: FieldColors.opponentAccent,
                      height: pillHeight,
                      semanticsLabel: 'Cartas do oponente no Ciclo: $opponentCount',
                    ),
                    SizedBox(height: m.r(5.5)),
                    _CycleNumericPill(
                      value: playerCount,
                      fillColor: FieldColors.playerFill,
                      accentColor: FieldColors.playerAccent,
                      height: pillHeight,
                      semanticsLabel: 'Suas cartas no Ciclo: $playerCount',
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: m.r(8.5)),
          // Botão magenta DUB ALL perfeitamente centralizado
          FieldDubBubbleButton(
            label: 'DUB\nALL',
            enabled: dubAllEnabled,
            onTap: onDubAllTap,
            width: double.infinity,
            height: dubHeight,
            fontSize: m.isPortrait ? 10.2 : 11.2,
            borderRadius: BorderRadius.circular(m.r(8.5)),
            padding: EdgeInsets.symmetric(
              horizontal: m.r(2.0),
              vertical: m.r(3.0),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleNumericPill extends StatelessWidget {
  final int value;
  final Color fillColor;
  final Color accentColor;
  final double height;
  final String semanticsLabel;

  const _CycleNumericPill({
    required this.value,
    required this.fillColor,
    required this.accentColor,
    required this.height,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Semantics(
      label: semanticsLabel,
      child: FieldSolidPanel(
        width: double.infinity,
        height: height,
        color: fillColor,
        borderColor: FieldColors.inkOutline,
        borderWidth: 1.8,
        innerAccentBorder: accentColor.withValues(alpha: 0.45),
        innerAccentWidth: 0.9,
        borderRadius: BorderRadius.circular(m.r(6.5)),
        boxShadow: const [],
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: FieldTypography.ui(
              m,
              size: m.isPortrait ? 11.8 : 12.6,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ).copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _CycleChevronLeftPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _CycleChevronLeftPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.68, size.height * 0.14)
      ..lineTo(size.width * 0.28, size.height * 0.50)
      ..lineTo(size.width * 0.68, size.height * 0.86);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CycleChevronLeftPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
