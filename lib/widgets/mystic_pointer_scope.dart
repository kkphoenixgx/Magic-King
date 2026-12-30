import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Controlador reativo que rastreia a posição global do toque/ponteiro e
/// retorna suavemente a `null` (olhar centralizado) após [idleResetDuration]
/// sem interação.
class MysticPointerController extends ValueNotifier<Offset?> {
  Duration _idleResetDuration;
  Timer? _idleTimer;
  bool _isDisposed = false;

  Duration get idleResetDuration => _idleResetDuration;

  MysticPointerController({
    this._idleResetDuration = const Duration(milliseconds: 1800),
    Offset? initialPosition,
  }) : super(initialPosition);

  /// Atualiza o intervalo de inatividade do controlador, reagendando o timer
  /// ativo quando houver retorno pendente ao centro.
  void updateIdleResetDuration(Duration duration) {
    if (_isDisposed || _idleResetDuration == duration) return;
    _idleResetDuration = duration;
    if (_idleTimer?.isActive ?? false) {
      _idleTimer?.cancel();
      _idleTimer = Timer(_idleResetDuration, _handleIdleTimeout);
    }
  }

  /// Atualiza a posição global do ponteiro e reinicia o temporizador de
  /// retorno ao centro. Ignora micro-deslocamentos menores que 1px lógico.
  void updatePointer(Offset globalPosition) {
    if (_isDisposed) return;

    final current = value;
    if (current == null || (current - globalPosition).distanceSquared >= 1.0) {
      value = globalPosition;
    }

    _idleTimer?.cancel();
    _idleTimer = Timer(_idleResetDuration, _handleIdleTimeout);
  }

  /// Reseta imediatamente o ponteiro para `null` (centro) e cancela qualquer
  /// temporizador pendente.
  void resetPointer() {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (!_isDisposed && value != null) {
      value = null;
    }
  }

  void _handleIdleTimeout() {
    _idleTimer = null;
    if (!_isDisposed && value != null) {
      value = null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
    super.dispose();
  }
}

/// Escopo que captura toques, arrastos e hover de ponteiro de forma
/// transparente (`HitTestBehavior.translucent`) e os expõe via [InheritedWidget]
/// sem causar rebuilds na sub-árvore quando o dedo/cursor se move.
class MysticPointerScope extends StatefulWidget {
  final Widget child;
  final MysticPointerController? controller;
  final Duration idleResetDuration;

  const MysticPointerScope({
    super.key,
    required this.child,
    this.controller,
    this.idleResetDuration = const Duration(milliseconds: 1800),
  });

  /// Obtém o [ValueListenable<Offset?>] do [MysticPointerScope] ancestral, ou
  /// `null` caso não exista escopo acima na árvore.
  static ValueListenable<Offset?>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_MysticPointerInherited>()
        ?.pointerListenable;
  }

  @override
  State<MysticPointerScope> createState() => _MysticPointerScopeState();
}

class _MysticPointerScopeState extends State<MysticPointerScope> {
  MysticPointerController? _ownedController;

  MysticPointerController get _effectiveController =>
      widget.controller ?? _ownedController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownedController = MysticPointerController(
        idleResetDuration: widget.idleResetDuration,
      );
    }
  }

  @override
  void didUpdateWidget(covariant MysticPointerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (widget.controller != null) {
        _ownedController?.dispose();
        _ownedController = null;
      } else {
        _ownedController = MysticPointerController(
          idleResetDuration: widget.idleResetDuration,
        );
      }
    } else if (widget.controller == null &&
        widget.idleResetDuration != oldWidget.idleResetDuration) {
      _ownedController?.updateIdleResetDuration(widget.idleResetDuration);
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    _ownedController = null;
    super.dispose();
  }

  void _onPointerEvent(PointerEvent event) {
    _effectiveController.updatePointer(event.position);
  }

  @override
  Widget build(BuildContext context) {
    return _MysticPointerInherited(
      pointerListenable: _effectiveController,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerEvent,
        onPointerMove: _onPointerEvent,
        onPointerHover: _onPointerEvent,
        child: widget.child,
      ),
    );
  }
}

class _MysticPointerInherited extends InheritedWidget {
  final ValueListenable<Offset?> pointerListenable;

  const _MysticPointerInherited({
    required this.pointerListenable,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant _MysticPointerInherited oldWidget) {
    return oldWidget.pointerListenable != pointerListenable;
  }
}
