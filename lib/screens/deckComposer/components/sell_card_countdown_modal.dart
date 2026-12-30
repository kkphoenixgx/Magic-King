import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Botão rodapé `Vender carta` em vidro carmesim com moeda e brilhos de bolha.
class SellCardButton extends StatefulWidget {
  final VoidCallback? onTap;

  const SellCardButton({
    super.key,
    required this.onTap,
  });

  @override
  State<SellCardButton> createState() => _SellCardButtonState();
}

class _SellCardButtonState extends State<SellCardButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final alphaFactor = enabled ? 1.0 : 0.45;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final coinCacheDim = (15.r * dpr).round().clamp(24, 64);

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _isPressed = false);
                widget.onTap?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _isPressed = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered && enabled ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutBack,
          child: SizedBox(
            width: 128.w,
            height: 32.r,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 128.w,
                  height: 32.r,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFFD93B58)
                            .withValues(alpha: 0.40 * alphaFactor),
                        const Color(0xFF7A152B)
                            .withValues(alpha: 0.53 * alphaFactor),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: const Color(0xFFFF8599)
                          .withValues(alpha: 0.87 * alphaFactor),
                      width: AppStroke.bubble,
                    ),
                    boxShadow: enabled
                        ? [
                            BoxShadow(
                              color: const Color(0x44D93B58),
                              blurRadius: _isHovered ? 16 : 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/coin-icon.png',
                        width: 15.r,
                        height: 15.r,
                        fit: BoxFit.contain,
                        cacheWidth: coinCacheDim,
                        cacheHeight: coinCacheDim,
                        color: enabled
                            ? null
                            : Colors.white.withValues(alpha: 0.45),
                        colorBlendMode: enabled ? null : BlendMode.modulate,
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Vender carta',
                            maxLines: 1,
                            style: AppTypography.bubbleButton(
                              size: 11,
                              color: Colors.white.withValues(alpha: alphaFactor),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: BubbleHighlightsOverlay(
                    strokeWidth: 1.3,
                    inset: 3.5,
                    cornerSpan: 7.5,
                    pillSize: const Size(0, 0),
                    animate: enabled,
                    opacity: alphaFactor,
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

/// Modal `Modal / ConfirmDeleteCard` fiel a `State/Modal_DeleteCard5s` em
/// `magic_king_home.fig`: trava o botão `sim` por 5 segundos (`sim (5s)` → `sim`)
/// para evitar venda/exclusão acidental de cartas.
class SellCardCountdownModal extends StatefulWidget {
  final DeckCatalogCard card;
  final int countdownSeconds;
  final Duration tickDuration;

  const SellCardCountdownModal({
    super.key,
    required this.card,
    this.countdownSeconds = 5,
    this.tickDuration = const Duration(seconds: 1),
  });

  @override
  State<SellCardCountdownModal> createState() => _SellCardCountdownModalState();
}

class _SellCardCountdownModalState extends State<SellCardCountdownModal> {
  late int _remainingSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.countdownSeconds;
    if (_remainingSeconds > 0) {
      _timer = Timer.periodic(widget.tickDuration, (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= 0) {
            _remainingSeconds = 0;
            timer.cancel();
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = _remainingSeconds <= 0;

    return StarryModalSurface(
      width: 448,
      maxHeight: 196,
      padding: EdgeInsets.all(18.r),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF02B143B), Color(0xFA160E28)],
      ),
      borderColor: const Color(0xBBFF8599),
      borderWidth: AppStroke.bubble,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //? Pílula de recompensa em moedas
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 3.r,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xB3120B24),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/coin-icon.png',
                      width: 15.r,
                      height: 15.r,
                      fit: BoxFit.contain,
                      cacheWidth: 48,
                      cacheHeight: 48,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        '${widget.card.name} · +${widget.card.sellValueCoins} moedas',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.uiBold(
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.r),
              Text(
                'VOCÊ TEM CERTEZA QUE DESEJA DELETAR ESSA CARTA?',
                textAlign: TextAlign.center,
                style: AppTypography.sectionTitle(
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.r),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CountdownConfirmButton(
                remainingSeconds: _remainingSeconds,
                onTap: canConfirm
                    ? () => Navigator.of(context).pop(true)
                    : null,
              ),
              SizedBox(width: 12.w),
              StarryBubbleButton(
                label: 'não',
                width: 128,
                height: 38,
                fontSize: 13.5,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ],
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

class _CountdownConfirmButton extends StatelessWidget {
  final int remainingSeconds;
  final VoidCallback? onTap;

  const _CountdownConfirmButton({
    required this.remainingSeconds,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = remainingSeconds <= 0;
    final label = unlocked ? 'sim' : 'sim (${remainingSeconds}s)';

    if (unlocked) {
      return StarryBubbleButton.danger(
        label: label,
        width: 128,
        height: 38,
        fontSize: 13.5,
        onTap: onTap,
      );
    }

    return Container(
      width: 128.w,
      height: 38.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFD93B58).withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0xFFFF788E).withValues(alpha: 0.26),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.cycle,
            size: 12.r,
            color: const Color(0xFFFFB3BF).withValues(alpha: 0.65),
          ),
          SizedBox(width: 5.w),
          Text(
            label,
            style: AppTypography.bubbleButton(
              size: 13,
              color: const Color(0xFFFFB3BF).withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}
