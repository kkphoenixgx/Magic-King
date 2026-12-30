import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Descritor imutável de um sprite overlay ou mini-spritesheet de VFX de arena.
@immutable
class ArenaVfxSpriteDescriptor {
  final String assetKey;
  final String assetPath;
  final int frameCount;
  final Offset pivot;

  const ArenaVfxSpriteDescriptor({
    required this.assetKey,
    required this.assetPath,
    required this.frameCount,
    required this.pivot,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArenaVfxSpriteDescriptor &&
        other.assetKey == assetKey &&
        other.assetPath == assetPath &&
        other.frameCount == frameCount &&
        other.pivot == pivot;
  }

  @override
  int get hashCode => Object.hash(assetKey, assetPath, frameCount, pivot);

  @override
  String toString() =>
      'ArenaVfxSpriteDescriptor(key: $assetKey, frames: $frameCount, '
      'path: $assetPath)';
}

/// Contrato explícito do resolvedor de assets opcionais em `assets/images/arena_vfx/`.
abstract interface class IArenaVfxAssetResolver {
  /// Retorna o descritor registrado para [assetKey], ou `null` se desconhecido.
  ArenaVfxSpriteDescriptor? descriptorFor(String assetKey);

  /// Indica se o arquivo PNG de [assetKey] foi encontrado no `AssetManifest`.
  bool isAssetAvailable(String assetKey);

  /// Inspeciona o `AssetManifest` uma única vez sem lançar exceções caso
  /// a pasta `assets/images/arena_vfx/` ainda não exista no pacote.
  Future<void> probeAvailableAssets();
}

/// Implementação padrão de [IArenaVfxAssetResolver] contendo o manifesto oficial
/// de overlays leves (Tier 2) e mini-spritesheets (Tier 3) das duas arenas.
class ArenaVfxAssetResolver implements IArenaVfxAssetResolver {
  static const String _basePath = 'assets/images/arena_vfx/';

  /// Catálogo oficial dos sprites opcionais definidos no plano de VFX das arenas.
  static const Map<String, ArenaVfxSpriteDescriptor> _descriptors = {
    'o1_astrolabe_rings': ArenaVfxSpriteDescriptor(
      assetKey: 'o1_astrolabe_rings',
      assetPath: '${_basePath}o1_astrolabe_rings.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'quill_feather_overlay': ArenaVfxSpriteDescriptor(
      assetKey: 'quill_feather_overlay',
      assetPath: '${_basePath}quill_feather_overlay.png',
      frameCount: 1,
      pivot: Offset(0.12, 0.88),
    ),
    'hourglass_gold_overlay': ArenaVfxSpriteDescriptor(
      assetKey: 'hourglass_gold_overlay',
      assetPath: '${_basePath}hourglass_gold_overlay.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'hourglass_wood_overlay': ArenaVfxSpriteDescriptor(
      assetKey: 'hourglass_wood_overlay',
      assetPath: '${_basePath}hourglass_wood_overlay.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'o8_brass_gears': ArenaVfxSpriteDescriptor(
      assetKey: 'o8_brass_gears',
      assetPath: '${_basePath}o8_brass_gears.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'gold_coin_spin': ArenaVfxSpriteDescriptor(
      assetKey: 'gold_coin_spin',
      assetPath: '${_basePath}gold_coin_spin.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'o16_compass_needle': ArenaVfxSpriteDescriptor(
      assetKey: 'o16_compass_needle',
      assetPath: '${_basePath}o16_compass_needle.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'p17_wax_stamp_mark': ArenaVfxSpriteDescriptor(
      assetKey: 'p17_wax_stamp_mark',
      assetPath: '${_basePath}p17_wax_stamp_mark.png',
      frameCount: 1,
      pivot: Offset(0.50, 0.50),
    ),
    'o7_grimoire_sheet_3f': ArenaVfxSpriteDescriptor(
      assetKey: 'o7_grimoire_sheet_3f',
      assetPath: '${_basePath}o7_grimoire_sheet_3f.png',
      frameCount: 3,
      pivot: Offset(0.50, 0.50),
    ),
    'p1_chest_sheet_3f': ArenaVfxSpriteDescriptor(
      assetKey: 'p1_chest_sheet_3f',
      assetPath: '${_basePath}p1_chest_sheet_3f.png',
      frameCount: 3,
      pivot: Offset(0.50, 0.50),
    ),
    'p5_journal_sheet_2f': ArenaVfxSpriteDescriptor(
      assetKey: 'p5_journal_sheet_2f',
      assetPath: '${_basePath}p5_journal_sheet_2f.png',
      frameCount: 2,
      pivot: Offset(0.50, 0.50),
    ),
  };

  final AssetBundle _bundle;
  final Future<Iterable<String>> Function()? _manifestLoader;
  final Set<String> _availableKeys = <String>{};

  Future<void>? _probeFuture;
  bool _hasProbed = false;

  ArenaVfxAssetResolver({
    AssetBundle? bundle,
    this._manifestLoader,
  }) : _bundle = bundle ?? rootBundle;

  @override
  ArenaVfxSpriteDescriptor? descriptorFor(String assetKey) =>
      _descriptors[assetKey];

  @override
  bool isAssetAvailable(String assetKey) => _availableKeys.contains(assetKey);

  @override
  Future<void> probeAvailableAssets() {
    if (_hasProbed) {
      return Future<void>.value();
    }
    return _probeFuture ??= _runProbe();
  }

  Future<void> _runProbe() async {
    try {
      final Iterable<String> listedAssets;
      if (_manifestLoader != null) {
        listedAssets = await _manifestLoader();
      } else {
        final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
        listedAssets = manifest.listAssets();
      }

      final assetSet = listedAssets.toSet();
      _availableKeys.clear();
      for (final entry in _descriptors.entries) {
        if (assetSet.contains(entry.value.assetPath)) {
          _availableKeys.add(entry.key);
        }
      }
    } catch (_) {
      // Fallback silencioso: mantém renderização 100% procedural se o manifesto
      // ainda não incluir `assets/images/arena_vfx/` ou indisponível em testes.
      _availableKeys.clear();
    } finally {
      _hasProbed = true;
    }
  }
}
