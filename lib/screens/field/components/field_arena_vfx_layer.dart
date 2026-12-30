import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/screens/field/models/arena_hotspot_models.dart';
import 'package:magic_king/screens/field/services/arena_interaction_service.dart';
import 'package:magic_king/screens/field/services/arena_vfx_asset_resolver.dart';

/// Camada 2 (Props Reais PNG Animados & Interatividade de Cenário).
///
/// Renderiza os 35 objetos recortados em PNG transparente (`O1..O17` e `P1..P18`)
/// e seus 13 frames de estado animado dentro da **mesma projeção matemática**
/// `FittedBox(BoxFit.cover)` + `RotatedBox(quarterTurns: isPortrait ? 3 : 0)` em
/// espaço nativo `1344×756` da Camada 1 ([FieldArenaBackground]).
///
/// - **Zero efeitos desenhados via código fingindo ser objetos**: cada prop é o
///   próprio asset PNG real sofrendo transformações físicas e trocas/crossfades
///   de frames PNG reais.
/// - **0% CPU quando ocioso**: o único [Ticker] só roda enquanto houver props
///   animando, runas acesas ou carimbo de cera visível.
/// - **Toque limpo (`< 8px`)**: escuta via [Listener] translúcido sem jamais
///   interceptar drag-and-drop das cartas.
class FieldArenaVfxLayer extends StatefulWidget {
  /// Mantido para compatibilidade pública da camada.
  static const int maxParticles = 28;

  /// Mantido para compatibilidade pública da camada em modo Reduzir Movimento.
  static const int reducedMotionMaxParticles = 8;

  /// Deslocamento máximo permitido entre `down` e `up` para contar como toque limpo.
  static const double maxTapSlopPx = 8.0;

  /// Largura nativa do canvas da arena (`1344×756`, 16:9).
  static const double arenaCanvasWidth = 1344.0;

  /// Altura nativa do canvas da arena (`1344×756`, 16:9).
  static const double arenaCanvasHeight = 756.0;

  final IArenaInteractionService service;
  final bool isPortrait;
  final IArenaVfxAssetResolver? assetResolver;
  final bool reduceMotion;
  final Rect? excludedTopBand;
  final Rect? excludedBottomBand;

  const FieldArenaVfxLayer({
    super.key,
    required this.service,
    required this.isPortrait,
    this.assetResolver,
    this.reduceMotion = false,
    this.excludedTopBand,
    this.excludedBottomBand,
  });

  @override
  State<FieldArenaVfxLayer> createState() => _FieldArenaVfxLayerState();
}

