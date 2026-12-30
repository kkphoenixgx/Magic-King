import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/screens/field/components/field_cycle_handle.dart';
import 'package:magic_king/screens/field/components/field_deck_pile_widget.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_mk_life_plate.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_cycle_chat_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Camada 4 da `FieldScreen`: HUD sólida periférica (`RF-UI-07` a `RF-UI-11`).
///
/// Adapta-se automaticamente entre Landscape (`915×412`) e Portrait (`412×915`)
/// ancorando cada bloco estritamente nas bordas via `Positioned` para manter o
/// tabuleiro central 100% livre e clicável. Zero glassmorphism.
class FieldHudPartial extends StatelessWidget {
  final IFieldBattleService service;
  final VoidCallback onOpenStatuses;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenMatchMenu;
  final ValueChanged<OneVsBEntry> onInspectOneVsB;

  const FieldHudPartial({
    super.key,
    required this.service,
    required this.onOpenStatuses,
    required this.onOpenChat,
    required this.onOpenMatchMenu,
    required this.onInspectOneVsB,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        if (m.isPortrait) {
          return _PortraitFieldHud(
            service: service,
            onOpenStatuses: onOpenStatuses,
            onOpenChat: onOpenChat,
            onOpenMatchMenu: onOpenMatchMenu,
          );
        }
        return _LandscapeFieldHud(
          service: service,
          onOpenStatuses: onOpenStatuses,
          onOpenChat: onOpenChat,
          onOpenMatchMenu: onOpenMatchMenu,
          onInspectOneVsB: onInspectOneVsB,
        );
      },
    );
  }
}

class _LandscapeFieldHud extends StatelessWidget {
  final IFieldBattleService service;
  final VoidCallback onOpenStatuses;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenMatchMenu;
  final ValueChanged<OneVsBEntry> onInspectOneVsB;

  const _LandscapeFieldHud({
    required this.service,
    required this.onOpenStatuses,
    required this.onOpenChat,
    required this.onOpenMatchMenu,
    required this.onInspectOneVsB,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final visibleOneVsB = service.oneVsBEntries.take(3).toList(growable: false);
    final overflowOneVsB =
        service.oneVsBEntries.length > 3 ? service.oneVsBEntries.length - 3 : 0;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // Botão discreto de Menu da Partida (canto superior esquerdo)
        Positioned(
          left: m.w(10),
          top: m.h(10),
          child: _MatchMenuButton(onTap: onOpenMatchMenu),
        ),

        // Deck Oponente (topo esquerdo)
        Positioned(
          left: m.w(82),
          top: m.h(10),
          child: FieldDeckPileWidget(
            count: service.opponentDeckCount,
            owner: CardOwner.opponent,
            width: m.w(52),
            height: m.h(78),
            showLongLabel: false,
          ),
        ),

        // Coluna 1vB (extrema esquerda)
        Positioned(
          left: m.w(8),
          top: m.h(98),
          width: m.w(52),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < visibleOneVsB.length; i++) ...[
                _OneVsBCompactCard(
                  entry: visibleOneVsB[i],
                  height: m.h(34),
                  onTap: () => onInspectOneVsB(visibleOneVsB[i]),
                ),
                if (i < visibleOneVsB.length - 1 || overflowOneVsB > 0)
                  SizedBox(height: m.h(5)),
              ],
              if (overflowOneVsB > 0)
                _OneVsBOverflowPill(
                  overflowCount: overflowOneVsB,
                  height: m.h(32),
                  onTap: service.toggleOneVsBDrawer,
                ),
            ],
          ),
        ),

        // Placa MK central esquerda (2 status compactos + +N)
        Positioned(
          left: m.w(65),
          top: m.h(98),
          width: m.w(80),
          height: m.h(160),
          child: FieldMkLifePlate(
            opponentName: service.opponentName,
            opponentSubtitle: service.opponentSubtitle,
            opponentLife: service.opponentLife,
            opponentStatuses: service.opponentStatuses,
            playerName: service.playerName,
            playerSubtitle: service.playerSubtitle,
            playerLife: service.playerLife,
            playerStatuses: service.playerStatuses,
            onOpenStatuses: onOpenStatuses,
            maxCompactStatuses: 2,
          ),
        ),

        // Pilhas laterais de reserva (oponente em cima, jogador em baixo; terminam em x=189, sem invadir x=194)
        Positioned(
          left: m.w(149),
          top: m.h(104),
          child: FieldReservePileSlot(
            count: service.opponentReserveCount,
            owner: CardOwner.opponent,
            width: m.w(40),
            height: m.h(62),
          ),
        ),
        Positioned(
          left: m.w(149),
          top: m.h(184),
          child: FieldReservePileSlot(
            count: service.playerReserveCount,
            owner: CardOwner.player,
            width: m.w(40),
            height: m.h(62),
          ),
        ),

        // Preview compacto do Chat (inferior esquerdo)
        Positioned(
          left: m.w(8),
          top: m.h(270),
          width: m.w(98),
          height: m.h(48),
          child: _ChatPreviewCard(
            latestMessage: service.latestChatMessage,
            unreadCount: service.unreadChatCount,
            singleLine: false,
            onTap: onOpenChat,
          ),
        ),

        // Deck Jogador (base esquerda, ao lado do chat)
        Positioned(
          left: m.w(112),
          top: m.h(266),
          child: FieldDeckPileWidget(
            count: service.playerDeckCount,
            owner: CardOwner.player,
            width: m.w(52),
            height: m.h(80),
            showLongLabel: false,
          ),
        ),

        // Alça Ciclo Temporal & DUB ALL (extrema direita centralizada; largura 46 -> termina em right=48)
        Positioned(
          right: m.w(2),
          top: 0,
          bottom: 0,
          child: Center(
            child: FieldCycleHandle(
              opponentCount: service.opponentCycleCount,
              playerCount: service.playerCycleCount,
              dubAllEnabled:
                  !service.dubAllUsedThisTurn && service.playerCycleCount > 0,
              onOpenDrawer: service.toggleCycleDrawer,
              onDubAllTap: service.dubAllPlayerCycle,
            ),
          ),
        ),
      ],
    );
  }
}

