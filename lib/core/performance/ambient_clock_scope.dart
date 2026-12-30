import 'package:flutter/material.dart';

/// Retorna `true` quando animações ambientes decorativas devem rodar,
/// respeitando `MediaQuery.disableAnimationsOf(context)` e um eventual
/// [AmbientClockScope] ancestral.
bool shouldAnimateAmbient(BuildContext context) {
  if (MediaQuery.disableAnimationsOf(context)) return false;
  final inherited =
      context.dependOnInheritedWidgetOfExactType<_AmbientClockInherited>();
  return inherited?.enabled ?? true;
}

/// Escopo leve opcional que compartilha um único relógio contínuo de animações
/// ambientes (sem causar rebuilds na sub-árvore a cada frame) e permite pausar
/// animações ambientes em bloco.
class AmbientClockScope extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Duration period;

  const AmbientClockScope({
    super.key,
    required this.child,
    this.enabled = true,
    this.period = const Duration(seconds: 60),
  });

  /// Retorna o [Animation<double>] compartilhado, se existir um
  /// [AmbientClockScope] acima na árvore.
  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_AmbientClockInherited>()
        ?.clock;
  }

  /// Indica se animações ambientes estão habilitadas no escopo atual.
  static bool isEnabledOf(BuildContext context) =>
      shouldAnimateAmbient(context);

  @override
  State<AmbientClockScope> createState() => _AmbientClockScopeState();
}

class _AmbientClockScopeState extends State<AmbientClockScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.period > Duration.zero
          ? widget.period
          : const Duration(seconds: 60),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant AmbientClockScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    final periodChanged =
        oldWidget.period != widget.period && widget.period > Duration.zero;
    if (periodChanged) {
      _controller.duration = widget.period;
    }
    if (periodChanged || oldWidget.enabled != widget.enabled) {
      _syncTicker(restartIfAnimating: periodChanged);
    }
  }

  void _syncTicker({bool restartIfAnimating = false}) {
    final active =
        widget.enabled && !MediaQuery.disableAnimationsOf(context);
    if (active) {
      if (restartIfAnimating || !_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AmbientClockInherited(
      clock: _controller,
      enabled: widget.enabled && !MediaQuery.disableAnimationsOf(context),
      child: widget.child,
    );
  }
}

class _AmbientClockInherited extends InheritedWidget {
  final Animation<double> clock;
  final bool enabled;

  const _AmbientClockInherited({
    required this.clock,
    required this.enabled,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _AmbientClockInherited oldWidget) {
    return oldWidget.clock != clock || oldWidget.enabled != enabled;
  }
}