class _FieldArenaVfxLayerState extends State<FieldArenaVfxLayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Map<String, _PropAnimTrack> _tracks = <String, _PropAnimTrack>{};
  final Set<String> _activeTrackIds = <String>{};

  Size _viewportSize = Size.zero;
  Duration? _lastElapsed;
  int _lastObservedSequence = 0;
  int? _activePointerId;
  Offset? _pointerDownPosition;
  bool _effectiveReduceMotion = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _initTracksForHotspots();
    _lastObservedSequence = widget.service.triggerSequence;
    widget.service.addListener(_onServiceChanged);
  }

  void _initTracksForHotspots() {
    for (final track in _tracks.values) {
      track.dispose();
    }
    _tracks.clear();
    _activeTrackIds.clear();

    for (final spec in widget.service.hotspots) {
      final track = _PropAnimTrack(spec: spec);
      if (spec.id == 'O17') {
        track.candleState = widget.service.candleState;
      }
      _tracks[spec.id] = track;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotionPreference();
  }

  @override
  void didUpdateWidget(covariant FieldArenaVfxLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_onServiceChanged);
      if (_ticker.isActive) {
        _ticker.stop();
        _lastElapsed = null;
      }
      _initTracksForHotspots();
      _lastObservedSequence = widget.service.triggerSequence;
      widget.service.addListener(_onServiceChanged);
    }
    _syncMotionPreference();
  }

  void _syncMotionPreference() {
    final reduce = widget.reduceMotion || !shouldAnimateAmbient(context);
    if (reduce != _effectiveReduceMotion) {
      _effectiveReduceMotion = reduce;
      for (final track in _tracks.values) {
        track.reduceMotion = reduce;
      }
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_onServiceChanged);
    _ticker.dispose();
    for (final track in _tracks.values) {
      track.dispose();
    }
    _tracks.clear();
    _activeTrackIds.clear();
    super.dispose();
  }

  void _onServiceChanged() {
    final candleTrack = _tracks['O17'];
    if (candleTrack != null &&
        candleTrack.candleState != widget.service.candleState) {
      candleTrack.candleState = widget.service.candleState;
      candleTrack.notifyTick();
    }

    final currentSeq = widget.service.triggerSequence;
    if (currentSeq == _lastObservedSequence) {
      return;
    }
    _lastObservedSequence = currentSeq;

    final event = widget.service.lastEvent;
    if (event == null) return;

    _activateProp(
      event.hotspot.id,
      candleState: event.candleStateAfter,
      fromCombo: false,
    );

    if (event.secretCombo != null) {
      _triggerSecretCombo(event.secretCombo!);
    }

    _ensureTickerRunning();
  }

  void _activateProp(
    String id, {
    CandleState? candleState,
    bool fromCombo = false,
    double? overrideDurationSec,
    double? overrideVisualDurationSec,
  }) {
    final track = _tracks[id];
    if (track == null) return;

    final baseSec = overrideDurationSec ?? (track.spec.durationMs / 1000.0);
    double visualSec = overrideVisualDurationSec ?? baseSec;
    if (overrideVisualDurationSec == null) {
      if (id == 'P17') {
        // Animação do carimbo (0.82s) + selo de cera MK impresso por 2.5s.
        visualSec = baseSec + 2.50;
      } else if (id == 'O17' && candleState == CandleState.extinguished) {
        visualSec = 1.20;
      } else if (id == 'P8' || id == 'P9' || id == 'P10') {
        // Pedras rúnicas permanecem acesas por 3.5s aguardando a Tríade Rúnica.
        visualSec = 3.50;
      }
    }

    // Ampulhetas O6 e P14 alternam paridade de 180° sem dar salto brusco ao concluir.
    if (id == 'O6' || id == 'P14') {
      track.flipStartAngle = track.flipEndAngle;
      track.flipEndAngle = track.flipStartAngle + math.pi;
    } else if (id == 'O8') {
      // Engrenagens acumulam rotação de +180° continuamente sem snap-back.
      track.flipStartAngle = track.flipEndAngle;
      track.flipEndAngle = track.flipStartAngle + math.pi;
    }

    track.reduceMotion = _effectiveReduceMotion;
    track.active = true;
    track.fromCombo = fromCombo;
    track.elapsed = 0.0;
    track.duration = baseSec;
    track.visualDuration = visualSec;
    if (candleState != null) {
      track.candleState = candleState;
    }

    _activeTrackIds.add(id);
    track.notifyTick();
  }

  void _triggerSecretCombo(ArenaSecretComboKind kind) {
    if (kind == ArenaSecretComboKind.cosmicAlignment) {
      // Combo 1 (Observatório): anima simultaneamente O1 + O6 + O16 em sincronia.
      for (final id in const ['O1', 'O6', 'O16']) {
        _activateProp(
          id,
          fromCombo: true,
          overrideDurationSec: 1.45,
          overrideVisualDurationSec: 1.55,
        );
      }
    } else {
      // Combo 2 (Pergaminho): ilumina P8+P9+P10 juntos e desperta P12, P16 e P18!
      for (final id in const ['P8', 'P9', 'P10']) {
        _activateProp(
          id,
          fromCombo: true,
          overrideDurationSec: 1.20,
          overrideVisualDurationSec: 2.60,
        );
      }
      _activateProp(
        'P12',
        fromCombo: true,
        overrideDurationSec: 1.65,
        overrideVisualDurationSec: 1.85,
      );
      _activateProp(
        'P16',
        fromCombo: true,
        overrideDurationSec: 1.50,
        overrideVisualDurationSec: 1.50,
      );
      _activateProp(
        'P18',
        fromCombo: true,
        overrideDurationSec: 1.25,
        overrideVisualDurationSec: 1.25,
      );
    }
  }

  void _ensureTickerRunning() {
    if (_activeTrackIds.isNotEmpty && !_ticker.isActive) {
      _lastElapsed = null;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    final rawDt = prev == null
        ? (1.0 / 60.0)
        : (elapsed - prev).inMicroseconds / 1000000.0;
    final dt = rawDt.clamp(0.0, 1.0 / 30.0);

    List<String>? finishedIds;
    for (final id in _activeTrackIds) {
      final track = _tracks[id];
      if (track == null || !track.active) {
        (finishedIds ??= <String>[]).add(id);
        continue;
      }
      track.elapsed += dt;
      if (track.elapsed >= track.visualDuration) {
        track.elapsed = track.visualDuration;
        track.active = false;
        track.fromCombo = false;
        (finishedIds ??= <String>[]).add(id);
      }
      track.notifyTick();
    }

    if (finishedIds != null) {
      for (final id in finishedIds) {
        _activeTrackIds.remove(id);
      }
    }

    if (_activeTrackIds.isEmpty && _ticker.isActive) {
      _ticker.stop();
      _lastElapsed = null;
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointerId = event.pointer;
    _pointerDownPosition = event.localPosition;
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_activePointerId == event.pointer) {
      _activePointerId = null;
      _pointerDownPosition = null;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_activePointerId != event.pointer || _pointerDownPosition == null) {
      return;
    }
    final downPos = _pointerDownPosition!;
    _activePointerId = null;
    _pointerDownPosition = null;

    if ((event.localPosition - downPos).distance >=
        FieldArenaVfxLayer.maxTapSlopPx) {
      return;
    }

    if (_viewportSize.isEmpty) return;
    final hit = widget.service.hitTestViewport(
      event.localPosition,
      viewportSize: _viewportSize,
      isPortrait: widget.isPortrait,
      excludedTopBand: widget.excludedTopBand,
      excludedBottomBand: widget.excludedBottomBand,
    );
    if (hit == null) return;
    widget.service.triggerHotspot(hit.id);
  }

  @override
  Widget build(BuildContext context) {
    final hotspots = widget.service.hotspots;
    final p17Track = _tracks['P17'];

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = constraints.biggest;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _handlePointerDown,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerCancel,
          child: IgnorePointer(
            child: SizedBox.expand(
              child: ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  child: RotatedBox(
                    quarterTurns: widget.isPortrait ? 3 : 0,
                    child: SizedBox(
                      width: FieldArenaVfxLayer.arenaCanvasWidth,
                      height: FieldArenaVfxLayer.arenaCanvasHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Selo de cera real MK carimbado no pergaminho à esquerda de P17.
                          if (p17Track != null &&
                              p17Track.spec.secondaryAssetPath != null)
                            _WaxStampMarkProp(track: p17Track),

                          // Os 17 (Observatório) ou 18 (Pergaminho) props PNG reais.
                          for (final spec in hotspots)
                            if (_tracks[spec.id] case final track?)
                              _AnimatedArenaPropWidget(
                                key: ValueKey<String>(spec.id),
                                track: track,
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Estado mutável leve por prop que notifica somente o próprio widget durante sua animação.
final class _PropAnimTrack extends ChangeNotifier {
  final ArenaHotspotSpec spec;
  bool active = false;
  bool fromCombo = false;
  bool reduceMotion = false;
  double elapsed = 0.0;
  double duration = 0.7;
  double visualDuration = 0.7;
  CandleState candleState = CandleState.lit;
  double flipStartAngle = 0.0;
  double flipEndAngle = 0.0;

  _PropAnimTrack({required this.spec});

  void notifyTick() {
    notifyListeners();
  }
}

/// Tipo de composição do frame PNG ativo sobre o PNG base.
enum _ActiveFrameMode {
  /// Sem frame alternativo (apenas transformações físicas no PNG base).
  none,

  /// Frame com halo/brilho +18px em cada lado (sobreposto pixel-a-pixel).
  glowHaloOverlay,

  /// Frame de poção borbulhando com rolha e bolhas subindo acima do frasco.
  risingBottleReplacement,

  /// Frame substituto ancorado na base (baú aberto, fogueira acesa).
  groundedReplacement,

  /// Frame substituto mais largo centralizado (diário aberto).
  wideCenterReplacement,

  /// Vela O17 com 3 estados persistentes (`o17`, `o17_flared`, `o17_extinguished`).
  threeStateCandle,
}

_ActiveFrameMode _activeFrameModeFor(ArenaHotspotSpec spec) {
  return switch (spec.id) {
    'O7' || 'O10' || 'P8' || 'P9' || 'P10' => _ActiveFrameMode.glowHaloOverlay,
    'O12' || 'P13' => _ActiveFrameMode.risingBottleReplacement,
    'P1' || 'P12' => _ActiveFrameMode.groundedReplacement,
    'P5' => _ActiveFrameMode.wideCenterReplacement,
    'O17' => _ActiveFrameMode.threeStateCandle,
    _ => _ActiveFrameMode.none,
  };
}

/// Transformação física calculada para o frame atual de um prop PNG real.
@immutable
final class _PropPose {
  final double dx;
  final double dy;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final double activeFrameOpacity;
  final double secondaryFrameOpacity;
  final Alignment alignment;

  const _PropPose({
    this.dx = 0.0,
    this.dy = 0.0,
    this.rotation = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.activeFrameOpacity = 0.0,
    this.secondaryFrameOpacity = 0.0,
    this.alignment = Alignment.center,
  });

  bool get isIdentity =>
      dx == 0.0 &&
      dy == 0.0 &&
      rotation == 0.0 &&
      scaleX == 1.0 &&
      scaleY == 1.0;

  Matrix4 toMatrix4() {
    final m = Matrix4.identity();
    if (dx != 0.0 || dy != 0.0) {
      m.translateByDouble(dx, dy, 0.0, 1.0);
    }
    if (rotation != 0.0) {
      m.rotateZ(rotation);
    }
    if (scaleX != 1.0 || scaleY != 1.0) {
      m.scaleByDouble(scaleX, scaleY, 1.0, 1.0);
    }
    return m;
  }
}

/// Widget dedicado para um único prop PNG real (`O1..O17` ou `P1..P18`).
///
/// Pré-constrói as instâncias de [Image.asset] uma única vez e só reconstrói o
/// `Transform` / `Opacity` deste prop enquanto seu [_PropAnimTrack] estiver ativo.
class _AnimatedArenaPropWidget extends StatefulWidget {
  final _PropAnimTrack track;

  const _AnimatedArenaPropWidget({
    super.key,
    required this.track,
  });

  @override
  State<_AnimatedArenaPropWidget> createState() =>
      _AnimatedArenaPropWidgetState();
}

class _AnimatedArenaPropWidgetState extends State<_AnimatedArenaPropWidget> {
  late final _ActiveFrameMode _frameMode;
  late final double _left;
  late final double _top;
  late final double _width;
  late final double _height;
  late final Widget _baseImage;
  Widget? _activeImage;
  Widget? _secondaryImage;

  @override
  void initState() {
    super.initState();
    final spec = widget.track.spec;
    _frameMode = _activeFrameModeFor(spec);

    _left = spec.normalizedRect.left * FieldArenaVfxLayer.arenaCanvasWidth;
    _top = spec.normalizedRect.top * FieldArenaVfxLayer.arenaCanvasHeight;
    _width = spec.normalizedRect.width * FieldArenaVfxLayer.arenaCanvasWidth;
    _height = spec.normalizedRect.height * FieldArenaVfxLayer.arenaCanvasHeight;

    final baseCacheW = _width.round().clamp(48, 320);
    _baseImage = _buildPropImage(
      spec.propAssetPath,
      cacheWidth: baseCacheW,
      fit: BoxFit.fill,
    );

    if (spec.activeAssetPath != null) {
      final activeFit = switch (_frameMode) {
        _ActiveFrameMode.glowHaloOverlay => BoxFit.fill,
        _ => BoxFit.contain,
      };
      final activeAlign = switch (_frameMode) {
        _ActiveFrameMode.risingBottleReplacement ||
        _ActiveFrameMode.groundedReplacement ||
        _ActiveFrameMode.threeStateCandle =>
          Alignment.bottomCenter,
        _ => Alignment.center,
      };
      _activeImage = _buildPropImage(
        spec.activeAssetPath!,
        cacheWidth: (baseCacheW + 48).clamp(64, 360),
        fit: activeFit,
        alignment: activeAlign,
      );
    }

    if (spec.secondaryAssetPath != null &&
        _frameMode == _ActiveFrameMode.threeStateCandle) {
      _secondaryImage = _buildPropImage(
        spec.secondaryAssetPath!,
        cacheWidth: (baseCacheW + 32).clamp(64, 320),
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
      );
    }
  }

  Widget _buildPropImage(
    String assetPath, {
    required int cacheWidth,
    required BoxFit fit,
    Alignment alignment = Alignment.center,
  }) {
    return Image.asset(
      assetPath,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _left,
      top: _top,
      width: _width,
      height: _height,
      child: RepaintBoundary(
        child: ListenableBuilder(
          listenable: widget.track,
          builder: (context, _) {
            final pose = _computePose(widget.track);
            final content = _buildLayeredContent(pose);
            if (pose.isIdentity) {
              return content;
            }
            return Transform(
              alignment: pose.alignment,
              transform: pose.toMatrix4(),
              child: content,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLayeredContent(_PropPose pose) {
    switch (_frameMode) {
      case _ActiveFrameMode.none:
        return SizedBox.expand(child: _baseImage);

      case _ActiveFrameMode.glowHaloOverlay:
        final activeOp = pose.activeFrameOpacity.clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: _baseImage),
            if (_activeImage != null)
              Positioned(
                left: -18.0,
                top: -18.0,
                right: -18.0,
                bottom: -18.0,
                child: Opacity(
                  opacity: activeOp,
                  child: _activeImage!,
                ),
              ),
          ],
        );

      case _ActiveFrameMode.risingBottleReplacement:
        final activeOp = pose.activeFrameOpacity.clamp(0.0, 1.0);
        final baseOp = (1.0 - activeOp * 0.92).clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: baseOp,
                child: _baseImage,
              ),
            ),
            if (_activeImage != null)
              Positioned(
                left: -8.0,
                right: -8.0,
                top: -46.0,
                bottom: 0.0,
                child: Opacity(
                  opacity: activeOp,
                  child: _activeImage!,
                ),
              ),
          ],
        );

      case _ActiveFrameMode.groundedReplacement:
        final activeOp = pose.activeFrameOpacity.clamp(0.0, 1.0);
        final baseOp = (1.0 - activeOp).clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: baseOp,
                child: _baseImage,
              ),
            ),
            if (_activeImage != null)
              Positioned(
                left: -6.0,
                right: -6.0,
                top: -12.0,
                bottom: 0.0,
                child: Opacity(
                  opacity: activeOp,
                  child: _activeImage!,
                ),
              ),
          ],
        );

      case _ActiveFrameMode.wideCenterReplacement:
        final activeOp = pose.activeFrameOpacity.clamp(0.0, 1.0);
        final baseOp = (1.0 - activeOp).clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: baseOp,
                child: _baseImage,
              ),
            ),
            if (_activeImage != null)
              Positioned(
                left: -14.0,
                right: -14.0,
                top: -4.0,
                bottom: -4.0,
                child: Opacity(
                  opacity: activeOp,
                  child: _activeImage!,
                ),
              ),
          ],
        );

      case _ActiveFrameMode.threeStateCandle:
        final flaredOp = pose.activeFrameOpacity.clamp(0.0, 1.0);
        final extOp = pose.secondaryFrameOpacity.clamp(0.0, 1.0);
        final baseOp = (1.0 - math.max(flaredOp, extOp)).clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: baseOp,
                child: _baseImage,
              ),
            ),
            if (_activeImage != null)
              Positioned(
                left: -4.0,
                right: -4.0,
                top: -10.0,
                bottom: 0.0,
                child: Opacity(
                  opacity: flaredOp,
                  child: _activeImage!,
                ),
              ),
            if (_secondaryImage != null)
              Positioned(
                left: -4.0,
                right: -4.0,
                top: -4.0,
                bottom: 0.0,
                child: Opacity(
                  opacity: extOp,
                  child: _secondaryImage!,
                ),
              ),
          ],
        );
    }
  }
}

