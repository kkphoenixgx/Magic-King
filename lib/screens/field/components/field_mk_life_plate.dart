import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';

/// Placa vertical sólida única de vida e status compactos do Campo de Batalha
/// (`RF-UI-07`).
///
/// Dividida ao meio entre o Oponente (topo vinho-carmesim `#5B1434`) e o
/// Jogador (base verde-jade `#0B5A4C`) por uma divisória escura `#100C18` com
/// estrela dourada `#FFE169` ao centro. Não possui botões `+`/`-`, ícones de
/// coração nem sub-contadores fracionários.
class FieldMkLifePlate extends StatelessWidget {
  final String opponentName;
  final String opponentSubtitle;
  final int opponentLife;
  final List<PlayerStatusCounter> opponentStatuses;
  final String playerName;
  final String playerSubtitle;
  final int playerLife;
  final List<PlayerStatusCounter> playerStatuses;
  final VoidCallback onOpenStatuses;
  final int maxCompactStatuses;

  const FieldMkLifePlate({
    super.key,
    required this.opponentName,
    required this.opponentSubtitle,
    required this.opponentLife,
    required this.opponentStatuses,
    required this.playerName,
    required this.playerSubtitle,
    required this.playerLife,
    required this.playerStatuses,
    required this.onOpenStatuses,
    this.maxCompactStatuses = 2,
  });

  String _formatHeaderLabel({
    required String name,
    required String subtitle,
    required bool includeSubtitle,
  }) {
    final cleanName = name.trim().toUpperCase();
    final cleanSub = subtitle.trim().toUpperCase();
    if (!includeSubtitle || cleanSub.isEmpty) {
      return cleanName;
    }
    return '$cleanName · $cleanSub';
  }

