import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/home/components/currency_pill_component.dart';
import 'package:magic_king/screens/home/partials/jade_wave_widget.dart';
import 'package:magic_king/screens/shop/components/payment_checkout_modal.dart';
import 'package:magic_king/screens/shop/components/shop_sub_filter_pills.dart';
import 'package:magic_king/screens/shop/partials/shop_catalog_grid_partial.dart';
import 'package:magic_king/screens/shop/partials/shop_live_preview_partial.dart';
import 'package:magic_king/screens/shop/partials/shop_sidebar_partial.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';

/// Tela oficial da **Loja Real** (`04 - Perfil e Loja` · `screen_shop_final.png`),
/// compondo barra lateral de categorias, sub-filtros, moedas, grade 2×3 e
/// preview ao vivo 3D sobre o fundo *Noite Estrelada* com onda roxa fluida.
class ShopSceen extends StatefulWidget {
  final IShopService? service;
  final ShopCategory initialCategory;

  const ShopSceen({
    super.key,
    this.service,
    this.initialCategory = ShopCategory.skins,
  });

  @override
  State<ShopSceen> createState() => _ShopSceenState();
}

class _ShopSceenState extends State<ShopSceen>
    with SingleTickerProviderStateMixin {
  late final IShopService _service;
  late final bool _ownsService;
  late final AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    if (_ownsService) {
      _service = ShopService(initialCategory: widget.initialCategory);
    } else {
      _service = widget.service!;
      if (widget.initialCategory != ShopCategory.skins &&
          _service.activeCategory != widget.initialCategory) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_service.activeCategory != widget.initialCategory) {
            _service.selectCategory(widget.initialCategory);
          }
        });
      }
    }
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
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

  Future<void> _openPaymentCheckout(ShopItem item) async {
    await showPaymentCheckoutModal(
      context: context,
      service: _service,
      item: item,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final bgCacheWidth = (screenWidth * dpr).round().clamp(640, 1376);

    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          //? Fundo Van Gogh + véu atmosférico ametista
          Image.asset(
            'assets/images/purple_vangogh_bg.jpg',
            fit: BoxFit.cover,
            cacheWidth: bgCacheWidth,
            filterQuality: FilterQuality.medium,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.55, 1.0],
                colors: [
                  Color(0x700F0824),
                  Color(0x5C140A30),
                  Color(0x8F0D0521),
                ],
              ),
            ),
          ),

          //? Estrelas 4 pontas sutis
          RepaintBoundary(
            child: CustomPaint(
              painter: _ShopSparklesPainter(progress: _sparkleController),
            ),
          ),

          //? Onda Roxa Ametista fluida varrendo atrás do catálogo e do preview
          Positioned(
            left: 160.w,
            right: 0,
            bottom: 0,
            height: 148.r,
            child: const IgnorePointer(
              child: JadeWaveWidget(
                style: AppModeStyle.custom,
              ),
            ),
          ),

          //? Layout principal: Sidebar + Área Principal (TopBar + Grid + Live Preview)
          Row(
            children: [
              ShopSidebarPartial(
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
                    child: Column(
                      children: [
                        //? Barra superior: sub-filtros + pílulas de Dimas e Moedas
                        ListenableBuilder(
                          listenable: _service,
                          builder: (context, _) {
                            return SizedBox(
                              height: 34.r,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  if (_service.activeCategory !=
                                      ShopCategory.dimas)
                                    Flexible(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: ShopSubFilterPills(
                                          activeFilter:
                                              _service.activeSubFilter,
                                          onSelectFilter:
                                              _service.selectSubFilter,
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  SizedBox(width: 8.w),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CurrencyPillComponent(
                                        assetPath:
                                            'assets/images/diamond-icon.png',
                                        iconWidth: 18.r,
                                        iconHeight: 15.r,
                                        value: _service.formatNumber(
                                          _service.dimasBalance,
                                        ),
                                        plusBackground:
                                            const Color(0xFF54C2FF),
                                        plusIconColor: const Color(0xFF120B24),
                                        plusBorderColor:
                                            const Color(0x88FFFFFF),
                                        onTap: _service.openDimasCategory,
                                      ),
                                      SizedBox(width: 7.w),
                                      CurrencyPillComponent(
                                        assetPath:
                                            'assets/images/coin-icon.png',
                                        iconWidth: 17.r,
                                        iconHeight: 17.r,
                                        value: _service.formatNumber(
                                          _service.coinsBalance,
                                        ),
                                        plusBackground:
                                            Colors.white.withValues(alpha: 0.14),
                                        plusIconColor: Colors.white,
                                        plusBorderColor:
                                            const Color(0x55FFFFFF),
                                        onTap: _service.openDimasCategory,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                            .animate()
                            .fadeIn(duration: 220.ms)
                            .slideY(
                              begin: -0.10,
                              end: 0,
                              curve: Curves.easeOutCubic,
                            ),
                        SizedBox(height: 8.r),

                        //? Split principal: Grade 2×3 + Painel Preview ao Vivo
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: ShopCatalogGridPartial(
                                  service: _service,
                                )
                                    .animate()
                                    .fadeIn(duration: 260.ms, delay: 40.ms)
                                    .slideY(
                                      begin: 0.04,
                                      end: 0,
                                      curve: Curves.easeOutCubic,
                                    ),
                              ),
                              SizedBox(width: 10.w),
                              ShopLivePreviewPartial(
                                service: _service,
                                onRequestRealMoneyCheckout:
                                    _openPaymentCheckout,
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

class _ShopSparklesPainter extends CustomPainter {
  final Animation<double> progress;
  final Paint _starPaint = Paint()..style = PaintingStyle.fill;
  final Path _starPath = Path();

  _ShopSparklesPainter({required this.progress}) : super(repaint: progress);

  static const double _designWidth = 915.0;
  static const double _designHeight = 412.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final sx = size.width / _designWidth;
    final sy = size.height / _designHeight;
    final phase = progress.value * 2 * math.pi;

    _drawFourPointStar(
      canvas,
      Offset(213 * sx, 69 * sy),
      5.5,
      Colors.white.withValues(
        alpha: 0.45 + 0.30 * (0.5 + 0.5 * math.sin(phase)),
      ),
    );
    _drawFourPointStar(
      canvas,
      Offset(681 * sx, 103 * sy),
      7.0,
      Colors.white.withValues(
        alpha: 0.50 + 0.32 * (0.5 + 0.5 * math.sin(phase + 2.0)),
      ),
    );
    _drawFourPointStar(
      canvas,
      Offset(857 * sx, 123 * sy),
      5.0,
      const Color(0xFF66FFCC).withValues(
        alpha: 0.45 + 0.30 * (0.5 + 0.5 * math.sin(phase + 4.1)),
      ),
    );
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final inner = radius * 0.35;
    _starPath.reset();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? radius : inner;
      final angle = (i * math.pi / 4) - (math.pi / 2);
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        _starPath.moveTo(pt.dx, pt.dy);
      } else {
        _starPath.lineTo(pt.dx, pt.dy);
      }
    }
    _starPath.close();
    _starPaint.color = color;
    canvas.drawPath(_starPath, _starPaint);
  }

  @override
  bool shouldRepaint(covariant _ShopSparklesPainter oldDelegate) => false;
}