/// Selo de cera real (`p17_stamp_mark.png`) carimbado no pergaminho à esquerda de `P17`.
class _WaxStampMarkProp extends StatefulWidget {
  final _PropAnimTrack track;

  const _WaxStampMarkProp({required this.track});

  @override
  State<_WaxStampMarkProp> createState() => _WaxStampMarkPropState();
}

class _WaxStampMarkPropState extends State<_WaxStampMarkProp> {
  late final Widget _stampImage;

  @override
  void initState() {
    super.initState();
    _stampImage = Image.asset(
      widget.track.spec.secondaryAssetPath!,
      fit: BoxFit.contain,
      cacheWidth: 128,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p17Left =
        widget.track.spec.normalizedRect.left * FieldArenaVfxLayer.arenaCanvasWidth;
    final p17Top =
        widget.track.spec.normalizedRect.top * FieldArenaVfxLayer.arenaCanvasHeight;

    // Imprime à esquerda do carimbo P17, sobre o pergaminho livre acima de P16.
    const markSize = 70.0;
    final markLeft = p17Left - markSize - 6.0;
    final markTop = p17Top + 14.0;

    return Positioned(
      left: markLeft,
      top: markTop,
      width: markSize,
      height: markSize,
      child: RepaintBoundary(
        child: ListenableBuilder(
          listenable: widget.track,
          builder: (context, child) {
            final track = widget.track;
            // O selo só aparece no instante exato em que o carimbo bate no papel.
            const impactTime = 0.34;
            if (!track.active || track.elapsed < impactTime) {
              return Opacity(opacity: 0.0, child: child);
            }

            final age = track.elapsed - impactTime;
            final remain = (track.visualDuration - track.elapsed).clamp(0.0, 9.0);
            final fadeIn = (age / 0.08).clamp(0.0, 1.0);
            final fadeOut = (remain / 0.45).clamp(0.0, 1.0);
            final opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

            final popT = (age / 0.18).clamp(0.0, 1.0);
            final scale = track.reduceMotion
                ? 1.0
                : 1.0 + 0.16 * (1.0 - Curves.easeOutBack.transform(popT));

            return Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            );
          },
          child: _stampImage,
        ),
      ),
    );
  }
}

