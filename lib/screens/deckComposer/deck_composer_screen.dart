import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/components/deck_archetype_slot.dart';
import 'package:magic_king/screens/deckComposer/components/sell_card_countdown_modal.dart';
import 'package:magic_king/screens/deckComposer/partials/deck_catalog_stage_partial.dart';
import 'package:magic_king/screens/deckComposer/partials/deck_finder_sidebar_partial.dart';
import 'package:magic_king/screens/deckComposer/partials/deck_visual_drop_zone_partial.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';

/// Tela oficial do **Deck Composer** do Magic King em paisagem (`915×412`),
/// compondo os 3 painéis estruturais (`DeckFinderSidebarPartial`,
/// `DeckCatalogStagePartial` e `DeckVisualDropZonePartial`) sobre o fundo
/// *Noite Estrelada* com onda Jade fluida.
class DeckComposerScreen extends StatefulWidget {
  final IDeckComposerService? service;
  final int sellCountdownSeconds;
  final Duration sellTickDuration;

  const DeckComposerScreen({
    super.key,
    this.service,
    this.sellCountdownSeconds = 5,
    this.sellTickDuration = const Duration(seconds: 1),
  });

  @override
  State<DeckComposerScreen> createState() => _DeckComposerScreenState();
}

class _DeckComposerScreenState extends State<DeckComposerScreen>
    with SingleTickerProviderStateMixin {
  late final IDeckComposerService _service;
  late final bool _ownsService;
  late final AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? DeckComposerService();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_sparkleController.isAnimating) {
        _sparkleController.repeat();
      }
    } else if (_sparkleController.isAnimating) {
      _sparkleController.stop();
    }
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  Future<void> _openArchetypePicker() async {
    final result = await showDialog<String>(
      context: context,
      barrierColor: const Color(0xA6090514),
      builder: (_) => ArchetypePickerModal(
        selectedArchetypeId: _service.selectedArchetype?.id,
      ),
    );
    if (!mounted || result == null) return;
    _service.selectArchetype(result.isEmpty ? null : result);
  }

  Future<void> _openSellCardModal() async {
    final card = _service.selectedCard;
    if (card == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0xA6090514),
      builder: (_) => SellCardCountdownModal(
        card: card,
        countdownSeconds: widget.sellCountdownSeconds,
        tickDuration: widget.sellTickDuration,
      ),
    );
    if (!mounted || confirmed != true) return;
    _service.sellSelectedCard();
  }

  @override
  Widget build(BuildContext context) {
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          //? Pintura Van Gogh + atmosfera vertical Starry Night
          Image(
            image: AppServices.instance.imageCachePolicy.resizedAssetProvider(
              'assets/images/purple_vangogh_bg.jpg',
              logicalWidth: viewportWidth > 0 ? viewportWidth : 915.0,
              devicePixelRatio: dpr,
            ),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.48, 1.0],
                colors: [
                  Color(0x99160F33),
                  Color(0x661A1238),
                  Color(0x8C0C2428),
                ],
              ),
            ),
          ),

          //? Estrelas 4 pontas sutis (Sky/Sparkle1..3 do protótipo)
          RepaintBoundary(
            child: CustomPaint(
              painter: _DeckSparklesPainter(progress: _sparkleController),
            ),
          ),

          //? Onda Jade fluida ao fundo das colunas 2 e 3
          Positioned(
            left: 182.w,
            right: 0,
            bottom: 0,
            height: 146.r,
            child: const IgnorePointer(
              child: JadeWaveWidget(
                style: AppModeStyle.classic,
              ),
            ),
          ),

          //? Layout principal em 3 colunas
          Row(
            children: [
              DeckFinderSidebarPartial(
                service: _service,
                onBack: () => Navigator.of(context).maybePop(),
              )
                  .animate()
                  .fadeIn(duration: 240.ms)
                  .slideX(begin: -0.06, end: 0, curve: Curves.easeOutCubic),
              Expanded(
                child: SafeArea(
                  left: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.r,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DeckCatalogStagePartial(
                            service: _service,
                          )
                              .animate()
                              .fadeIn(duration: 260.ms, delay: 40.ms)
                              .slideY(
                                begin: 0.03,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                        ),
                        SizedBox(width: 10.w),
                        DeckVisualDropZonePartial(
                          service: _service,
                          onOpenArchetypePicker: _openArchetypePicker,
                          onRequestSellSelectedCard: _openSellCardModal,
                        )
                            .animate()
                            .fadeIn(duration: 260.ms, delay: 80.ms)
                            .slideX(
                              begin: 0.06,
                              end: 0,
                              curve: Curves.easeOutCubic,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Painter de estrelas cintilantes de fundo com [Paint] e [Path] reutilizados (P2.4).
class _DeckSparklesPainter extends CustomPainter {
  final Animation<double> progress;
  final Paint _starPaint = Paint();
  final Path _starPath = Path();

  _DeckSparklesPainter({required this.progress}) : super(repaint: progress);

  static const double _designWidth = 915.0;
  static const double _designHeight = 412.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final phase = progress.value * 2 * math.pi;

    _drawFourPointStar(
      canvas: canvas,
      center: Offset(238 * sx, 62 * sy),
      radius: 6.0,
      alpha: 0.45 + 0.32 * (0.5 + 0.5 * math.sin(phase)),
    );
    _drawFourPointStar(
      canvas: canvas,
      center: Offset(635 * sx, 53 * sy),
      radius: 5.0,
      alpha: 0.40 + 0.30 * (0.5 + 0.5 * math.sin(phase + 2.1)),
    );
    _drawFourPointStar(
      canvas: canvas,
      center: Offset(864 * sx, 254 * sy),
      radius: 5.5,
      alpha: 0.45 + 0.32 * (0.5 + 0.5 * math.sin(phase + 4.2)),
    );
  }

  void _drawFourPointStar({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double alpha,
  }) {
    final inner = radius * 0.35;
    _starPath.reset();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : inner;
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final px = center.dx + math.cos(angle) * r;
      final py = center.dy + math.sin(angle) * r;
      if (i == 0) {
        _starPath.moveTo(px, py);
      } else {
        _starPath.lineTo(px, py);
      }
    }
    _starPath.close();

    _starPaint.color = Colors.white.withValues(alpha: alpha);
    canvas.drawPath(_starPath, _starPaint);
  }

  @override
  bool shouldRepaint(covariant _DeckSparklesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
