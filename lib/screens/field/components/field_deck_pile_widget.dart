import 'package:flutter/material.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';

/// Asset canônico do verso da carta exibido nos decks e pilhas de reserva.
const String kFieldCardBackAsset =
    'assets/images/cards/fundo/placeholder_fundo.png';

/// Widget de pilha de Deck real com camadas físicas deslocadas, verso real da
/// carta e badge sólido de contagem (`x14` em Landscape ou `DECK 14` em
/// Portrait, `RF-UI-08`).
class FieldDeckPileWidget extends StatelessWidget {
  final int count;
  final CardOwner owner;
  final double width;
  final double height;
  final bool showLongLabel;
  final VoidCallback? onTap;

  const FieldDeckPileWidget({
    super.key,
    required this.count,
    required this.owner,
    required this.width,
    required this.height,
    required this.showLongLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final accentColor = owner == CardOwner.opponent
        ? FieldColors.opponentAccent
        : FieldColors.playerAccent;
    final badgeFill = FieldColors.inkOutline;
    final radius = BorderRadius.circular(m.r(7));
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round().clamp(48, 256);

    final labelText = showLongLabel ? 'DECK $count' : 'x$count';
    final stackStepX = (1.6 * m.scaleMin).clamp(1.0, 2.5);
    final stackStepY = (1.8 * m.scaleMin).clamp(1.2, 2.8);
    final outlineStroke = (1.8 * m.scaleMin).clamp(1.2, 2.6);
    final accentStroke = (1.6 * m.scaleMin).clamp(1.1, 2.4);

    final pile = SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Camada traseira 2 (efeito físico de pilha)
          if (count >= 3)
            Positioned(
              left: stackStepX * 2,
              top: stackStepY * 2,
              right: -stackStepX * 2,
              bottom: -stackStepY * 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: FieldColors.panelSurfaceDeep,
                  borderRadius: radius,
                  border: Border.all(
                    color: FieldColors.inkOutline,
                    width: outlineStroke,
                  ),
                ),
              ),
            ),
          // Camada intermediária 1
          if (count >= 2)
            Positioned(
              left: stackStepX,
              top: stackStepY,
              right: -stackStepX,
              bottom: -stackStepY,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: FieldColors.panelSurface,
                  borderRadius: radius,
                  border: Border.all(
                    color: FieldColors.inkOutline,
                    width: outlineStroke,
                  ),
                ),
              ),
            ),
          // Carta do topo do Deck
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: FieldColors.panelSurfaceDeep,
                borderRadius: radius,
                border: Border.all(
                  color: FieldColors.inkOutline,
                  width: outlineStroke,
                ),
                boxShadow: [
                  BoxShadow(
                    color: FieldColors.contactShadow,
                    offset: Offset(0, 3.0 * m.scaleMin),
                    blurRadius: 6.0 * m.scaleMin,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all((outlineStroke * 0.75).clamp(1.0, 2.0)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    (m.r(7) - 1.5).clamp(3.0, 12.0),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (count > 0)
                        Image.asset(
                          kFieldCardBackAsset,
                          fit: BoxFit.cover,
                          cacheWidth: cacheWidth,
                          filterQuality: FilterQuality.medium,
                        )
                      else
                        const ColoredBox(color: FieldColors.panelSurfaceDeep),
                      // Borda de acento semântica (#FF6B81 / #33E8B2)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              (m.r(7) - 1.5).clamp(3.0, 12.0),
                            ),
                            border: Border.all(
                              color: accentColor,
                              width: accentStroke,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Badge sólido escuro na base com contagem (x14 / DECK 14)
          Positioned(
            left: m.r(3),
            right: m.r(3),
            bottom: m.r(3),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: m.r(showLongLabel ? 5.5 : 6.0),
                  vertical: m.r(2.0),
                ),
                decoration: BoxDecoration(
                  color: badgeFill,
                  borderRadius: BorderRadius.circular(m.r(5.5)),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                    width: (0.9 * m.scaleMin).clamp(0.7, 1.3),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    labelText,
                    maxLines: 1,
                    style: FieldTypography.ui(
                      m,
                      size: showLongLabel ? 7.6 : 8.4,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final semantic = Semantics(
      label: owner == CardOwner.opponent
          ? 'Deck do oponente com $count cartas'
          : 'Seu deck com $count cartas',
      button: onTap != null,
      child: pile,
    );

    if (onTap == null) return semantic;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: semantic,
      ),
    );
  }
}

/// Slot visual sólido adjacente de reserva/pilha auxiliar com moldura
/// `#FF6B81` (oponente) ou `#33E8B2` (jogador) e verso real da carta
/// (`RF-UI-08`).
class FieldReservePileSlot extends StatelessWidget {
  final int count;
  final CardOwner owner;
  final double width;
  final double height;
  final VoidCallback? onTap;

  const FieldReservePileSlot({
    super.key,
    required this.count,
    required this.owner,
    required this.width,
    required this.height,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final accentColor = owner == CardOwner.opponent
        ? FieldColors.opponentAccent
        : FieldColors.playerAccent;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (width * dpr).round().clamp(48, 256);
    final innerRadius = BorderRadius.circular(m.r(5.5));
    final accentStroke = (1.6 * m.scaleMin).clamp(1.1, 2.3);

    final slot = FieldSolidPanel(
      width: width,
      height: height,
      color: FieldColors.panelSurfaceDeep,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.3,
      borderRadius: BorderRadius.circular(m.r(8)),
      padding: EdgeInsets.all(m.r(2.4)),
      child: ClipRRect(
        borderRadius: innerRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (count > 0)
              Image.asset(
                kFieldCardBackAsset,
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                filterQuality: FilterQuality.medium,
              )
            else
              const ColoredBox(color: FieldColors.panelSurface),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: innerRadius,
                  border: Border.all(
                    color: count > 0
                        ? accentColor
                        : accentColor.withValues(alpha: 0.45),
                    width: accentStroke,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final semantic = Semantics(
      label: owner == CardOwner.opponent
          ? 'Pilha auxiliar do oponente com $count cartas'
          : 'Sua pilha auxiliar com $count cartas',
      button: onTap != null,
      child: slot,
    );

    if (onTap == null) return semantic;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: semantic,
      ),
    );
  }
}
