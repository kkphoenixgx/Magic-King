import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/popUps/customRoom/services/custom_room_modal_service.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Modal de Criação de Sala Customizada (`06 · Pop-ups, Modais e Selects — Bloco 4`).
///
/// Toda regra/configuração da sala passa pela interface [ICustomRoomModalService].
class CustomRoomModal extends StatefulWidget {
  final ICustomRoomModalService? service;
  final VoidCallback? onInviteTap;
  final ValueChanged<CustomRoomConfig>? onStartRoom;

  const CustomRoomModal({
    super.key,
    this.service,
    this.onInviteTap,
    this.onStartRoom,
  });

  @override
  State<CustomRoomModal> createState() => _CustomRoomModalState();
}

class _CustomRoomModalState extends State<CustomRoomModal> {
  late final ICustomRoomModalService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? CustomRoomModalService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _copyRoomCode() {
    Clipboard.setData(ClipboardData(text: _service.roomCode));
    _service.markCodeCopied();
  }

  Future<void> _pickDeckSize() async {
    final chosen = await showStarryOptionSelect<int>(
      context: context,
      title: 'TAMANHO DO DECK',
      options: _service.availableDeckSizes,
      selectedValue: _service.deckSize,
      labelBuilder: (size) => '$size cartas',
    );
    if (chosen != null) {
      _service.setDeckSize(chosen);
    }
  }

  Future<void> _pickTurnTimer() async {
    final chosen = await showStarryOptionSelect<int>(
      context: context,
      title: 'TEMPO POR TURNO',
      options: _service.availableTurnTimers,
      selectedValue: _service.turnSeconds,
      labelBuilder: (seconds) => '$seconds segundos',
    );
    if (chosen != null) {
      _service.setTurnSeconds(chosen);
    }
  }

  void _handleStartRoom() {
    final config = _service.buildConfig();
    Navigator.of(context).pop(config);
    widget.onStartRoom?.call(config);
  }

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 410,
      maxHeight: 298,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF2331A4E), Color(0xFA1B1038)],
      ),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //? Header: Título + Código copiável + Fechar
              SizedBox(
                height: 32.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'SALA CUSTOMIZADA',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sectionTitle(
                          size: 18,
                          color: const Color(0xFFFF9CE4),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _copyRoomCode,
                            child: Container(
                              height: 28.r,
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFF140C29),
                                borderRadius: AppRadius.sharpBorder,
                                border: Border.all(
                                  color: _service.codeCopied
                                      ? const Color(0xFF33E8B2)
                                      : Colors.white.withValues(alpha: 0.53),
                                  width: AppStroke.bubble,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _service.codeCopied
                                        ? 'COPIADO!'
                                        : 'CÓD: ${_service.roomCode}',
                                    style: AppTypography.bubbleButton(
                                      size: 11,
                                      color: _service.codeCopied
                                          ? const Color(0xFF33E8B2)
                                          : const Color(0xFFEAE4F8),
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Icon(
                                    _service.codeCopied
                                        ? AppIcons.check
                                        : AppIcons.copy,
                                    size: 11.r,
                                    color: _service.codeCopied
                                        ? const Color(0xFF33E8B2)
                                        : const Color(0xFFFFE169),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        StarryCloseButton(
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              //? Slots P1 VS P2 (Convidar)
              SizedBox(
                height: 66.r,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF163D38),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: const Color(0xFF33E8B2),
                            width: AppStroke.bubble,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.crown,
                              size: 18.r,
                              color: const Color(0xFFFFE169),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _service.hostName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBold(
                                      size: 11.5,
                                      color: const Color(0xFFFFF9EE),
                                    ),
                                  ),
                                  Text(
                                    'Pronto ✓',
                                    style: AppTypography.bubbleButton(
                                      size: 9,
                                      color: const Color(0xFF33E8B2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Text(
                        'VS',
                        style: AppTypography.uiBold(
                          size: 16,
                          color: const Color(0xFFEAE4F8),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _DashedInviteSlot(
                        invitedName: _service.invitedPlayerName,
                        onTap: widget.onInviteTap ??
                            () => _service.setInvitedPlayer('Lyra_Estrelar'),
                      ),
                    ),
                  ],
                ),
              ),

              //? Caixa de Regras da Sala
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF160E2E),
                  borderRadius: AppRadius.sharpBorder,
                  border: Border.all(
                    color: const Color(0xFF39286B),
                    width: 1.6,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _RuleOptionRow(
                      label: 'Tamanho do Deck',
                      trailing: _InlineSelectTrigger(
                        value:
                            '${_service.deckSize}c (12·20·25·40)',
                        color: const Color(0xFF33E8B2),
                        onTap: _pickDeckSize,
                      ),
                    ),
                    SizedBox(height: 10.r),
                    _RuleOptionRow(
                      label: 'Tempo por turno',
                      trailing: _InlineSelectTrigger(
                        value: '${_service.turnSeconds} segundos',
                        color: const Color(0xFFEAE4F8),
                        onTap: _pickTurnTimer,
                      ),
                    ),
                  ],
                ),
              ),

              //? CTA Iniciar Sala
              StarryBubbleButton(
                label: 'INICIAR SALA',
                icon: AppIcons.play,
                height: 44,
                width: double.infinity,
                fontSize: 16.5,
                onTap: _handleStartRoom,
              ),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 200.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}

class _RuleOptionRow extends StatelessWidget {
  final String label;
  final Widget trailing;

  const _RuleOptionRow({
    required this.label,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBold(
              size: 11,
              color: const Color(0xFFD7CAF5),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        trailing,
      ],
    );
  }
}

class _InlineSelectTrigger extends StatelessWidget {
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _InlineSelectTrigger({
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppTypography.uiBold(size: 11, color: color),
            ),
            SizedBox(width: 4.w),
            Icon(AppIcons.chevronDown, size: 13.r, color: color),
          ],
        ),
      ),
    );
  }
}

class _DashedInviteSlot extends StatelessWidget {
  final String? invitedName;
  final VoidCallback onTap;

  const _DashedInviteSlot({
    required this.invitedName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: invitedName == null
                ? const Color(0xFFE35BC0)
                : const Color(0xFF33E8B2),
            radius: 6.r,
          ),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: invitedName == null
                  ? const Color(0xFF1E143D)
                  : const Color(0xFF163D38),
              borderRadius: AppRadius.sharpBorder,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  invitedName == null ? AppIcons.userPlus : AppIcons.check,
                  size: 15.r,
                  color: invitedName == null
                      ? const Color(0xFFFF9CE4)
                      : const Color(0xFF33E8B2),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    invitedName ?? 'Convidar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBold(
                      size: 11,
                      color: invitedName == null
                          ? const Color(0xFFFF9CE4)
                          : const Color(0xFFFFF9EE),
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

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final dashed = Path();
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + 5.0).clamp(0.0, metric.length);
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += 9.0;
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
