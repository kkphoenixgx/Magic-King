import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/screens/field/components/field_metrics.dart';
import 'package:magic_king/screens/field/components/field_solid_panel.dart';
import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_cycle_chat_models.dart';
import 'package:magic_king/screens/field/models/field_hud_models.dart';
import 'package:magic_king/screens/field/services/card_metadata_cache_service.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';

/// Popover 100% sólido de contadores & status infinitos (`RF-UI-07`).
///
/// Suporta listas extensas (15+ status) em Landscape (`915×412`) e Portrait
/// (`412×915`) sem quebrar a HUD nem introduzir glassmorphism.
class InfiniteStatusPopover extends StatelessWidget {
  final String opponentName;
  final int opponentLife;
  final List<PlayerStatusCounter> opponentStatuses;
  final String playerName;
  final int playerLife;
  final List<PlayerStatusCounter> playerStatuses;
  final VoidCallback onClose;

  const InfiniteStatusPopover({
    super.key,
    required this.opponentName,
    required this.opponentLife,
    required this.opponentStatuses,
    this.playerName = 'VOCÊ',
    required this.playerLife,
    required this.playerStatuses,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final viewport = metrics.viewportSize;
    final isPortrait = metrics.isPortrait;

    final maxWidth = isPortrait
        ? math.min(metrics.w(380), math.max(260.0, viewport.width - 24.0))
        : math.min(metrics.w(540), math.max(320.0, viewport.width - 36.0));
    final maxHeight = isPortrait
        ? math.min(metrics.h(680), math.max(300.0, viewport.height - 56.0))
        : math.min(metrics.h(382), math.max(220.0, viewport.height - 20.0));

    return _SolidModalBackdrop(
      onDismiss: onClose,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: FieldSolidPanel(
          color: FieldColors.panelSurface,
          borderColor: FieldColors.inkOutline,
          borderWidth: 2.4,
          borderRadius: BorderRadius.circular(metrics.r(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SolidModalHeader(
                title: 'CONTADORES & STATUS ATIVOS',
                subtitle:
                    'Expansível p/ infinitos efeitos de cartas (via backend)',
                onClose: onClose,
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.r(16),
                    vertical: metrics.r(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'OPONENTE (${opponentName.toUpperCase()} · $opponentLife VIDA)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FieldTypography.ui(
                          metrics,
                          size: isPortrait ? 11.5 : 11.0,
                          color: FieldColors.opponentAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: metrics.r(8)),
                      _StatusCounterGrid(
                        counters: opponentStatuses,
                        emptyLabel: 'Nenhum status ativo no oponente.',
                      ),
                      SizedBox(height: metrics.r(16)),
                      Text(
                        '${playerName.toUpperCase()} ($playerLife VIDA)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FieldTypography.ui(
                          metrics,
                          size: isPortrait ? 11.5 : 11.0,
                          color: FieldColors.playerAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: metrics.r(8)),
                      _StatusCounterGrid(
                        counters: playerStatuses,
                        emptyLabel: 'Nenhum status ativo em você.',
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(14),
                  vertical: metrics.r(9),
                ),
                decoration: const BoxDecoration(
                  color: FieldColors.panelSurfaceDeep,
                  border: Border(
                    top: BorderSide(
                      color: FieldColors.inkOutline,
                      width: 2.0,
                    ),
                  ),
                ),
                child: Text(
                  'Lista rolável — suporta infinitos novos contadores sem quebrar a HUD!',
                  textAlign: TextAlign.center,
                  style: FieldTypography.handwritten(
                    metrics,
                    size: isPortrait ? 11.5 : 11.0,
                    color: const Color(0xFF5CC8FF),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCounterGrid extends StatelessWidget {
  final List<PlayerStatusCounter> counters;
  final String emptyLabel;

  const _StatusCounterGrid({
    required this.counters,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    if (counters.isEmpty) {
      return FieldSolidPanel(
        color: FieldColors.panelSurfaceDeep,
        borderWidth: 1.8,
        borderRadius: BorderRadius.circular(metrics.r(10)),
        padding: EdgeInsets.symmetric(
          horizontal: metrics.r(12),
          vertical: metrics.r(10),
        ),
        child: Text(
          emptyLabel,
          style: FieldTypography.ui(
            metrics,
            size: 10.5,
            color: FieldColors.mutedLavender,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    final gap = metrics.r(8);
    final rowCount = (counters.length / 2).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < rowCount; row++) ...[
          if (row > 0) SizedBox(height: gap),
          Row(
            children: [
              Expanded(
                child: _StatusCounterCard(counter: counters[row * 2]),
              ),
              SizedBox(width: gap),
              Expanded(
                child: (row * 2 + 1) < counters.length
                    ? _StatusCounterCard(counter: counters[row * 2 + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatusCounterCard extends StatelessWidget {
  final PlayerStatusCounter counter;

  const _StatusCounterCard({required this.counter});

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final iconSize = metrics.r(24).clamp(20.0, 30.0);

    return FieldSolidPanel(
      color: FieldColors.panelSurfaceElevated,
      borderColor: FieldColors.inkOutline,
      borderWidth: 2.0,
      borderRadius: BorderRadius.circular(metrics.r(10)),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.r(9),
        vertical: metrics.r(7),
      ),
      child: Row(
        children: [
          _StatusCounterIconBadge(
            counter: counter,
            size: iconSize,
          ),
          SizedBox(width: metrics.r(8)),
          Expanded(
            child: Text(
              counter.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FieldTypography.ui(
                metrics,
                size: 10.5,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: metrics.r(6)),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: metrics.r(34)),
            child: FieldSolidPanel(
              color: FieldColors.panelSurfaceDeep,
              borderColor: FieldColors.inkOutline,
              borderWidth: 1.8,
              borderRadius: BorderRadius.circular(metrics.r(6)),
              padding: EdgeInsets.symmetric(
                horizontal: metrics.r(7),
                vertical: metrics.r(4),
              ),
              boxShadow: const [],
              alignment: Alignment.center,
              child: Text(
                counter.displayValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: FieldTypography.ui(
                  metrics,
                  size: 11.0,
                  color: FieldColors.goldHighlight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCounterIconBadge extends StatelessWidget {
  final PlayerStatusCounter counter;
  final double size;

  const _StatusCounterIconBadge({
    required this.counter,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = counter.elementAssetPath;
    final badgeBg = switch (counter.iconKind) {
      StatusCounterIconKind.gears => const Color(0xFF3A2964),
      StatusCounterIconKind.coins => const Color(0xFF473314),
      StatusCounterIconKind.custom => const Color(0xFF33235C),
      _ => FieldColors.dieIvory,
    };

    final iconData = switch (counter.iconKind) {
      StatusCounterIconKind.gears => AppIcons.settings,
      StatusCounterIconKind.coins => AppIcons.coins,
      StatusCounterIconKind.globalDamage => AppIcons.classic,
      StatusCounterIconKind.globalDefense => AppIcons.shield,
      StatusCounterIconKind.corruption => AppIcons.flame,
      StatusCounterIconKind.cycleDelay => AppIcons.cycle,
      StatusCounterIconKind.arcaneCharges => AppIcons.sparkles,
      StatusCounterIconKind.regeneration => AppIcons.add,
      StatusCounterIconKind.custom => AppIcons.sparkles,
    };

    final iconColor = switch (counter.iconKind) {
      StatusCounterIconKind.gears => FieldColors.goldHighlight,
      StatusCounterIconKind.coins => const Color(0xFFFFD75E),
      StatusCounterIconKind.globalDamage => FieldColors.inkOutline,
      StatusCounterIconKind.globalDefense => const Color(0xFF6B4C35),
      StatusCounterIconKind.corruption => const Color(0xFF6B21A8),
      StatusCounterIconKind.cycleDelay => const Color(0xFFB45309),
      StatusCounterIconKind.arcaneCharges => const Color(0xFF4C1D95),
      StatusCounterIconKind.regeneration => FieldColors.opponentAccent,
      StatusCounterIconKind.custom => counter.accentColor,
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: badgeBg,
        shape: BoxShape.circle,
        border: Border.all(
          color: FieldColors.inkOutline,
          width: 1.6,
        ),
      ),
      child: assetPath != null && assetPath.isNotEmpty
          ? Padding(
              padding: EdgeInsets.all(size * 0.14),
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  iconData,
                  size: size * 0.58,
                  color: iconColor,
                ),
              ),
            )
          : Icon(
              iconData,
              size: size * 0.58,
              color: iconColor,
            ),
    );
  }
}

/// Modal 100% sólido do Chat do Duelo (`RF-UI-11`) com botão `Reportar`,
/// reações rápidas e suporte seguro ao teclado virtual (`viewInsets.bottom`)
/// sem reconstruir/destruir o `TextField`.
class BattleChatModal extends StatefulWidget {
  static const List<String> quickReactions = [
    '🔥',
    '⚡',
    '👑',
    'GG!',
    'Boa!',
    '👏',
  ];

  final IFieldBattleService service;
  final VoidCallback onReportTap;
  final VoidCallback onClose;

  const BattleChatModal({
    super.key,
    required this.service,
    required this.onReportTap,
    required this.onClose,
  });

  @override
  State<BattleChatModal> createState() => _BattleChatModalState();
}

class _BattleChatModalState extends State<BattleChatModal> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;
  late final ScrollController _scrollController;
  bool _showEmojiStrip = false;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();
    _scrollController = ScrollController();
    _lastMessageCount = widget.service.chatMessages.length;
    widget.service.addListener(_onBattleServiceChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.service.markChatRead();
      _scrollToBottom(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant BattleChatModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_onBattleServiceChanged);
      widget.service.addListener(_onBattleServiceChanged);
      _lastMessageCount = widget.service.chatMessages.length;
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_onBattleServiceChanged);
    _textController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onBattleServiceChanged() {
    final nextCount = widget.service.chatMessages.length;
    if (nextCount > _lastMessageCount) {
      _lastMessageCount = nextCount;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToBottom(animate: true);
      });
    } else {
      _lastMessageCount = nextCount;
    }
  }

  void _scrollToBottom({required bool animate}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (animate) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  void _sendCurrentText() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    widget.service.sendChatMessage(text);
    _textController.clear();
  }

  void _handleQuickReactionTap(String reaction) {
    if (_textController.text.trim().isEmpty) {
      widget.service.sendChatMessage(reaction);
      return;
    }

    final current = _textController.text;
    final separator = current.endsWith(' ') ? '' : ' ';
    final updated = '$current$separator$reaction';
    _textController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: updated.length),
    );
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final viewport = metrics.viewportSize;
    final isPortrait = metrics.isPortrait;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = math.max(180.0, viewport.height - bottomInset);

    final maxWidth = isPortrait
        ? math.min(metrics.w(384), math.max(260.0, viewport.width - 20.0))
        : math.min(metrics.w(560), math.max(320.0, viewport.width - 36.0));
    final maxHeight = isPortrait
        ? math.min(metrics.h(560), math.max(200.0, availableHeight - 36.0))
        : math.min(metrics.h(372), math.max(180.0, availableHeight - 16.0));

    return _SolidModalBackdrop(
      onDismiss: widget.onClose,
      bottomInset: bottomInset,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: FieldSolidPanel(
          color: FieldColors.panelSurface,
          borderColor: FieldColors.inkOutline,
          borderWidth: 2.4,
          borderRadius: BorderRadius.circular(metrics.r(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho sólido com título, botão Reportar e fechar.
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(14),
                  vertical: metrics.r(10),
                ),
                decoration: const BoxDecoration(
                  color: FieldColors.panelSurfaceDeep,
                  border: Border(
                    bottom: BorderSide(
                      color: FieldColors.inkOutline,
                      width: 2.0,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chat do Duelo',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FieldTypography.title(
                          metrics,
                          size: isPortrait ? 17.5 : 17.0,
                          color: FieldColors.creamText,
                        ),
                      ),
                    ),
                    SizedBox(width: metrics.r(8)),
                    _ChatReportButton(onTap: widget.onReportTap),
                    SizedBox(width: metrics.r(8)),
                    _SolidOverlayCloseButton(onTap: widget.onClose),
                  ],
                ),
              ),

              // Área rolável de mensagens.
              Expanded(
                child: ListenableBuilder(
                  listenable: widget.service,
                  builder: (context, _) {
                    final messages = widget.service.chatMessages;
                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          'Nenhuma mensagem no duelo ainda.',
                          style: FieldTypography.handwritten(
                            metrics,
                            size: 12.5,
                            color: FieldColors.mutedLavender,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: metrics.r(14),
                        vertical: metrics.r(12),
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final prevSameSender = index > 0 &&
                            messages[index - 1].isFromPlayer ==
                                msg.isFromPlayer;
                        final nextSameSender = (index + 1) < messages.length &&
                            messages[index + 1].isFromPlayer ==
                                msg.isFromPlayer;

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: nextSameSender
                                ? metrics.r(6)
                                : metrics.r(12),
                          ),
                          child: _ChatMessageBubble(
                            message: msg,
                            showSenderHeader: !prevSameSender,
                            showTail: !nextSameSender,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Faixa rápida de emojis/reações quando ativada pelo botão ":)".
              if (_showEmojiStrip)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.r(12),
                    vertical: metrics.r(7),
                  ),
                  decoration: const BoxDecoration(
                    color: FieldColors.panelSurfaceDeep,
                    border: Border(
                      top: BorderSide(
                        color: FieldColors.inkOutline,
                        width: 1.8,
                      ),
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0;
                            i < BattleChatModal.quickReactions.length;
                            i++) ...[
                          if (i > 0) SizedBox(width: metrics.r(7)),
                          _QuickReactionChip(
                            label: BattleChatModal.quickReactions[i],
                            onTap: () => _handleQuickReactionTap(
                              BattleChatModal.quickReactions[i],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              // Barra inferior fixa com ":)", TextField sólido e botão OK.
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(12),
                  vertical: metrics.r(9),
                ),
                decoration: const BoxDecoration(
                  color: FieldColors.panelSurfaceDeep,
                  border: Border(
                    top: BorderSide(
                      color: FieldColors.inkOutline,
                      width: 2.0,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _EmojiToggleButton(
                      active: _showEmojiStrip,
                      onTap: () {
                        setState(() => _showEmojiStrip = !_showEmojiStrip);
                      },
                    ),
                    SizedBox(width: metrics.r(8)),
                    Expanded(
                      child: FieldSolidPanel(
                        color: FieldColors.panelSurfaceElevated,
                        borderColor: FieldColors.inkOutline,
                        borderWidth: 2.0,
                        borderRadius: BorderRadius.circular(metrics.r(10)),
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.r(11),
                          vertical: metrics.r(2),
                        ),
                        boxShadow: const [],
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendCurrentText(),
                          style: FieldTypography.ui(
                            metrics,
                            size: 11.5,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          cursorColor: FieldColors.goldHighlight,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: metrics.r(7),
                            ),
                            border: InputBorder.none,
                            hintText: 'Digite ou toque num emoji...',
                            hintStyle: FieldTypography.ui(
                              metrics,
                              size: 11.0,
                              color: FieldColors.mutedLavender,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: metrics.r(8)),
                    _ChatSendButton(onTap: _sendCurrentText),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatReportButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ChatReportButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    return Semantics(
      button: true,
      label: 'Reportar',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: FieldSolidPanel(
            color: FieldColors.reportCrimson,
            borderColor: FieldColors.inkOutline,
            borderWidth: 2.0,
            borderRadius: BorderRadius.circular(metrics.r(8)),
            padding: EdgeInsets.symmetric(
              horizontal: metrics.r(10),
              vertical: metrics.r(5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.alertTriangle,
                  size: metrics.r(14).clamp(12.0, 18.0),
                  color: FieldColors.goldHighlight,
                ),
                SizedBox(width: metrics.r(5)),
                Text(
                  'Reportar',
                  style: FieldTypography.ui(
                    metrics,
                    size: 11.0,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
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

class _ChatMessageBubble extends StatelessWidget {
  final DuelChatMessage message;
  final bool showSenderHeader;
  final bool showTail;

  const _ChatMessageBubble({
    required this.message,
    required this.showSenderHeader,
    required this.showTail,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPlayer = message.isFromPlayer;
    final fillColor =
        isPlayer ? FieldColors.playerFill : FieldColors.opponentFill;
    final senderLabel = isPlayer
        ? 'VOCÊ (Player 1)'
        : '${message.senderName.toUpperCase()} (Player 2)';

    return Align(
      alignment: isPlayer ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: metrics.isPortrait ? 0.80 : 0.66,
        child: Column(
          crossAxisAlignment:
              isPlayer ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FieldSolidPanel(
              color: fillColor,
              borderColor: FieldColors.inkOutline,
              borderWidth: 2.0,
              borderRadius: BorderRadius.circular(metrics.r(10)),
              padding: EdgeInsets.symmetric(
                horizontal: metrics.r(12),
                vertical: metrics.r(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showSenderHeader) ...[
                    Text(
                      senderLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FieldTypography.ui(
                        metrics,
                        size: 9.0,
                        color: FieldColors.creamText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: metrics.r(3)),
                  ],
                  Text(
                    message.text,
                    style: FieldTypography.handwritten(
                      metrics,
                      size: 12.5,
                      color: Colors.white,
                    ).copyWith(height: 1.2),
                  ),
                ],
              ),
            ),
            if (showTail)
              Padding(
                padding: EdgeInsets.only(
                  left: isPlayer ? 0 : metrics.r(14),
                  right: isPlayer ? metrics.r(14) : 0,
                ),
                child: CustomPaint(
                  size: Size(metrics.r(12), metrics.r(7)),
                  painter: _BubbleTailPainter(
                    fillColor: fillColor,
                    borderColor: FieldColors.inkOutline,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;

  const _BubbleTailPainter({
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..lineTo(size.width, 0)
      ..close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = fillColor;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = borderColor
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width * 0.5, size.height),
      strokePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, size.height),
      Offset(size.width, 0),
      strokePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

class _EmojiToggleButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _EmojiToggleButton({
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final dim = metrics.r(34).clamp(30.0, 42.0);
    return Semantics(
      button: true,
      label: 'Emojis rápidos',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: dim,
            height: dim,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? const Color(0xFFFFF0A8)
                  : FieldColors.goldHighlight,
              shape: BoxShape.circle,
              border: Border.all(
                color: FieldColors.inkOutline,
                width: 2.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: FieldColors.contactShadow,
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Text(
              ':)',
              style: FieldTypography.ui(
                metrics,
                size: 13.0,
                color: FieldColors.inkOutline,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickReactionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickReactionChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: FieldSolidPanel(
          color: FieldColors.panelSurfaceElevated,
          borderColor: FieldColors.inkOutline,
          borderWidth: 1.8,
          borderRadius: BorderRadius.circular(metrics.r(8)),
          padding: EdgeInsets.symmetric(
            horizontal: metrics.r(10),
            vertical: metrics.r(5),
          ),
          boxShadow: const [],
          child: Text(
            label,
            style: FieldTypography.ui(
              metrics,
              size: 11.5,
              color: FieldColors.creamText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatSendButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ChatSendButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    return Semantics(
      button: true,
      label: 'Enviar mensagem',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: FieldSolidPanel(
            color: FieldColors.dubMagenta,
            borderColor: FieldColors.inkOutline,
            borderWidth: 2.0,
            borderRadius: BorderRadius.circular(metrics.r(10)),
            padding: EdgeInsets.symmetric(
              horizontal: metrics.r(14),
              vertical: metrics.r(8),
            ),
            child: Text(
              'OK',
              style: FieldTypography.ui(
                metrics,
                size: 12.0,
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal sólido que lista em faixa horizontal rolável todas as cartas/montinhos
/// de uma faixa `D1..D5` quando o indicador `••• +N` é tocado (`RF-UI-04`).
class LaneOverflowInspectorModal extends StatelessWidget {
  final FieldLaneState lane;
  final List<FieldCardStack> stacks;
  final ICardMetadataCacheService metadataCache;
  final ValueChanged<FieldCardInstance> onInspectCard;
  final VoidCallback onClose;

  const LaneOverflowInspectorModal({
    super.key,
    required this.lane,
    required this.stacks,
    required this.metadataCache,
    required this.onInspectCard,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final viewport = metrics.viewportSize;
    final isPortrait = metrics.isPortrait;

    final maxWidth = isPortrait
        ? math.min(metrics.w(384), math.max(260.0, viewport.width - 20.0))
        : math.min(metrics.w(680), math.max(360.0, viewport.width - 36.0));

    return _SolidModalBackdrop(
      onDismiss: onClose,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: FieldSolidPanel(
          color: FieldColors.panelSurface,
          borderColor: FieldColors.inkOutline,
          borderWidth: 2.4,
          borderRadius: BorderRadius.circular(metrics.r(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SolidModalHeader(
                title: 'FAIXA ${lane.laneLabel} · TODAS AS CARTAS',
                subtitle:
                    '${lane.cards.length} carta(s) · ${stacks.length} grupo(s) · Dado B = ${lane.diceValueB}',
                onClose: onClose,
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(14),
                  vertical: metrics.r(14),
                ),
                child: stacks.isEmpty
                    ? Center(
                        child: Text(
                          'Nenhuma carta posicionada nesta faixa.',
                          style: FieldTypography.ui(
                            metrics,
                            size: 11.0,
                            color: FieldColors.mutedLavender,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < stacks.length; i++) ...[
                              if (i > 0) SizedBox(width: metrics.r(10)),
                              _OverflowStackCardTile(
                                stack: stacks[i],
                                metadata: metadataCache.getMetadata(
                                  stacks[i].cardId,
                                ),
                                onTap: () => onInspectCard(stacks[i].topCard),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(14),
                  vertical: metrics.r(8),
                ),
                decoration: const BoxDecoration(
                  color: FieldColors.panelSurfaceDeep,
                  border: Border(
                    top: BorderSide(
                      color: FieldColors.inkOutline,
                      width: 2.0,
                    ),
                  ),
                ),
                child: Text(
                  'Toque em qualquer carta para inspecionar atributos e efeitos completos.',
                  textAlign: TextAlign.center,
                  style: FieldTypography.handwritten(
                    metrics,
                    size: 11.0,
                    color: const Color(0xFF5CC8FF),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverflowStackCardTile extends StatelessWidget {
  final FieldCardStack stack;
  final FieldCardMetadata metadata;
  final VoidCallback onTap;

  const _OverflowStackCardTile({
    required this.stack,
    required this.metadata,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final isPlayer = stack.owner == CardOwner.player;
    final ownerAccent =
        isPlayer ? FieldColors.playerAccent : FieldColors.opponentAccent;
    final ownerFill =
        isPlayer ? FieldColors.playerFill : FieldColors.opponentFill;
    final cardWidth = metrics.r(74).clamp(62.0, 96.0);
    final cardHeight = cardWidth / 0.64;
    final assetPath = stack.topCard.isFaceDown
        ? metadata.backAssetPath
        : metadata.frontAssetPath;
    final fallbackPath = stack.topCard.isFaceDown
        ? ICardMetadataCacheService.fallbackBackAsset
        : ICardMetadataCacheService.fallbackFrontAsset;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: cardWidth + metrics.r(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FieldSolidPanel(
                      width: cardWidth,
                      height: cardHeight,
                      color: FieldColors.panelSurfaceDeep,
                      borderColor: ownerAccent,
                      borderWidth: 2.0,
                      borderRadius: BorderRadius.circular(metrics.r(8)),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        assetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Image.asset(
                          fallbackPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const ColoredBox(
                            color: FieldColors.panelSurfaceElevated,
                          ),
                        ),
                      ),
                    ),
                    if (stack.isStack)
                      Positioned(
                        top: -metrics.r(4),
                        right: -metrics.r(4),
                        child: FieldSolidPanel(
                          color: FieldColors.goldHighlight,
                          borderColor: FieldColors.inkOutline,
                          borderWidth: 1.8,
                          borderRadius: BorderRadius.circular(metrics.r(7)),
                          padding: EdgeInsets.symmetric(
                            horizontal: metrics.r(5),
                            vertical: metrics.r(2),
                          ),
                          boxShadow: const [],
                          child: Text(
                            '×${stack.count}',
                            style: FieldTypography.ui(
                              metrics,
                              size: 10.0,
                              color: FieldColors.inkOutline,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: metrics.r(6)),
              Text(
                stack.topCard.isFaceDown ? 'Carta Oculta' : metadata.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: FieldTypography.ui(
                  metrics,
                  size: 9.5,
                  color: FieldColors.creamText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: metrics.r(3)),
              FieldSolidPanel(
                color: ownerFill,
                borderColor: FieldColors.inkOutline,
                borderWidth: 1.4,
                borderRadius: BorderRadius.circular(metrics.r(5)),
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.r(6),
                  vertical: metrics.r(2),
                ),
                boxShadow: const [],
                child: Text(
                  isPlayer ? 'VOCÊ' : 'OPONENTE',
                  style: FieldTypography.ui(
                    metrics,
                    size: 8.0,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal 100% sólido do Menu da Partida (alinhado com A4 + fluxo Finish com
/// Carta MVP na `PostMatchScreen` e saída limpa para `HomeScreen`).
class MatchMenuModal extends StatelessWidget {
  final GameMode mode;
  final String opponentName;
  final VoidCallback onResume;
  final VoidCallback onFinishVictory;
  final VoidCallback onFinishDefeat;
  final VoidCallback onExitToHome;

  const MatchMenuModal({
    super.key,
    required this.mode,
    required this.opponentName,
    required this.onResume,
    required this.onFinishVictory,
    required this.onFinishDefeat,
    required this.onExitToHome,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final viewport = metrics.viewportSize;
    final isPortrait = metrics.isPortrait;

    final modeLabel = switch (mode) {
      GameMode.classic => 'CLÁSSICO',
      GameMode.story => 'HISTÓRIA',
      GameMode.ranked => 'RANKED',
      GameMode.custom => 'CUSTOM',
    };

    final maxWidth = isPortrait
        ? math.min(metrics.w(340), math.max(260.0, viewport.width - 32.0))
        : math.min(metrics.w(368), math.max(290.0, viewport.width - 48.0));

    return _SolidModalBackdrop(
      onDismiss: onResume,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: FieldSolidPanel(
          color: FieldColors.panelSurface,
          borderColor: FieldColors.inkOutline,
          borderWidth: 2.4,
          borderRadius: BorderRadius.circular(metrics.r(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SolidModalHeader(
                title: 'MENU DA PARTIDA',
                subtitle: '$modeLabel · vs $opponentName',
                onClose: onResume,
              ),
              Padding(
                padding: EdgeInsets.all(metrics.r(14)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MatchMenuActionButton(
                      label: 'Continuar Duelo',
                      icon: AppIcons.play,
                      fillColor: FieldColors.playerFill,
                      accentColor: FieldColors.playerAccent,
                      onTap: onResume,
                    ),
                    SizedBox(height: metrics.r(8)),
                    _MatchMenuActionButton(
                      label: 'Concluir Duelo (Vitória)',
                      icon: AppIcons.ranked,
                      fillColor: const Color(0xFF15453C),
                      accentColor: FieldColors.goldHighlight,
                      onTap: onFinishVictory,
                    ),
                    SizedBox(height: metrics.r(8)),
                    _MatchMenuActionButton(
                      label: 'Encerrar Duelo (Derrota)',
                      icon: AppIcons.flag,
                      fillColor: FieldColors.opponentFill,
                      accentColor: FieldColors.opponentAccent,
                      onTap: onFinishDefeat,
                    ),
                    SizedBox(height: metrics.r(8)),
                    _MatchMenuActionButton(
                      label: 'Sair da Arena',
                      icon: AppIcons.logOut,
                      fillColor: FieldColors.reportCrimson,
                      accentColor: const Color(0xFFFFC1CC),
                      onTap: onExitToHome,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchMenuActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color fillColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _MatchMenuActionButton({
    required this.label,
    required this.icon,
    required this.fillColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: FieldSolidPanel(
            color: fillColor,
            borderColor: FieldColors.inkOutline,
            borderWidth: 2.0,
            innerAccentBorder: accentColor.withValues(alpha: 0.55),
            innerAccentWidth: 1.1,
            borderRadius: BorderRadius.circular(metrics.r(10)),
            padding: EdgeInsets.symmetric(
              horizontal: metrics.r(14),
              vertical: metrics.r(10),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: metrics.r(16).clamp(14.0, 20.0),
                  color: accentColor,
                ),
                SizedBox(width: metrics.r(10)),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FieldTypography.ui(
                      metrics,
                      size: 12.0,
                      color: FieldColors.creamText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  AppIcons.chevronRight,
                  size: metrics.r(15).clamp(12.0, 18.0),
                  color: accentColor.withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SolidModalBackdrop extends StatelessWidget {
  final Widget child;
  final VoidCallback onDismiss;
  final double bottomInset;

  const _SolidModalBackdrop({
    required this.child,
    required this.onDismiss,
    this.bottomInset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onDismiss,
      child: ColoredBox(
        color: const Color(0xA6080412),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SolidModalHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onClose;

  const _SolidModalHeader({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: metrics.r(14),
        vertical: metrics.r(10),
      ),
      decoration: const BoxDecoration(
        color: FieldColors.panelSurfaceDeep,
        border: Border(
          bottom: BorderSide(
            color: FieldColors.inkOutline,
            width: 2.0,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FieldTypography.title(
                    metrics,
                    size: metrics.isPortrait ? 16.5 : 16.0,
                    color: FieldColors.creamText,
                  ),
                ),
                SizedBox(height: metrics.r(2)),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FieldTypography.ui(
                    metrics,
                    size: 9.5,
                    color: FieldColors.mutedLavender,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: metrics.r(8)),
          _SolidOverlayCloseButton(onTap: onClose),
        ],
      ),
    );
  }
}

class _SolidOverlayCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SolidOverlayCloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final metrics = FieldMetrics.of(context);
    final dim = metrics.r(28).clamp(26.0, 36.0);
    return Semantics(
      button: true,
      label: 'Fechar',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: dim,
            height: dim,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: FieldColors.panelSurfaceElevated,
              borderRadius: BorderRadius.circular(metrics.r(8)),
              border: Border.all(
                color: FieldColors.inkOutline,
                width: 1.8,
              ),
            ),
            child: Icon(
              AppIcons.close,
              size: dim * 0.56,
              color: FieldColors.creamText,
            ),
          ),
        ),
      ),
    );
  }
}