/// Calcula a pose física e a opacidade dos frames PNG reais para cada um dos 35 props.
_PropPose _computePose(_PropAnimTrack track) {
  final id = track.spec.id;

  // Vela O17 tem 3 estados persistentes reais (acesa / chama alta / apagada fumegante).
  if (id == 'O17') {
    return _computeCandlePose(track);
  }

  // Ampulhetas (O6 / P14) e Engrenagens (O8) mantêm o ângulo acumulado em repouso.
  if (!track.active) {
    if ((id == 'O6' || id == 'P14' || id == 'O8') &&
        track.flipEndAngle != 0.0) {
      return _PropPose(rotation: track.flipEndAngle);
    }
    return const _PropPose();
  }

  final dur = track.duration <= 0.0 ? 0.7 : track.duration;
  final t = (track.elapsed / dur).clamp(0.0, 1.0);
  final amp = track.reduceMotion ? 0.25 : 1.0;
  final comboBoost = track.fromCombo ? 1.18 : 1.0;
  final motion = amp * comboBoost;

  // Envelopes suaves reutilizáveis.
  final sinPi = math.sin(t * math.pi);
  final damp = 1.0 - t;
  final crossfade = _trapezoidEnvelope(t, riseEnd: 0.18, fallStart: 0.74);

  switch (id) {
    // -------------------------------------------------------------------------
    // OBSERVATÓRIO (O1..O17)
    // -------------------------------------------------------------------------
    case 'O1': // Astrolábio: gira 360° (easeOutBack) + leve escala
      final spin = Curves.easeOutBack.transform(t) * math.pi * 2.0 * amp;
      final scale = 1.0 + 0.10 * sinPi * motion;
      return _PropPose(
        rotation: spin,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O2': // Pergaminho Estelar: estica suavemente (scaleX 1.07) + balanço
    case 'P4': // Pergaminho Lacrado
      final sx = 1.0 + 0.07 * sinPi * motion;
      final sy = 1.0 + 0.02 * sinPi * motion;
      final sway = math.sin(t * math.pi * 3.0) * 0.055 * damp * motion;
      return _PropPose(
        rotation: sway,
        scaleX: sx,
        scaleY: sy,
      );

    case 'O3': // Tinteiro: wobble elástico (±10°) + pulinho (-8px)
      final rot = math.sin(t * math.pi * 5.0) * 0.175 * damp * motion;
      final dy = -8.0 * sinPi * motion;
      final scale = 1.0 + 0.06 * sinPi * motion;
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O4': // Pena de Escrever: ergue -12px, inclina -16° e faz figura-8
    case 'P6': // Pena de Campo
      final liftEnv = _trapezoidEnvelope(t, riseEnd: 0.16, fallStart: 0.80);
      final dx = math.sin(t * math.pi * 4.0) * 10.0 * liftEnv * motion;
      final dy = (-12.0 + math.sin(t * math.pi * 8.0) * 4.0) * liftEnv * motion;
      final rot =
          (-0.28 + math.sin(t * math.pi * 4.0) * 0.09) * liftEnv * motion;
      final scale = 1.0 + 0.06 * liftEnv * motion;
      return _PropPose(
        dx: dx,
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
        alignment: Alignment.bottomLeft,
      );

    case 'O5': // Lupa: aproxima/aumenta 1.18× com leve inclinação (easeOutQuart)
      final zoomEnv = t < 0.45
          ? Curves.easeOutQuart.transform(t / 0.45)
          : (1.0 - Curves.easeInOut.transform((t - 0.45) / 0.55));
      final scale = 1.0 + 0.18 * zoomEnv * motion;
      final rot = -0.12 * zoomEnv * motion;
      final dy = -6.0 * zoomEnv * motion;
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O6': // Ampulheta Dourada: ergue -14px e executa giro completo de 180°
    case 'P14': // Ampulheta de Madeira
      final eased = Curves.easeInOutBack.transform(t);
      final angle = track.reduceMotion
          ? track.flipEndAngle
          : track.flipStartAngle +
              (track.flipEndAngle - track.flipStartAngle) * eased;
      final dy = -14.0 * sinPi * motion;
      final scale = 1.0 + 0.08 * sinPi * motion;
      return _PropPose(
        dy: dy,
        rotation: angle,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O7': // Grimório: crossfade o7.png ↔ o7_open.png + elevação (-8px) + pulso 1.08×
      final openOp = _trapezoidEnvelope(t, riseEnd: 0.18, fallStart: 0.72);
      final dy = -8.0 * sinPi * motion;
      final scale = 1.0 + 0.08 * sinPi * motion;
      final rot = math.sin(t * math.pi * 2.0) * 0.045 * motion;
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: openOp,
      );

    case 'O8': // Engrenagens: gira +180° (easeOutBack)
      final eased = Curves.easeOutBack.transform(t);
      final angle = track.reduceMotion
          ? track.flipEndAngle
          : track.flipStartAngle +
              (track.flipEndAngle - track.flipStartAngle) * eased;
      final scale = 1.0 + 0.07 * sinPi * motion;
      return _PropPose(
        rotation: angle,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O9': // Moedas: salta -30px fazendo 2 giros cara/coroa + bounce na queda
    case 'P3': // Moedas do Baú
      double dy;
      double sx;
      if (t < 0.76) {
        final airT = t / 0.76;
        dy = -30.0 * math.sin(airT * math.pi) * motion;
        final rawFlip = math.cos(airT * math.pi * 4.0);
        sx = track.reduceMotion
            ? 1.0
            : (rawFlip.abs() < 0.08 ? (rawFlip >= 0 ? 0.08 : -0.08) : rawFlip);
      } else {
        final bounceT = (t - 0.76) / 0.24;
        dy = -7.0 * math.sin(bounceT * math.pi) * motion;
        sx = 1.0;
      }
      final sy = 1.0 + 0.06 * sinPi * motion;
      return _PropPose(
        dy: dy,
        scaleX: sx,
        scaleY: sy,
      );

    case 'O10': // Lanterna: crossfade o10.png ↔ o10_glow.png + pulso quente 1.06×
      final flicker = 0.85 + 0.15 * math.sin(t * math.pi * 6.0);
      final scale = 1.0 + 0.06 * sinPi * motion;
      final sway = math.sin(t * math.pi * 3.0) * 0.04 * damp * motion;
      return _PropPose(
        rotation: sway,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: (crossfade * flicker).clamp(0.0, 1.0),
      );

    case 'O11': // Cristais Arcanos: pulso harmônico (1.12×)
      final pulse = math.sin(t * math.pi * 2.0).abs() * (1.0 - 0.25 * t);
      final scale = 1.0 + 0.12 * pulse * motion;
      final dy = -5.0 * sinPi * motion;
      return _PropPose(
        dy: dy,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O12': // Elixir Cósmico: crossfade o12.png ↔ o12_glow.png + pulinho elástico
      final hop = -10.0 * math.sin(t * math.pi) * motion;
      final wobble = math.sin(t * math.pi * 7.0) * 0.075 * damp * motion;
      final scale = 1.0 + 0.07 * sinPi * motion;
      return _PropPose(
        dy: hop,
        rotation: wobble,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: _trapezoidEnvelope(t, riseEnd: 0.14, fallStart: 0.76),
      );

    case 'O13': // Sininho: squash vertical (0.84) → rebote elástico balançando (±14°)
      double sx = 1.0;
      double sy = 1.0;
      double rot = 0.0;
      double dy = 0.0;
      if (t < 0.20) {
        final sq = math.sin((t / 0.20) * math.pi * 0.5);
        sy = 1.0 - 0.16 * sq * motion;
        sx = 1.0 + 0.12 * sq * motion;
      } else {
        final rebT = (t - 0.20) / 0.80;
        final env = 1.0 - rebT;
        rot = math.sin(rebT * math.pi * 6.0) * 0.244 * env * motion;
        dy = -7.0 * math.sin(rebT * math.pi) * motion;
        sy = 1.0 + 0.08 * math.sin(rebT * math.pi * 2.0) * env * motion;
        sx = 1.0 - 0.05 * math.sin(rebT * math.pi * 2.0) * env * motion;
      }
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: sx,
        scaleY: sy,
        alignment: Alignment.topCenter,
      );

    case 'O14': // Carta Lacrada: levita -12px com inclinação suave
      final dy = -12.0 * sinPi * motion;
      final rot = math.sin(t * math.pi * 2.0) * 0.075 * motion;
      final scale = 1.0 + 0.07 * sinPi * motion;
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O15': // Estrelas de Latão: pulso cintilante (1.24×) + giro 45°
      final scale = 1.0 + 0.24 * sinPi * motion;
      final rot = (math.pi * 0.25) * sinPi * motion;
      return _PropPose(
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
      );

    case 'O16': // Bússola de Bolso: giro magnético 540° (elasticOut)
      final spin = Curves.elasticOut.transform(t) * math.pi * 3.0 * amp;
      final scale = 1.0 + 0.09 * sinPi * motion;
      return _PropPose(
        rotation: spin,
        scaleX: scale,
        scaleY: scale,
      );

    // -------------------------------------------------------------------------
    // PERGAMINHO (P1..P18)
    // -------------------------------------------------------------------------
    case 'P1': // Baú Real: crossfade p1.png ↔ p1_open.png + bounce (-12px, scale 1.12×)
      final openOp = _trapezoidEnvelope(t, riseEnd: 0.14, fallStart: 0.74);
      final hopEnv = Curves.easeOutBack.transform((t / 0.45).clamp(0.0, 1.0));
      final settle = t < 0.45 ? hopEnv : (1.0 - (t - 0.45) / 0.55);
      final dy = -12.0 * settle.clamp(0.0, 1.2) * motion;
      final scale = 1.0 + 0.12 * sinPi * motion;
      return _PropPose(
        dy: dy,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: openOp,
        alignment: Alignment.bottomCenter,
      );

    case 'P2': // Samambaias: balanço orgânico de brisa (±10°, elasticOut)
    case 'P16': // Hera Rasteira
      final sway = math.sin(t * math.pi * 4.5) * 0.175 * damp * motion;
      final sx = 1.0 + 0.05 * sinPi * motion;
      return _PropPose(
        rotation: sway,
        scaleX: sx,
        scaleY: 1.0,
        alignment: id == 'P2' ? Alignment.centerLeft : Alignment.bottomCenter,
      );

    case 'P5': // Diário: crossfade p5.png ↔ p5_open.png + inclinação de folheio
      final openOp = _trapezoidEnvelope(t, riseEnd: 0.16, fallStart: 0.74);
      final tilt = math.sin(t * math.pi * 3.0) * 0.10 * damp * motion;
      final dy = -7.0 * sinPi * motion;
      final scale = 1.0 + 0.08 * sinPi * motion;
      return _PropPose(
        dy: dy,
        rotation: tilt,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: openOp,
      );

    case 'P7': // Florzinhas Vermelhas
    case 'P11': // Trevos & Bolota
    case 'P15': // Folhas Secas & Moedas
      double dy;
      if (t < 0.70) {
        dy = -16.0 * math.sin((t / 0.70) * math.pi) * motion;
      } else {
        dy = -5.0 * math.sin(((t - 0.70) / 0.30) * math.pi) * motion;
      }
      final rot = math.sin(t * math.pi * 3.0) * 0.22 * damp * motion;
      final scale = 1.0 + 0.12 * sinPi * motion;
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
      );

    case 'P8': // Pedras Rúnicas: permanecem acesas por 3.5s aguardando a Tríade Rúnica
    case 'P9':
    case 'P10':
      final totalT = (track.elapsed / track.visualDuration).clamp(0.0, 1.0);
      final remain = (track.visualDuration - track.elapsed).clamp(0.0, 9.0);
      final fadeIn = (track.elapsed / 0.12).clamp(0.0, 1.0);
      final fadeOut = (remain / 0.45).clamp(0.0, 1.0);
      final pulse = 0.88 + 0.12 * math.sin(track.elapsed * math.pi * 3.0);
      final litOp = (fadeIn * fadeOut * pulse).clamp(0.0, 1.0);

      // Pulinho inicial no toque / combo
      final popT = (track.elapsed / 0.55).clamp(0.0, 1.0);
      final popSin = math.sin(popT * math.pi);
      final dy = -7.0 * popSin * motion;
      final scale =
          1.0 + (0.14 * popSin + 0.04 * (1.0 - totalT)) * motion;
      return _PropPose(
        dy: dy,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: litOp,
      );

    case 'P12': // Fogueira: crossfade p12.png ↔ p12_flared.png + pulso intenso de chamas
      final flameFlicker = 0.86 + 0.14 * math.sin(t * math.pi * 8.0);
      final scaleX = 1.0 + 0.07 * sinPi * motion;
      final scaleY = 1.0 + (0.11 * sinPi + 0.04 * math.sin(t * math.pi * 7.0).abs() * damp) * motion;
      return _PropPose(
        scaleX: scaleX,
        scaleY: scaleY,
        activeFrameOpacity: (crossfade * flameFlicker).clamp(0.0, 1.0),
        alignment: Alignment.bottomCenter,
      );

    case 'P13': // Poção Verde-Sálvia: crossfade p13.png ↔ p13_glow.png + tremor borbulhante
      final dx = math.sin(t * math.pi * 14.0) * 3.5 * damp * motion;
      final rot = math.sin(t * math.pi * 10.0) * 0.09 * damp * motion;
      final scale = 1.0 + 0.08 * sinPi * motion;
      return _PropPose(
        dx: dx,
        rotation: rot,
        scaleX: scale,
        scaleY: scale,
        activeFrameOpacity: _trapezoidEnvelope(t, riseEnd: 0.14, fallStart: 0.76),
        alignment: Alignment.bottomCenter,
      );

    case 'P17': // Carimbo Real: ergue (-18px, +14°), bate seco no papel e retorna
      if (track.elapsed >= dur) {
        return const _PropPose();
      }
      double dy = 0.0;
      double rot = 0.0;
      double sx = 1.0;
      double sy = 1.0;
      if (t < 0.34) {
        // Ergue preparando a carimbada
        final u = Curves.easeOutCubic.transform(t / 0.34);
        dy = -18.0 * u * motion;
        rot = 0.244 * u * motion; // +14°
        sx = 1.0 + 0.08 * u * motion;
        sy = 1.0 + 0.08 * u * motion;
      } else if (t < 0.50) {
        // Batida seca descendo no pergaminho
        final u = Curves.easeInQuart.transform((t - 0.34) / 0.16);
        dy = (-18.0 + 22.0 * u) * motion;
        rot = 0.244 * (1.0 - u) * motion;
        sx = 1.0 + (0.08 + 0.04 * u) * motion;
        sy = 1.0 + (0.08 - 0.18 * u) * motion;
      } else {
        // Rebote voltando ao repouso
        final u = Curves.easeOutBack.transform((t - 0.50) / 0.50);
        dy = 4.0 * (1.0 - u) * motion;
        sx = 1.0 + 0.12 * (1.0 - u) * motion;
        sy = 1.0 - 0.10 * (1.0 - u) * motion;
      }
      return _PropPose(
        dy: dy,
        rotation: rot,
        scaleX: sx,
        scaleY: sy,
        alignment: Alignment.bottomCenter,
      );

    case 'P18': // Trio de Cogumelos: squash-and-stretch elástico
      double sx = 1.0;
      double sy = 1.0;
      double dy = 0.0;
      if (t < 0.22) {
        final u = math.sin((t / 0.22) * math.pi * 0.5);
        sx = 1.0 + 0.18 * u * motion;
        sy = 1.0 - 0.18 * u * motion;
      } else if (t < 0.52) {
        final u = (t - 0.22) / 0.30;
        final peak = math.sin(u * math.pi);
        sx = 1.0 - 0.10 * peak * motion;
        sy = 1.0 + 0.16 * peak * motion;
        dy = -9.0 * peak * motion;
      } else {
        final u = (t - 0.52) / 0.48;
        final wave = math.sin(u * math.pi * 2.5) * (1.0 - u);
        sx = 1.0 + 0.09 * wave * motion;
        sy = 1.0 - 0.09 * wave * motion;
      }
      return _PropPose(
        dy: dy,
        scaleX: sx,
        scaleY: sy,
        alignment: Alignment.bottomCenter,
      );

    default:
      final scale = 1.0 + 0.08 * sinPi * motion;
      return _PropPose(scaleX: scale, scaleY: scale);
  }
}

/// Pose dedicada para a Vela `O17` com 3 estados PNG reais persistentes.
_PropPose _computeCandlePose(_PropAnimTrack track) {
  final amp = track.reduceMotion ? 0.25 : 1.0;
  final state = track.candleState;
  final double flaredOp = state == CandleState.flared ? 1.0 : 0.0;
  final double extOp = state == CandleState.extinguished ? 1.0 : 0.0;

  if (!track.active) {
    return _PropPose(
      activeFrameOpacity: flaredOp,
      secondaryFrameOpacity: extOp,
      alignment: Alignment.bottomCenter,
    );
  }

  final dur = track.visualDuration <= 0.0 ? 0.7 : track.visualDuration;
  final t = (track.elapsed / dur).clamp(0.0, 1.0);
  final sinPi = math.sin(t * math.pi);
  final damp = 1.0 - t;

  switch (state) {
    case CandleState.flared:
      // Pulso vivo de chama alta em o17_flared.png
      final flamePulse = math.sin(t * math.pi * 8.0) * 0.04 * damp;
      final sx = 1.0 + (0.05 * sinPi + flamePulse) * amp;
      final sy = 1.0 + (0.09 * sinPi + flamePulse.abs()) * amp;
      return _PropPose(
        scaleX: sx,
        scaleY: sy,
        activeFrameOpacity: 1.0,
        alignment: Alignment.bottomCenter,
      );

    case CandleState.extinguished:
      // Recuo do sopro apagando a chama + leve tremor da fumaça em o17_extinguished.png
      final puff = math.sin(t * math.pi * 2.0) * damp;
      final sx = 1.0 + 0.05 * puff * amp;
      final sy = 1.0 - 0.06 * puff * amp;
      final rot = math.sin(t * math.pi * 3.0) * 0.03 * damp * amp;
      return _PropPose(
        rotation: rot,
        scaleX: sx,
        scaleY: sy,
        secondaryFrameOpacity: 1.0,
        alignment: Alignment.bottomCenter,
      );

    case CandleState.lit:
      // Reacende a vela com pop caloroso voltando para o17.png
      final scale = 1.0 + 0.09 * sinPi * amp;
      return _PropPose(
        scaleX: scale,
        scaleY: scale,
        alignment: Alignment.bottomCenter,
      );
  }
}

/// Envelope trapezoidal suave (`0 -> 1 -> 1 -> 0`) para crossfade de frames PNG.
double _trapezoidEnvelope(
  double t, {
  required double riseEnd,
  required double fallStart,
}) {
  if (t <= 0.0 || t >= 1.0) return 0.0;
  if (t < riseEnd) {
    return Curves.easeOut.transform((t / riseEnd).clamp(0.0, 1.0));
  }
  if (t > fallStart) {
    return 1.0 -
        Curves.easeIn.transform(((t - fallStart) / (1.0 - fallStart)).clamp(0.0, 1.0));
  }
  return 1.0;
}