  List<PlayerStatusCounter> _sortedStatuses(List<PlayerStatusCounter> source) {
    if (source.length <= 1) return source;
    final copy = List<PlayerStatusCounter>.of(source)
      ..sort((a, b) => a.priority.compareTo(b.priority));
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final includeSubtitle = m.isPortrait;

    final sortedOpponent = _sortedStatuses(opponentStatuses);
    final sortedPlayer = _sortedStatuses(playerStatuses);

    final opponentHeader = _formatHeaderLabel(
      name: opponentName,
      subtitle: opponentSubtitle,
      includeSubtitle: includeSubtitle,
    );
    final playerHeader = _formatHeaderLabel(
      name: playerName,
      subtitle: playerSubtitle,
      includeSubtitle: includeSubtitle,
    );

    final dividerHeight = (2.2 * m.scaleMin).clamp(1.6, 3.0);
    final starSize = m.r(m.isPortrait ? 13 : 11);

    return FieldSolidPanel(
      color: FieldColors.inkOutline,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.4,
      borderRadius: BorderRadius.circular(m.r(12)),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              // Metade superior: Oponente (#5B1434)
              Expanded(
                child: _LifePlateHalf(
                  backgroundColor: FieldColors.opponentFill,
                  accentColor: FieldColors.opponentAccent,
                  label: opponentHeader,
                  lifeValue: opponentLife,
                  statuses: sortedOpponent,
                  maxCompactStatuses: maxCompactStatuses,
                  isTopHalf: true,
                  onOpenStatuses: onOpenStatuses,
                ),
              ),
              // Divisória central escura #100C18
              Container(
                height: dividerHeight,
                color: FieldColors.inkOutline,
              ),
              // Metade inferior: Jogador (#0B5A4C)
              Expanded(
                child: _LifePlateHalf(
                  backgroundColor: FieldColors.playerFill,
                  accentColor: FieldColors.playerAccent,
                  label: playerHeader,
                  lifeValue: playerLife,
                  statuses: sortedPlayer,
                  maxCompactStatuses: maxCompactStatuses,
                  isTopHalf: false,
                  onOpenStatuses: onOpenStatuses,
                ),
              ),
            ],
          ),
          // Estrela dourada central #FFE169 sobre a divisória
          IgnorePointer(
            child: SizedBox(
              width: starSize,
              height: starSize,
              child: CustomPaint(
                painter: _MkCenterStarPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LifePlateHalf extends StatelessWidget {
  final Color backgroundColor;
  final Color accentColor;
  final String label;
  final int lifeValue;
  final List<PlayerStatusCounter> statuses;
  final int maxCompactStatuses;
  final bool isTopHalf;
  final VoidCallback onOpenStatuses;

  const _LifePlateHalf({
    required this.backgroundColor,
    required this.accentColor,
    required this.label,
    required this.lifeValue,
    required this.statuses,
    required this.maxCompactStatuses,
    required this.isTopHalf,
    required this.onOpenStatuses,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final safeMax = math.max(0, maxCompactStatuses);
    final visibleStatuses = statuses.take(safeMax).toList(growable: false);
    final remaining = math.max(0, statuses.length - visibleStatuses.length);

    final horizontalPad = m.r(m.isPortrait ? 5.5 : 4.0);
    final topPad = isTopHalf ? m.r(m.isPortrait ? 5.5 : 4.0) : m.r(m.isPortrait ? 7.0 : 5.5);
    final bottomPad = isTopHalf ? m.r(m.isPortrait ? 7.0 : 5.5) : m.r(m.isPortrait ? 5.5 : 4.0);

    final labelWidget = Padding(
      padding: EdgeInsets.symmetric(horizontal: m.r(2)),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: FieldTypography.ui(
          m,
          size: m.isPortrait ? 8.2 : 7.6,
          fontWeight: FontWeight.w700,
          color: FieldColors.creamText,
        ).copyWith(letterSpacing: 0.35),
      ),
    );

    final lifeWidget = Expanded(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$lifeValue',
            textAlign: TextAlign.center,
            style: FieldTypography.handwritten(
              m,
              size: m.isPortrait ? 31 : 28,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );

    final statusTrayWidget = _CompactStatusTray(
      visibleStatuses: visibleStatuses,
      remaining: remaining,
      ownerFill: backgroundColor,
      ownerAccent: accentColor,
      onOpenStatuses: onOpenStatuses,
    );

    return ColoredBox(
      color: backgroundColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPad,
          topPad,
          horizontalPad,
          bottomPad,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: isTopHalf
              ? [labelWidget, lifeWidget, statusTrayWidget]
              : [statusTrayWidget, lifeWidget, labelWidget],
        ),
      ),
    );
  }
}

class _CompactStatusTray extends StatelessWidget {
  final List<PlayerStatusCounter> visibleStatuses;
  final int remaining;
  final Color ownerFill;
  final Color ownerAccent;
  final VoidCallback onOpenStatuses;

  const _CompactStatusTray({
    required this.visibleStatuses,
    required this.remaining,
    required this.ownerFill,
    required this.ownerAccent,
    required this.onOpenStatuses,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final gap = m.r(m.isPortrait ? 3.0 : 2.2);

    return Tooltip(
      message: 'Ver todos os status',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpenStatuses,
          child: SizedBox(
            height: m.r(m.isPortrait ? 19.5 : 16.5),
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < visibleStatuses.length; i++) ...[
                    _StatusCounterChip(counter: visibleStatuses[i]),
                    if (i < visibleStatuses.length - 1 || remaining > 0)
                      SizedBox(width: gap),
                  ],
                  if (remaining > 0)
                    _RemainingStatusPill(
                      remaining: remaining,
                      ownerFill: ownerFill,
                      ownerAccent: ownerAccent,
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

class _StatusCounterChip extends StatelessWidget {
  final PlayerStatusCounter counter;

  const _StatusCounterChip({required this.counter});

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final iconSize = m.r(m.isPortrait ? 10.5 : 9.2);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: m.r(m.isPortrait ? 4.0 : 3.2),
        vertical: m.r(2.0),
      ),
      decoration: BoxDecoration(
        color: FieldColors.panelSurfaceDeep,
        borderRadius: BorderRadius.circular(m.r(5.5)),
        border: Border.all(
          color: FieldColors.inkOutline,
          width: (1.2 * m.scaleMin).clamp(1.0, 1.8),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CustomPaint(
              painter: _StatusVectorIconPainter(
                kind: counter.iconKind,
                accentColor: counter.accentColor,
              ),
            ),
          ),
          SizedBox(width: m.r(2.2)),
          Text(
            counter.displayValue,
            style: FieldTypography.ui(
              m,
              size: m.isPortrait ? 8.2 : 7.6,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ).copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RemainingStatusPill extends StatelessWidget {
  final int remaining;
  final Color ownerFill;
  final Color ownerAccent;

  const _RemainingStatusPill({
    required this.remaining,
    required this.ownerFill,
    required this.ownerAccent,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final pillBg = ownerFill == FieldColors.opponentFill
        ? const Color(0xFF470E28)
        : const Color(0xFF0A473C);

    return Semantics(
      button: true,
      label: 'Mais $remaining status',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: m.r(m.isPortrait ? 5.0 : 4.2),
          vertical: m.r(2.0),
        ),
        decoration: BoxDecoration(
          color: pillBg,
          borderRadius: BorderRadius.circular(m.r(5.5)),
          border: Border.all(
            color: ownerAccent.withValues(alpha: 0.72),
            width: (1.1 * m.scaleMin).clamp(0.9, 1.6),
          ),
        ),
        child: Text(
          '+$remaining',
          style: FieldTypography.ui(
            m,
            size: m.isPortrait ? 8.2 : 7.6,
            fontWeight: FontWeight.w700,
            color: FieldColors.goldHighlight,
          ).copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Desenha a estrela dourada de 4 pontas no centro da divisória da Placa MK.
class _MkCenterStarPainter extends CustomPainter {
  final Paint _fillPaint = Paint()
    ..color = FieldColors.goldHighlight
    ..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..color = FieldColors.inkOutline
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final outer = math.min(cx, cy) * 0.92;
    final inner = outer * 0.28;

    final path = Path()
      ..moveTo(cx, cy - outer)
      ..lineTo(cx + inner, cy - inner)
      ..lineTo(cx + outer, cy)
      ..lineTo(cx + inner, cy + inner)
      ..lineTo(cx, cy + outer)
      ..lineTo(cx - inner, cy + inner)
      ..lineTo(cx - outer, cy)
      ..lineTo(cx - inner, cy - inner)
      ..close();

    _strokePaint.strokeWidth = (size.shortestSide * 0.14).clamp(1.0, 2.0);
    canvas.drawPath(path, _strokePaint);
    canvas.drawPath(path, _fillPaint);
  }

  @override
  bool shouldRepaint(covariant _MkCenterStarPainter oldDelegate) => false;
}

/// Desenha ícones vetoriais nítidos e de alto contraste para todos os
/// [StatusCounterIconKind] sem depender de fontes externas ou raster borrado.
class _StatusVectorIconPainter extends CustomPainter {
  final StatusCounterIconKind kind;
  final Color accentColor;

  const _StatusVectorIconPainter({
    required this.kind,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = math.min(cx, cy);

    final fillPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (r * 0.24).clamp(1.0, 2.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final darkPaint = Paint()
      ..color = FieldColors.inkOutline
      ..style = PaintingStyle.fill;

    switch (kind) {
      case StatusCounterIconKind.gears:
        // Engrenagem com 8 dentes + miolo escuro.
        const teeth = 8;
        final toothLen = r * 0.96;
        final innerRing = r * 0.60;
        for (var i = 0; i < teeth; i++) {
          final a = (i * 2 * math.pi) / teeth;
          canvas.drawLine(
            Offset(cx + math.cos(a) * innerRing * 0.7, cy + math.sin(a) * innerRing * 0.7),
            Offset(cx + math.cos(a) * toothLen, cy + math.sin(a) * toothLen),
            strokePaint,
          );
        }
        canvas.drawCircle(Offset(cx, cy), innerRing, fillPaint);
        canvas.drawCircle(Offset(cx, cy), r * 0.26, darkPaint);

      case StatusCounterIconKind.coins:
        // Moeda circular dourada com brilho central vertical.
        canvas.drawCircle(Offset(cx, cy), r * 0.88, fillPaint);
        final innerStroke = Paint()
          ..color = FieldColors.inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = (r * 0.22).clamp(0.9, 1.6)
          ..strokeCap = StrokeCap.round;
        canvas.drawCircle(Offset(cx, cy), r * 0.56, innerStroke);
        canvas.drawLine(
          Offset(cx, cy - r * 0.36),
          Offset(cx, cy + r * 0.36),
          innerStroke,
        );

      case StatusCounterIconKind.globalDamage:
        // Espadas cruzadas nítidas.
        final d = r * 0.76;
        canvas.drawLine(Offset(cx - d, cy + d), Offset(cx + d, cy - d), strokePaint);
        canvas.drawLine(Offset(cx + d, cy + d), Offset(cx - d, cy - d), strokePaint);
        // Guardas curtas nas empunhaduras.
        final g = r * 0.32;
        canvas.drawLine(Offset(cx - d + g, cy + d), Offset(cx - d, cy + d - g), strokePaint);
        canvas.drawLine(Offset(cx + d - g, cy + d), Offset(cx + d, cy + d - g), strokePaint);

      case StatusCounterIconKind.globalDefense:
        // Escudo heráldico.
        final shield = Path()
          ..moveTo(cx, cy - r * 0.86)
          ..lineTo(cx + r * 0.76, cy - r * 0.48)
          ..lineTo(cx + r * 0.68, cy + r * 0.16)
          ..quadraticBezierTo(cx + r * 0.42, cy + r * 0.68, cx, cy + r * 0.90)
          ..quadraticBezierTo(cx - r * 0.42, cy + r * 0.68, cx - r * 0.68, cy + r * 0.16)
          ..lineTo(cx - r * 0.76, cy - r * 0.48)
          ..close();
        canvas.drawPath(shield, fillPaint);
        final ridge = Paint()
          ..color = FieldColors.inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = (r * 0.18).clamp(0.8, 1.4);
        canvas.drawLine(Offset(cx, cy - r * 0.56), Offset(cx, cy + r * 0.56), ridge);

      case StatusCounterIconKind.corruption:
        // Gota/chama sombria de corrupção.
        final drop = Path()
          ..moveTo(cx, cy - r * 0.88)
          ..quadraticBezierTo(cx + r * 0.85, cy + r * 0.10, cx, cy + r * 0.88)
          ..quadraticBezierTo(cx - r * 0.85, cy + r * 0.10, cx, cy - r * 0.88)
          ..close();
        canvas.drawPath(drop, fillPaint);
        canvas.drawCircle(Offset(cx, cy + r * 0.18), r * 0.22, darkPaint);

      case StatusCounterIconKind.cycleDelay:
        // Ampulheta temporal.
        final topTri = Path()
          ..moveTo(cx - r * 0.66, cy - r * 0.78)
          ..lineTo(cx + r * 0.66, cy - r * 0.78)
          ..lineTo(cx, cy)
          ..close();
        final botTri = Path()
          ..moveTo(cx - r * 0.66, cy + r * 0.78)
          ..lineTo(cx + r * 0.66, cy + r * 0.78)
          ..lineTo(cx, cy)
          ..close();
        canvas.drawPath(topTri, fillPaint);
        canvas.drawPath(botTri, strokePaint);

      case StatusCounterIconKind.arcaneCharges:
        // Losango arcano cintilante.
        final diamond = Path()
          ..moveTo(cx, cy - r * 0.90)
          ..lineTo(cx + r * 0.72, cy)
          ..lineTo(cx, cy + r * 0.90)
          ..lineTo(cx - r * 0.72, cy)
          ..close();
        canvas.drawPath(diamond, fillPaint);
        canvas.drawCircle(Offset(cx, cy), r * 0.22, darkPaint);

      case StatusCounterIconKind.regeneration:
        // Cruz de cura nítida (sem ícone de coração).
        final bar = r * 0.30;
        final len = r * 0.80;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: len * 2, height: bar * 2),
            Radius.circular(bar * 0.5),
          ),
          fillPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy), width: bar * 2, height: len * 2),
            Radius.circular(bar * 0.5),
          ),
          fillPaint,
        );

      case StatusCounterIconKind.custom:
        // Estrela de 4 pontas.
        final inner = r * 0.32;
        final star = Path()
          ..moveTo(cx, cy - r * 0.88)
          ..lineTo(cx + inner, cy - inner)
          ..lineTo(cx + r * 0.88, cy)
          ..lineTo(cx + inner, cy + inner)
          ..lineTo(cx, cy + r * 0.88)
          ..lineTo(cx - inner, cy + inner)
          ..lineTo(cx - r * 0.88, cy)
          ..lineTo(cx - inner, cy - inner)
          ..close();
        canvas.drawPath(star, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StatusVectorIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.accentColor != accentColor;
  }
}
