import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Moldura compartilhada das telas secundárias do Magic King (Perfil,
/// Configurações, Conquistas e Report): fundo *Noite Estrelada* com partículas
/// cintilantes sutis, `SafeArea` e cabeçalho padronizado com botão Voltar.
class StarryScreenShell extends StatefulWidget {
  final String title;
  final Color titleColor;
  final LinearGradient tintGradient;
  final Widget? trailing;
  final Widget child;
  final VoidCallback? onBack;
  final EdgeInsetsGeometry? contentPadding;

  const StarryScreenShell({
    super.key,
    required this.title,
    required this.child,
    this.titleColor = const Color(0xFFFFF9EE),
    this.tintGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xD91E133E), Color(0xEB140D2C)],
    ),
    this.trailing,
    this.onBack,
    this.contentPadding,
  });

  @override
  State<StarryScreenShell> createState() => _StarryScreenShellState();
}

class _StarryScreenShellState extends State<StarryScreenShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dustController;

  @override
  void initState() {
    super.initState();
    _dustController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldAnimateAmbient(context)) {
      if (!_dustController.isAnimating) _dustController.repeat();
    } else if (_dustController.isAnimating) {
      _dustController.stop();
    }
  }

  @override
  void dispose() {
    _dustController.dispose();
    super.dispose();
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
          //? Pintura Van Gogh + véu tonal específico da tela
          Image.asset(
            'assets/images/purple_vangogh_bg.jpg',
            fit: BoxFit.cover,
            cacheWidth: bgCacheWidth,
            filterQuality: FilterQuality.medium,
          ),
          DecoratedBox(
            decoration: BoxDecoration(gradient: widget.tintGradient),
          ),

          //? Poeira estelar suave dando vida sem distrair a leitura
          RepaintBoundary(
            child: CustomPaint(
              painter: _AmbientStarDustPainter(progress: _dustController),
            ),
          ),

          //? Conteúdo protegido pela SafeArea
          SafeArea(
            child: Padding(
              padding: widget.contentPadding ??
                  EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.r),
              child: Column(
                children: [
                  SizedBox(
                    height: 40.r,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _StarryBackButton(
                                onTap: widget.onBack ??
                                    () => Navigator.of(context).maybePop(),
                              ),
                              SizedBox(width: 10.w),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    widget.title,
                                    style: AppTypography.sectionTitle(
                                      size: 22,
                                      color: widget.titleColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.trailing != null) ...[
                          SizedBox(width: 12.w),
                          widget.trailing!,
                        ],
                      ],
                    ),
                  ).animate().fadeIn(duration: 240.ms).slideY(
                        begin: -0.14,
                        end: 0,
                        curve: Curves.easeOutCubic,
                      ),
                  SizedBox(height: 10.r),
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarryBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _StarryBackButton({required this.onTap});

  @override
  State<_StarryBackButton> createState() => _StarryBackButtonState();
}

class _StarryBackButtonState extends State<_StarryBackButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : (_isHovered ? 1.04 : 1.0),
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: 34.r,
            height: 34.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF322361),
              borderRadius: AppRadius.sharpBorder,
              border: Border.all(
                color: Colors.white.withValues(alpha: _isHovered ? 0.45 : 0.20),
                width: AppStroke.hairline,
              ),
            ),
            child: Icon(
              AppIcons.arrowLeft,
              size: 16.r,
              color: const Color(0xFFFFF9EE),
            ),
          ),
        ),
      ),
    );
  }
}

class _AmbientStarDustPainter extends CustomPainter {
  final Animation<double> progress;
  final Paint _motePaint = Paint()..style = PaintingStyle.fill;

  _AmbientStarDustPainter({required this.progress}) : super(repaint: progress);

  static const List<({double x, double y, double r, double phase, Color color})>
      _motes = [
    (x: 0.08, y: 0.22, r: 2.2, phase: 0.0, color: Color(0xFFFFE169)),
    (x: 0.24, y: 0.14, r: 1.8, phase: 1.1, color: Color(0xFF54C2FF)),
    (x: 0.46, y: 0.09, r: 2.0, phase: 2.2, color: Color(0xFFFFFFFF)),
    (x: 0.72, y: 0.16, r: 2.4, phase: 3.3, color: Color(0xFF33E8B2)),
    (x: 0.88, y: 0.28, r: 1.9, phase: 4.1, color: Color(0xFFFFE169)),
    (x: 0.92, y: 0.74, r: 2.2, phase: 5.0, color: Color(0xFFDF9EFF)),
    (x: 0.14, y: 0.82, r: 1.7, phase: 2.8, color: Color(0xFF33E8B2)),
    (x: 0.54, y: 0.91, r: 2.0, phase: 0.7, color: Color(0xFFFFFFFF)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = progress.value * 2 * math.pi;
    for (final mote in _motes) {
      final twinkle = 0.35 + 0.55 * (0.5 + 0.5 * math.sin(t * 2 + mote.phase));
      final driftY = math.sin(t + mote.phase) * 5.0;
      final center = Offset(
        size.width * mote.x,
        (size.height * mote.y) + driftY,
      );
      _motePaint.color = mote.color.withValues(alpha: twinkle * 0.65);
      canvas.drawCircle(center, mote.r, _motePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientStarDustPainter oldDelegate) => false;
}
