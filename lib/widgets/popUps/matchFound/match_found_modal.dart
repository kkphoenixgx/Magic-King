import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/popUps/matchFound/components/match_found_timer_ring.dart';
import 'package:magic_king/widgets/popUps/matchFound/services/match_found_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Abre o modal de Matchmaking (`05 · PARTIDA ENCONTRADA!`) e retorna o
/// [MatchFoundOutcome] escolhido pelo jogador (ou timeout).
Future<MatchFoundOutcome?> showMatchFoundModal({
  required BuildContext context,
  required GameMode mode,
  required String modeBadgeLabel,
  IMatchFoundService? service,
}) {
  return showDialog<MatchFoundOutcome>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xB8090514),
    builder: (_) => MatchFoundModal(
      mode: mode,
      modeBadgeLabel: modeBadgeLabel,
      service: service,
    ),
  );
}

/// Modal Matchmaking com timer circular 12s (`07 - Fluxo MLBB · 05`).
class MatchFoundModal extends StatefulWidget {
  final GameMode mode;
  final String modeBadgeLabel;
  final IMatchFoundService? service;

  const MatchFoundModal({
    super.key,
    required this.mode,
    required this.modeBadgeLabel,
    this.service,
  });

  @override
  State<MatchFoundModal> createState() => _MatchFoundModalState();
}

class _MatchFoundModalState extends State<MatchFoundModal> {
  late final IMatchFoundService _service;
  late final bool _ownsService;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ??
        MatchFoundService(
          mode: widget.mode,
          modeBadgeLabel: widget.modeBadgeLabel,
        );
    _service.addListener(_handleOutcome);
  }

  void _handleOutcome() {
    if (_hasPopped || !mounted) return;
    if (_service.outcome != MatchFoundOutcome.pending) {
      _hasPopped = true;
      Navigator.of(context).pop(_service.outcome);
    }
  }

  @override
  void dispose() {
    _service.removeListener(_handleOutcome);
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 420,
      maxHeight: 280,
      padding: EdgeInsets.zero,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xEE241446), Color(0xF5130A28)],
      ),
      borderColor: const Color(0xAAFF8CA3),
      borderWidth: 1.4,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.r),
            child: ListenableBuilder(
              listenable: _service,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    //? Cabeçalho: Badge de modo + Título
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 3.r,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x44D93B58),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color: const Color(0x99FF8CA3),
                              width: AppStroke.hairline,
                            ),
                          ),
                          child: Text(
                            _service.modeBadgeLabel,
                            style: AppTypography.uiBold(
                              size: 9,
                              color: const Color(0xFFFFD8E0),
                            ),
                          ),
                        ),
                        SizedBox(height: 5.r),
                        Text(
                          'PARTIDA ENCONTRADA!',
                          textAlign: TextAlign.center,
                          style: AppTypography.sectionTitle(
                            size: 21,
                            color: const Color(0xFFFFF8F0),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.r),

                    //? Centro: Você ✓ | Timer 12s | Oponente...
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _DuelistReadyDot(
                          label: _service.localAccepted ? 'Você ✓' : 'Você...',
                          isReady: _service.localAccepted,
                        ),
                        SizedBox(width: 24.w),
                        MatchFoundTimerRing(
                          remainingSeconds: _service.remainingSeconds,
                          progress: _service.progress,
                        ),
                        SizedBox(width: 24.w),
                        _DuelistReadyDot(
                          label: _service.opponentAccepted
                              ? 'Oponente ✓'
                              : 'Oponente...',
                          isReady: _service.opponentAccepted,
                        ),
                      ],
                    ),
                    SizedBox(height: 12.r),

                    //? Rodapé: Recusar + ACEITAR DUELO
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _service.decline,
                            child: Container(
                              width: 106.w,
                              height: 38.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xCC251644),
                                borderRadius: BorderRadius.circular(9.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  width: AppStroke.hairline,
                                ),
                              ),
                              child: Text(
                                'Recusar',
                                style: AppTypography.uiBold(
                                  size: 11,
                                  color: const Color(0xFFC4B6E3),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            StarryBubbleButton(
                              label: 'ACEITAR DUELO',
                              icon: AppIcons.classic,
                              width: 196,
                              height: 40,
                              fontSize: 15,
                              onTap: _service.accept,
                            ),
                            const Positioned.fill(
                              child: SketchyImpactTicksOverlay(
                                strokeWidth: 2.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          //? Medalhões inclinados nos cantos superiores
          Positioned(
            top: 16.r,
            left: 18.w,
            child: Transform.rotate(
              angle: 0.17,
              child: const ElementMedallionBadge(
                assetPath: ElementAssets.combate,
                size: 18,
              ),
            ),
          ),
          Positioned(
            top: 16.r,
            right: 18.w,
            child: Transform.rotate(
              angle: -0.17,
              child: const ElementMedallionBadge(
                assetPath: ElementAssets.tempo,
                size: 18,
              ),
            ),
          ),

          //? Contorno nanquim artesanal animado
          Positioned.fill(
            child: SketchyBorderOverlay(
              radius: 10.r,
              strokeWidth: 2.2,
              doubleStroke: false,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).scale(
          begin: const Offset(0.92, 0.92),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}

class _DuelistReadyDot extends StatelessWidget {
  final String label;
  final bool isReady;

  const _DuelistReadyDot({
    required this.label,
    required this.isReady,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 46.r,
          height: 46.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isReady ? const Color(0x4414B88A) : const Color(0xCC28184E),
            border: Border.all(
              color:
                  isReady ? const Color(0xFF63FFD0) : const Color(0x88D48CFF),
              width: isReady ? 2.0 : 1.6,
            ),
          ),
          child: Icon(
            isReady ? AppIcons.check : AppIcons.cycle,
            size: 20.r,
            color: isReady ? const Color(0xFF9EFFE0) : const Color(0xFFE9D6FF),
          ),
        ),
        SizedBox(height: 5.r),
        Text(
          label,
          style: isReady
              ? AppTypography.uiBold(size: 10, color: const Color(0xFF9EFFE0))
              : AppTypography.uiBody(
                  size: 10,
                  color: const Color(0xFFD8CCF2),
                ).copyWith(height: 1.0),
        ),
      ],
    );
  }
}
