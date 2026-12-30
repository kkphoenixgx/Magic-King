import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Camada 5 da `FieldScreen`: Drawer sólido deslizante da esquerda com a lista
/// completa de efeitos `1vB` ativos e em fila (`RF-UI-09`).
///
/// Abre em `240ms easeOutCubic` quando `service.isOneVsBDrawerOpen == true`,
/// fecha ao tocar no scrim, na aba `< FECHAR` ou ao arrastar para a esquerda.
/// Zero glassmorphism.
class FieldOneVsBDrawerPartial extends StatefulWidget {
  final IFieldBattleService service;
  final ValueChanged<OneVsBEntry> onInspectOneVsB;

  const FieldOneVsBDrawerPartial({
    super.key,
    required this.service,
    required this.onInspectOneVsB,
  });

  @override
  State<FieldOneVsBDrawerPartial> createState() =>
      _FieldOneVsBDrawerPartialState();
}

class _FieldOneVsBDrawerPartialState extends State<FieldOneVsBDrawerPartial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideCurve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: widget.service.isOneVsBDrawerOpen ? 1.0 : 0.0,
    );
    _slideCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    widget.service.addListener(_syncDrawerAnimation);
  }

  @override
  void didUpdateWidget(covariant FieldOneVsBDrawerPartial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_syncDrawerAnimation);
      widget.service.addListener(_syncDrawerAnimation);
      _syncDrawerAnimation();
    }
  }

  void _syncDrawerAnimation() {
    if (!mounted) return;
    if (widget.service.isOneVsBDrawerOpen) {
      if (_controller.status != AnimationStatus.forward &&
          _controller.value < 1.0) {
        _controller.forward();
      }
    } else {
      if (_controller.status != AnimationStatus.reverse &&
          _controller.value > 0.0) {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_syncDrawerAnimation);
    _controller.dispose();
    super.dispose();
  }

  void _closeDrawer() {
    widget.service.setOneVsBDrawerOpen(false);
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if ((details.primaryVelocity ?? 0.0) < -220) {
      _closeDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final drawerWidth =
        m.viewportSize.width * (m.isPortrait ? 0.80 : 0.38);
    final closeTabWidth = m.r(m.isPortrait ? 30 : 34);

    return AnimatedBuilder(
      animation: Listenable.merge([_controller, widget.service]),
      builder: (context, _) {
        if (_controller.isDismissed && !widget.service.isOneVsBDrawerOpen) {
          return const SizedBox.shrink();
        }

        final t = _slideCurve.value;
        final isInteractive = widget.service.isOneVsBDrawerOpen;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Scrim escurecido clicável para fechar
            IgnorePointer(
              ignoring: !isInteractive,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeDrawer,
                child: ColoredBox(
                  color: Color.fromRGBO(6, 3, 14, 0.58 * t),
                ),
              ),
            ),

            // Painel sólido + aba < FECHAR deslizando da esquerda
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: math.min(
                m.viewportSize.width,
                drawerWidth + closeTabWidth,
              ),
              child: FractionalTranslation(
                translation: Offset(-(1.0 - t), 0.0),
                child: RepaintBoundary(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragEnd: _handleHorizontalDragEnd,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _OneVsBDrawerPanel(
                            entries: widget.service.oneVsBEntries,
                            onInspectOneVsB: widget.onInspectOneVsB,
                          ),
                        ),
                        Center(
                          child: _OneVsBCloseTab(
                            width: closeTabWidth,
                            onTap: _closeDrawer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OneVsBDrawerPanel extends StatelessWidget {
  final List<OneVsBEntry> entries;
  final ValueChanged<OneVsBEntry> onInspectOneVsB;

  const _OneVsBDrawerPanel({
    required this.entries,
    required this.onInspectOneVsB,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return FieldSolidPanel(
      color: FieldColors.panelSurface,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.4,
      borderRadius: BorderRadius.horizontal(
        right: Radius.circular(m.r(14)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Cabeçalho
          ColoredBox(
            color: FieldColors.panelSurfaceDeep,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: m.r(14),
                vertical: m.r(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'EFEITOS 1vB & PILHA',
                            maxLines: 1,
                            style: FieldTypography.title(
                              m,
                              size: m.isPortrait ? 15 : 16,
                              color: FieldColors.creamText,
                            ),
                          ),
                        ),
                        SizedBox(height: m.r(2.5)),
                        Text(
                          '${entries.length} efeitos registrados na batalha',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FieldTypography.ui(
                            m,
                            size: 9.2,
                            fontWeight: FontWeight.w500,
                            color: FieldColors.mutedLavender,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: m.r(8)),
                  FieldSolidPanel(
                    padding: EdgeInsets.symmetric(
                      horizontal: m.r(8),
                      vertical: m.r(4),
                    ),
                    color: FieldColors.panelSurfaceElevated,
                    borderColor: FieldColors.inkOutline,
                    borderWidth: 1.6,
                    borderRadius: BorderRadius.circular(m.r(7)),
                    boxShadow: const [],
                    child: Text(
                      '${entries.length}',
                      style: FieldTypography.ui(
                        m,
                        size: 11.5,
                        fontWeight: FontWeight.w700,
                        color: FieldColors.goldHighlight,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: (2.0 * m.scaleMin).clamp(1.5, 2.6),
            color: FieldColors.inkOutline,
          ),
          // Lista completa de entradas 1vB
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(m.r(18)),
                      child: Text(
                        'Nenhum efeito 1vB ativo nesta batalha.',
                        textAlign: TextAlign.center,
                        style: FieldTypography.ui(
                          m,
                          size: 11,
                          fontWeight: FontWeight.w500,
                          color: FieldColors.mutedLavender,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(m.r(12)),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => SizedBox(height: m.r(8)),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _OneVsBDrawerEntryCard(
                        entry: entry,
                        onTap: () => onInspectOneVsB(entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _OneVsBDrawerEntryCard extends StatelessWidget {
  final OneVsBEntry entry;
  final VoidCallback onTap;

  const _OneVsBDrawerEntryCard({
    required this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final isOpponent = entry.owner == CardOwner.opponent;
    final ownerColor =
        isOpponent ? FieldColors.opponentAccent : FieldColors.playerAccent;
    final ownerFill =
        isOpponent ? FieldColors.opponentFill : FieldColors.playerFill;
    final ownerLabel = isOpponent ? 'OPONENTE' : 'VOCÊ';
    final medallionDim = m.r(26);

    return Semantics(
      button: true,
      label: '${entry.title}, de $ownerLabel. ${entry.summary}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: FieldSolidPanel(
            color: entry.isActive
                ? FieldColors.panelSurfaceElevated
                : FieldColors.panelSurfaceDeep,
            borderColor: FieldColors.inkOutline,
            borderWidth: 2.0,
            borderRadius: BorderRadius.circular(m.r(10)),
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.zero,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: m.r(4.5),
                    color: entry.isActive
                        ? ownerColor
                        : FieldColors.queueViolet,
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: m.r(10),
                        vertical: m.r(9),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: medallionDim,
                            height: medallionDim,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: ElementMedallionBadge(
                                assetPath: entry.elementAssetPath,
                                size: 24,
                                showGlow: false,
                                borderWidth: 1.4,
                              ),
                            ),
                          ),
                          SizedBox(width: m.r(9)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FieldTypography.ui(
                                          m,
                                          size: 11.2,
                                          fontWeight: FontWeight.w700,
                                          color: FieldColors.creamText,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: m.r(6)),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: m.r(5.5),
                                        vertical: m.r(2),
                                      ),
                                      decoration: BoxDecoration(
                                        color: ownerFill,
                                        borderRadius:
                                            BorderRadius.circular(m.r(5)),
                                        border: Border.all(
                                          color: FieldColors.inkOutline,
                                          width: 1.1,
                                        ),
                                      ),
                                      child: Text(
                                        ownerLabel,
                                        style: FieldTypography.ui(
                                          m,
                                          size: 7.4,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: m.r(3.5)),
                                Text(
                                  entry.summary,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: FieldTypography.ui(
                                    m,
                                    size: 9.4,
                                    fontWeight: FontWeight.w500,
                                    color: FieldColors.mutedLavender,
                                  ),
                                ),
                                SizedBox(height: m.r(5)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: m.r(5.5),
                                    vertical: m.r(1.5),
                                  ),
                                  decoration: BoxDecoration(
                                    color: FieldColors.panelSurfaceDeep,
                                    borderRadius:
                                        BorderRadius.circular(m.r(5)),
                                    border: Border.all(
                                      color: entry.isActive
                                          ? FieldColors.goldHighlight
                                              .withValues(alpha: 0.65)
                                          : FieldColors.queueViolet
                                              .withValues(alpha: 0.75),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    entry.isActive ? '1vB ATIVO' : 'EM FILA',
                                    style: FieldTypography.ui(
                                      m,
                                      size: 7.2,
                                      fontWeight: FontWeight.w700,
                                      color: entry.isActive
                                          ? FieldColors.goldHighlight
                                          : FieldColors.queueViolet,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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

class _OneVsBCloseTab extends StatelessWidget {
  final double width;
  final VoidCallback onTap;

  const _OneVsBCloseTab({
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Tooltip(
      message: 'Fechar 1vB',
      child: Semantics(
        button: true,
        label: 'Fechar 1vB',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: width,
              height: m.r(m.isPortrait ? 86 : 90),
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.3,
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(m.r(10)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: m.r(3),
                vertical: m.r(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: m.r(12),
                    height: m.r(12),
                    child: CustomPaint(
                      painter: _ChevronLeftTabPainter(
                        color: Colors.white,
                        strokeWidth: (2.2 * m.scaleMin).clamp(1.6, 3.0),
                      ),
                    ),
                  ),
                  SizedBox(height: m.r(8)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'FECHAR',
                      style: FieldTypography.ui(
                        m,
                        size: 7.4,
                        fontWeight: FontWeight.w700,
                        color: FieldColors.goldHighlight,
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

class _ChevronLeftTabPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _ChevronLeftTabPainter({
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
      ..moveTo(size.width * 0.70, size.height * 0.14)
      ..lineTo(size.width * 0.30, size.height * 0.50)
      ..lineTo(size.width * 0.70, size.height * 0.86);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronLeftTabPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