class _PortraitFieldHud extends StatelessWidget {
  final IFieldBattleService service;
  final VoidCallback onOpenStatuses;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenMatchMenu;

  const _PortraitFieldHud({
    required this.service,
    required this.onOpenStatuses,
    required this.onOpenChat,
    required this.onOpenMatchMenu,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // Botão discreto de Menu da Partida (canto superior esquerdo)
        Positioned(
          left: m.w(10),
          top: m.h(56),
          child: _MatchMenuButton(onTap: onOpenMatchMenu),
        ),

        // Aba lateral esquerda > 1vB
        Positioned(
          left: 0,
          top: m.h(390),
          child: _PortraitOneVsBHandle(
            entryCount: service.oneVsBEntries.length,
            onTap: service.toggleOneVsBDrawer,
          ),
        ),

        // Reserva + Deck Oponente (topo do bloco esquerdo)
        Positioned(
          left: m.w(18),
          top: m.h(188),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FieldReservePileSlot(
                count: service.opponentReserveCount,
                owner: CardOwner.opponent,
                width: m.w(62),
                height: m.h(112),
              ),
              SizedBox(width: m.w(10)),
              FieldDeckPileWidget(
                count: service.opponentDeckCount,
                owner: CardOwner.opponent,
                width: m.w(66),
                height: m.h(112),
                showLongLabel: true,
              ),
            ],
          ),
        ),

        // Placa MK (3 status compactos + +N)
        Positioned(
          left: m.w(30),
          top: m.h(332),
          width: m.w(132),
          height: m.h(192),
          child: FieldMkLifePlate(
            opponentName: service.opponentName,
            opponentSubtitle: service.opponentSubtitle,
            opponentLife: service.opponentLife,
            opponentStatuses: service.opponentStatuses,
            playerName: service.playerName,
            playerSubtitle: service.playerSubtitle,
            playerLife: service.playerLife,
            playerStatuses: service.playerStatuses,
            onOpenStatuses: onOpenStatuses,
            maxCompactStatuses: 3,
          ),
        ),

