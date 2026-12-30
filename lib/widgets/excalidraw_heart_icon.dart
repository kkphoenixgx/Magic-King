import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/core/theme/app_theme.dart';

/// Ícone oficial de coração artesanal estilo Excalidraw/RoughJS do Magic King
/// (rasterizado de `docs/design/elements/svg/coracao.svg` no mesmo padrão
/// visual dos 19 elementos do jogo).
///
/// Suporta:
/// - Redimensionamento com `cacheWidth`/`cacheHeight` adaptados ao DPR para
///   memória e performance ideais;
/// - Batimento cardíaco contínuo suave quando [animateBeat] é `true`;
/// - Pulso único tátil sempre que [beatTrigger] muda de valor (útil para
///   transições de modo/formato sem manter um ticker contínuo).
class ExcalidrawHeartIcon extends StatefulWidget {
  /// Caminho canônico do asset PNG transparente (`128x128` RGBA).
  static const String assetPath = 'assets/images/excalidraw_heart.png';

  /// Resolução nativa do asset PNG (usada como teto de decodificação).
  static const int _nativeAssetPx = 128;

  /// Dimensão base do ícone em unidades de design (escalada via `.r` quando
  /// [scaleWithScreenUtil] for `true`).
  final double size;

  /// Quando `true`, executa um batimento cardíaco duplo suave em loop.
  final bool animateBeat;

  /// Valor opcional que dispara um pulso único de batimento sempre que mudar
  /// (ex.: índice de modo ou formato selecionado).
  final Object? beatTrigger;

  /// Aplica `.r` do `flutter_screenutil` sobre [size] (padrão do projeto).
  final bool scaleWithScreenUtil;

  /// Rótulo de acessibilidade opcional; quando nulo o ícone é decorativo.
  final String? semanticLabel;

  const ExcalidrawHeartIcon({
    super.key,
    this.size = 13,
    this.animateBeat = false,
    this.beatTrigger,
    this.scaleWithScreenUtil = true,
    this.semanticLabel,
  });

  @override
  State<ExcalidrawHeartIcon> createState() => _ExcalidrawHeartIconState();
}

class _ExcalidrawHeartIconState extends State<ExcalidrawHeartIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _ambientEnabled = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    // Curva orgânica de batimento cardíaco duplo ("lub-dub") com pausa calma.
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.18)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.18, end: 1.02)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.02, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 44,
      ),
    ]).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ambientEnabled = shouldAnimateAmbient(context);
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ExcalidrawHeartIcon oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.animateBeat != oldWidget.animateBeat) {
      _syncAnimation();
    } else if (!widget.animateBeat &&
        _ambientEnabled &&
        widget.beatTrigger != null &&
        widget.beatTrigger != oldWidget.beatTrigger) {
      _controller.forward(from: 0.0);
    }
  }

  void _syncAnimation() {
    if (!_ambientEnabled) {
      if (_controller.isAnimating || _controller.value != 0.0) {
        _controller
          ..stop()
          ..value = 0.0;
      }
      return;
    }

    if (widget.animateBeat) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating || _controller.value != 0.0) {
      _controller
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dim = widget.scaleWithScreenUtil ? widget.size.r : widget.size;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (dim * dpr).round().clamp(32, ExcalidrawHeartIcon._nativeAssetPx);

    final image = Image.asset(
      ExcalidrawHeartIcon.assetPath,
      width: dim,
      height: dim,
      cacheWidth: cachePx,
      cacheHeight: cachePx,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.semanticLabel == null,
    );

    if (!_ambientEnabled ||
        (!widget.animateBeat && widget.beatTrigger == null)) {
      return image;
    }

    return AnimatedBuilder(
      animation: _scaleAnimation,
      child: image,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
    );
  }
}

/// Badge compacto que combina um valor numérico de vida (HP) com o coração
/// artesanal [ExcalidrawHeartIcon] (ex.: `20 [coração]`).
class HeartStatBadge extends StatelessWidget {
  final int value;
  final TextStyle? textStyle;
  final double iconSize;
  final double gap;
  final bool iconLeading;
  final bool animateBeat;
  final Object? beatTrigger;

  const HeartStatBadge({
    super.key,
    required this.value,
    this.textStyle,
    this.iconSize = 13,
    this.gap = 3,
    this.iconLeading = false,
    this.animateBeat = false,
    this.beatTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = textStyle ?? AppTypography.stat(size: 11);
    final heart = ExcalidrawHeartIcon(
      size: iconSize,
      animateBeat: animateBeat,
      beatTrigger: beatTrigger,
    );
    final label = Text(
      '$value',
      style: resolvedStyle,
      maxLines: 1,
      softWrap: false,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: iconLeading
          ? [heart, SizedBox(width: gap.w), label]
          : [label, SizedBox(width: gap.w), heart],
    );
  }
}

/// Linha visual coesa para especificações de formato/modo de partida
/// substituindo strings com emoji `♥` (ex.: `12c · 20 [coração]`,
/// `Bullet · 12c / 20 [coração]` ou `CLÁSSICO · BULLET · 12c · 20 [coração]`).
///
/// Mantém o componente totalmente desacoplado de modelos/services de tela.
class FormatSpecRow extends StatelessWidget {
  /// Prefixo opcional exibido antes da contagem de cartas (ex.: `'Bullet'` ou
  /// `'CLÁSSICO · BULLET'`).
  final String? prefix;

  /// Quantidade de cartas no deck do formato (ex.: `12`, `16`, `20`).
  final int cardCount;

  /// Pontos de vida iniciais do jogador (ex.: `20`, `30`, `40`).
  final int playerHp;

  /// Separador entre [prefix] e a contagem de cartas.
  final String prefixSeparator;

  /// Separador entre `{cardCount}c` e `{playerHp}` (ex.: `' · '` ou `' / '`).
  final String separator;

  /// Estilo tipográfico compartilhado por toda a linha.
  final TextStyle? textStyle;

  /// Tamanho do [ExcalidrawHeartIcon] em unidades de design (`.r`).
  final double heartSize;

  /// Espaçamento horizontal entre o número de HP e o coração.
  final double heartGap;

  /// Ativa batimento suave contínuo no coração quando destacado.
  final bool animateBeat;

  /// Dispara pulso único no coração ao trocar de modo ou formato.
  final Object? beatTrigger;

  /// Alinhamento horizontal da linha.
  final MainAxisAlignment mainAxisAlignment;

  const FormatSpecRow({
    super.key,
    this.prefix,
    required this.cardCount,
    required this.playerHp,
    this.prefixSeparator = ' · ',
    this.separator = ' · ',
    this.textStyle,
    this.heartSize = 12.5,
    this.heartGap = 2.5,
    this.animateBeat = false,
    this.beatTrigger,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = textStyle ?? AppTypography.bubbleButton(size: 9.5);
    final hasPrefix = prefix != null && prefix!.isNotEmpty;
    final leadText = hasPrefix
        ? '$prefix$prefixSeparator${cardCount}c$separator$playerHp'
        : '${cardCount}c$separator$playerHp';

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            leadText,
            style: resolvedStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
        SizedBox(width: heartGap.w),
        ExcalidrawHeartIcon(
          size: heartSize,
          animateBeat: animateBeat,
          beatTrigger: beatTrigger,
        ),
      ],
    );
  }
}
