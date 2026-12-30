import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/performance/image_cache_policy.dart';
import 'package:magic_king/screens/field/models/arena_hotspot_models.dart';

/// Camada 1 (Base da Arena): renderiza o fundo limpo pintado da arena (`*_clean.jpg`,
/// sem objetos chumbados) edge-to-edge com `BoxFit.cover`, decodificação via
/// [IImageCachePolicy.resizedAssetProvider] e rotação `-90°` automática em modo
/// Portrait alinhada matematicamente aos 35 props PNG reais e suas hitboxes.
class FieldArenaBackground extends StatelessWidget {
  /// Proporção nativa das artes de arena (`1344×756` = 16:9).
  static const double _arenaSourceAspectRatio = 1344.0 / 756.0;
  static const double _fallbackLogicalWidth = 915.0;

  final ArenaTheme theme;
  final bool isPortrait;
  final IImageCachePolicy? imageCachePolicy;

  const FieldArenaBackground({
    super.key,
    required this.theme,
    required this.isPortrait,
    this.imageCachePolicy,
  });

  @override
  Widget build(BuildContext context) {
    final policy = imageCachePolicy ?? AppServices.instance.imageCachePolicy;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewport = constraints.biggest;
          final double targetLogicalWidth;
          if (!viewport.isEmpty && viewport.isFinite) {
            targetLogicalWidth = isPortrait
                ? math.max(
                    viewport.height,
                    viewport.width * _arenaSourceAspectRatio,
                  )
                : math.max(
                    viewport.width,
                    viewport.height * _arenaSourceAspectRatio,
                  );
          } else {
            targetLogicalWidth = _fallbackLogicalWidth;
          }

          final provider = policy.resizedAssetProvider(
            theme.assetPath,
            logicalWidth: targetLogicalWidth,
            devicePixelRatio: dpr,
          );

          final image = Image(
            image: provider,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => _ArenaFallbackBackdrop(theme: theme),
          );

          return DecoratedBox(
            decoration: BoxDecoration(
              color: theme == ArenaTheme.observatory
                  ? const Color(0xFF0E132B)
                  : const Color(0xFF2B2016),
            ),
            child: isPortrait
                ? RotatedBox(
                    quarterTurns: 3,
                    child: image,
                  )
                : image,
          );
        },
      ),
    );
  }
}

class _ArenaFallbackBackdrop extends StatelessWidget {
  final ArenaTheme theme;

  const _ArenaFallbackBackdrop({required this.theme});

  @override
  Widget build(BuildContext context) {
    final colors = theme == ArenaTheme.observatory
        ? const [Color(0xFF10183A), Color(0xFF172652), Color(0xFF0C1024)]
        : const [Color(0xFF3E2E1E), Color(0xFF5A452F), Color(0xFF2A1F14)];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }
}