        // Preview compacto do Chat (logo abaixo da Placa MK)
        Positioned(
          left: m.w(18),
          top: m.h(538),
          width: m.w(144),
          height: m.h(34),
          child: _ChatPreviewCard(
            latestMessage: service.latestChatMessage,
            unreadCount: service.unreadChatCount,
            singleLine: true,
            onTap: onOpenChat,
          ),
        ),

        // Reserva + Deck Jogador (base do bloco esquerdo)
        Positioned(
          left: m.w(18),
          top: m.h(588),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FieldReservePileSlot(
                count: service.playerReserveCount,
                owner: CardOwner.player,
                width: m.w(62),
                height: m.h(112),
              ),
              SizedBox(width: m.w(10)),
              FieldDeckPileWidget(
                count: service.playerDeckCount,
                owner: CardOwner.player,
                width: m.w(66),
                height: m.h(112),
                showLongLabel: true,
              ),
            ],
          ),
        ),

        // Alça Ciclo Temporal & DUB ALL (borda direita centralizada)
        Positioned(
          right: m.w(4),
          top: 0,
          bottom: 0,
          child: Center(
            child: FieldCycleHandle(
              opponentCount: service.opponentCycleCount,
              playerCount: service.playerCycleCount,
              dubAllEnabled:
                  !service.dubAllUsedThisTurn && service.playerCycleCount > 0,
              onOpenDrawer: service.toggleCycleDrawer,
              onDubAllTap: service.dubAllPlayerCycle,
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchMenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const _MatchMenuButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final dim = m.r(m.isPortrait ? 30 : 28);

    return Tooltip(
      message: 'Menu da Partida',
      child: Semantics(
        button: true,
        label: 'Menu da Partida',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: dim,
              height: dim,
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.0,
              borderRadius: BorderRadius.circular(m.r(8)),
              alignment: Alignment.center,
              child: Icon(
                AppIcons.settings,
                size: m.r(14.5),
                color: FieldColors.creamText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OneVsBCompactCard extends StatelessWidget {
  final OneVsBEntry entry;
  final double height;
  final VoidCallback onTap;

  const _OneVsBCompactCard({
    required this.entry,
    required this.height,
    required this.onTap,
  });

  Color get _stripeColor {
    if (!entry.isActive) return FieldColors.queueViolet;
    return entry.owner == CardOwner.opponent
        ? FieldColors.opponentAccent
        : FieldColors.playerAccent;
  }

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);
    final medallionDim = m.r(18);

    return Tooltip(
      message: entry.title,
      child: Semantics(
        button: true,
        label: 'Efeito 1vB ${entry.title}',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: double.infinity,
              height: height,
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.2,
              borderRadius: BorderRadius.circular(m.r(9)),
              clipBehavior: Clip.antiAlias,
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  Container(
                    width: m.r(3.6),
                    color: _stripeColor,
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: m.r(4.5)),
                      child: Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '1vB',
                                style: FieldTypography.handwritten(
                                  m,
                                  size: 11.2,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: m.r(2)),
                          SizedBox(
                            width: medallionDim,
                            height: medallionDim,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: ElementMedallionBadge(
                                assetPath: entry.elementAssetPath,
                                size: 20,
                                showGlow: false,
                                borderWidth: 1.3,
                              ),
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

class _OneVsBOverflowPill extends StatelessWidget {
  final int overflowCount;
  final double height;
  final VoidCallback onTap;

  const _OneVsBOverflowPill({
    required this.overflowCount,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Tooltip(
      message: 'Abrir pilha completa 1vB',
      child: Semantics(
        button: true,
        label: 'Pilha 1vB com mais $overflowCount efeitos',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: double.infinity,
              height: height,
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.2,
              borderRadius: BorderRadius.circular(m.r(9)),
              clipBehavior: Clip.antiAlias,
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  Container(
                    width: m.r(3.6),
                    color: FieldColors.goldHighlight,
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: m.r(4)),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'pilha (+$overflowCount)',
                          style: FieldTypography.handwritten(
                            m,
                            size: 10.4,
                            color: FieldColors.creamText,
                          ),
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
    );
  }
}

class _PortraitOneVsBHandle extends StatelessWidget {
  final int entryCount;
  final VoidCallback onTap;

  const _PortraitOneVsBHandle({
    required this.entryCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Tooltip(
      message: 'Abrir 1vB',
      child: Semantics(
        button: true,
        label: 'Abrir 1vB ($entryCount efeitos)',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: FieldSolidPanel(
              width: m.w(24),
              height: m.h(80),
              color: FieldColors.panelSurface,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.2,
              borderRadius: BorderRadius.horizontal(
                right: Radius.circular(m.r(10)),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: m.r(2),
                vertical: m.r(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.chevronRight,
                    size: m.r(13),
                    color: FieldColors.playerAccent,
                  ),
                  SizedBox(height: m.r(5)),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '1vB',
                      style: FieldTypography.ui(
                        m,
                        size: 8.6,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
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

class _ChatPreviewCard extends StatelessWidget {
  final DuelChatMessage? latestMessage;
  final int unreadCount;
  final bool singleLine;
  final VoidCallback onTap;

  const _ChatPreviewCard({
    required this.latestMessage,
    required this.unreadCount,
    required this.singleLine,
    required this.onTap,
  });

  String get _formattedSnippet {
    final msg = latestMessage;
    if (msg == null) return 'Sem mensagens';
    if (msg.isSystemEvent) return msg.text;
    return '${msg.senderName}: ${msg.text}';
  }

  @override
  Widget build(BuildContext context) {
    final m = FieldMetrics.of(context);

    return Tooltip(
      message: 'Abrir Chat do Duelo',
      child: Semantics(
        button: true,
        label: 'Chat do duelo. $_formattedSnippet',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                FieldSolidPanel(
                  width: double.infinity,
                  height: double.infinity,
                  color: FieldColors.panelSurface,
                  borderColor: FieldColors.inkOutline,
                  borderWidth: 2.2,
                  borderRadius: BorderRadius.circular(m.r(10)),
                  clipBehavior: Clip.antiAlias,
                  padding: EdgeInsets.zero,
                  child: Row(
                    children: [
                      Container(
                        width: m.r(3.6),
                        color: FieldColors.playerAccent,
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: m.r(6),
                            vertical: m.r(singleLine ? 3 : 4),
                          ),
                          child: singleLine
                              ? Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'chat · $_formattedSnippet',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: FieldTypography.handwritten(
                                          m,
                                          size: 10.2,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: m.r(3)),
                                    _ChatChevronLeft(size: m.r(10)),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'chat',
                                            maxLines: 1,
                                            style: FieldTypography.handwritten(
                                              m,
                                              size: 11.4,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(height: m.r(2)),
                                          Text(
                                            _formattedSnippet,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: FieldTypography.ui(
                                              m,
                                              size: 8.2,
                                              fontWeight: FontWeight.w500,
                                              color: FieldColors.mutedLavender,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: m.r(3)),
                                    _ChatChevronLeft(size: m.r(11)),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: -m.r(4),
                    top: -m.r(5),
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: m.r(16),
                        minHeight: m.r(16),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: m.r(4),
                        vertical: m.r(1),
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: FieldColors.dubMagenta,
                        borderRadius: BorderRadius.circular(m.r(99)),
                        border: Border.all(
                          color: FieldColors.inkOutline,
                          width: (1.5 * m.scaleMin).clamp(1.1, 2.2),
                        ),
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: FieldTypography.ui(
                          m,
                          size: 8.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatChevronLeft extends StatelessWidget {
  final double size;

  const _ChatChevronLeft({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ThinChevronLeftPainter(
          color: FieldColors.playerAccent,
        ),
      ),
    );
  }
}

class _ThinChevronLeftPainter extends CustomPainter {
  final Color color;

  const _ThinChevronLeftPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.shortestSide * 0.19).clamp(1.3, 2.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.68, size.height * 0.16)
      ..lineTo(size.width * 0.30, size.height * 0.50)
      ..lineTo(size.width * 0.68, size.height * 0.84);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ThinChevronLeftPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
