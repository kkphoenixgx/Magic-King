import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/field/services/field_service.dart';
import 'package:magic_king/widgets/mystic_eye_widget.dart';
import 'package:magic_king/widgets/mystic_pointer_scope.dart';

/// Partial dedicado de inicialização isolada exibido exclusivamente antes da
/// `FieldScreen` ficar pronta.
///
/// Mantém consumo mínimo de memória enquanto libera o lobby, carrega assets do
/// campo/deck e popula o cache dedicado do adversário.
class FieldLoadingPartial extends StatelessWidget {
  final IFieldService service;
  final VoidCallback? onRetry;
  final VoidCallback? onExit;

  const FieldLoadingPartial({
    super.key,
    required this.service,
    this.onRetry,
    this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final modeStyle = AppModeStyle.forMode(service.mode);
    final loadState = service.loadState;
    final activeStepIndex = _stepIndexForState(loadState);
    final isError = loadState is FieldLoadError;

    return MysticPointerScope(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0C071D),
              Color(0xFF170F35),
              Color(0xFF0A0618),
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Halo radial sutil na paleta do modo ativo.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.18),
                  radius: 0.72,
                  colors: [
                    modeStyle.accent.withValues(alpha: 0.22),
                    const Color(0xFF33E8B2).withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 740.w),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 14.r,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Cabeçalho do confronto + badge do modo.
                        _MatchupHeader(
                          mode: service.mode,
                          modeStyle: modeStyle,
                          opponentName: service.opponentName,
                          opponentDivision:
                              service.enemyManifest.opponentDivision,
                        ),
                        SizedBox(height: isError ? 8.r : 10.r),

                        // Olho místico interativo acompanhando o toque/ponteiro.
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 22.w,
                            vertical: isError ? 4.r : 6.r,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999.r),
                            border: Border.all(
                              color: const Color(0xFF33E8B2)
                                  .withValues(alpha: 0.26),
                              width: AppStroke.hairline,
                            ),
                            color: const Color(0xFF150E2D)
                                .withValues(alpha: 0.56),
                          ),
                          child: MysticEyeWidget(
                            width: isError ? 116.r : 146.r,
                            opacity: 0.96,
                          ),
                        ),
                        SizedBox(height: isError ? 8.r : 12.r),

                        // Checklist visual das 4 etapas de isolamento e cache.
                        Row(
                          children: [
                            Expanded(
                              child: _LoadingStepTile(
                                index: 1,
                                title: 'Lobby liberado',
                                status: _statusForStep(
                                  step: 0,
                                  activeStep: activeStepIndex,
                                  isError: isError,
                                ),
                                accent: modeStyle.iconAccent,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _LoadingStepTile(
                                index: 2,
                                title: 'Arena & Campo',
                                status: _statusForStep(
                                  step: 1,
                                  activeStep: activeStepIndex,
                                  isError: isError,
                                ),
                                accent: modeStyle.iconAccent,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _LoadingStepTile(
                                index: 3,
                                title: 'Seu Deck',
                                status: _statusForStep(
                                  step: 2,
                                  activeStep: activeStepIndex,
                                  isError: isError,
                                ),
                                accent: modeStyle.iconAccent,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _LoadingStepTile(
                                index: 4,
                                title:
                                    'Cache do Inimigo (${service.enemyCache.cachedAssetCount} assets)',
                                status: _statusForStep(
                                  step: 3,
                                  activeStep: activeStepIndex,
                                  isError: isError,
                                ),
                                accent: modeStyle.iconAccent,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isError ? 8.r : 12.r),

                        // Barra de progresso animada com brilho turquesa/dourado.
                        _LoadingProgressCard(
                          progress: service.progress,
                          statusMessage: service.statusMessage,
                          isError: isError,
                        ),
                        if (isError) ...[
                          SizedBox(height: 10.r),
                          _LoadingErrorActions(
                            onRetry: onRetry,
                            onExit: onExit,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static int _stepIndexForState(FieldLoadState state) {
    return switch (state) {
      FieldUnloadingLobby() => 0,
      FieldLoadingArena() => 1,
      FieldLoadingPlayerDeck() => 2,
      FieldLoadingEnemyAssets() => 3,
      FieldReady() => 4,
      FieldLoadError() => -1,
    };
  }

  static _StepStatus _statusForStep({
    required int step,
    required int activeStep,
    required bool isError,
  }) {
    if (isError) return _StepStatus.error;
    if (activeStep > step) return _StepStatus.done;
    if (activeStep == step) return _StepStatus.active;
    return _StepStatus.pending;
  }
}

enum _StepStatus { pending, active, done, error }

class _MatchupHeader extends StatelessWidget {
  final GameMode mode;
  final AppModeStyle modeStyle;
  final String opponentName;
  final String opponentDivision;

  const _MatchupHeader({
    required this.mode,
    required this.modeStyle,
    required this.opponentName,
    required this.opponentDivision,
  });

  @override
  Widget build(BuildContext context) {
    final modeLabel = switch (mode) {
      GameMode.classic => 'CLÁSSICO',
      GameMode.story => 'HISTÓRIA',
      GameMode.ranked => 'RANKED',
      GameMode.custom => 'CUSTOM',
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.r),
          decoration: BoxDecoration(
            color: modeStyle.ribbonFill,
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: modeStyle.ribbonBorder,
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.sparkles,
                size: 12.r,
                color: modeStyle.iconAccent,
              ),
              SizedBox(width: 5.w),
              Text(
                modeLabel,
                style: AppTypography.uiBold(
                  size: 11,
                  color: modeStyle.iconAccent,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Flexible(
          child: Text(
            'Você vs $opponentName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.sectionTitle(
              size: 21,
              color: const Color(0xFFFFF9EE),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.r),
          decoration: BoxDecoration(
            color: const Color(0xFF231747),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: AppStroke.hairline,
            ),
          ),
          child: Text(
            opponentDivision,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBody(
              size: 10.5,
              color: const Color(0xFFD7CAF5),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingStepTile extends StatelessWidget {
  final int index;
  final String title;
  final _StepStatus status;
  final Color accent;

  const _LoadingStepTile({
    required this.index,
    required this.title,
    required this.status,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (status) {
      _StepStatus.done => const Color(0xFF33E8B2).withValues(alpha: 0.72),
      _StepStatus.active => const Color(0xFFFFE169).withValues(alpha: 0.80),
      _StepStatus.error => const Color(0xFFFF6B81).withValues(alpha: 0.80),
      _StepStatus.pending => Colors.white.withValues(alpha: 0.16),
    };

    final bgColor = switch (status) {
      _StepStatus.done => const Color(0xFF143138).withValues(alpha: 0.78),
      _StepStatus.active => const Color(0xFF2A1C54).withValues(alpha: 0.92),
      _StepStatus.error => const Color(0xFF42152A).withValues(alpha: 0.85),
      _StepStatus.pending => const Color(0xFF1B1238).withValues(alpha: 0.72),
    };

    final iconData = switch (status) {
      _StepStatus.done => AppIcons.check,
      _StepStatus.active => AppIcons.loader,
      _StepStatus.error => AppIcons.alertTriangle,
      _StepStatus.pending => AppIcons.cycle,
    };

    final iconColor = switch (status) {
      _StepStatus.done => const Color(0xFF33E8B2),
      _StepStatus.active => const Color(0xFFFFE169),
      _StepStatus.error => const Color(0xFFFF6B81),
      _StepStatus.pending => accent.withValues(alpha: 0.55),
    };

    return Container(
      height: 64.r,
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.r),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: borderColor,
          width: status == _StepStatus.active
              ? AppStroke.bubble
              : AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22.r,
            height: 22.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.16),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.65),
                width: 1.2,
              ),
            ),
            child: Icon(
              iconData,
              size: 12.r,
              color: iconColor,
            ),
          ),
          SizedBox(width: 7.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ETAPA $index',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 8.5,
                    color: iconColor,
                  ).copyWith(height: 1.15),
                ),
                SizedBox(height: 2.r),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 10,
                    color: const Color(0xFFFFF9EE),
                  ).copyWith(height: 1.15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingProgressCard extends StatelessWidget {
  final double progress;
  final String statusMessage;
  final bool isError;

  const _LoadingProgressCard({
    required this.progress,
    required this.statusMessage,
    required this.isError,
  });

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final percentText = '${(clampedProgress * 100).round()}%';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.r),
      decoration: BoxDecoration(
        color: const Color(0xE61B123A),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: isError
              ? const Color(0xAAFF6B81)
              : const Color(0xFF33E8B2).withValues(alpha: 0.36),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  statusMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 12,
                    color: isError
                        ? const Color(0xFFFF9EAE)
                        : const Color(0xFFFFF9EE),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                percentText,
                style: AppTypography.stat(
                  size: 12.5,
                  color: const Color(0xFFFFE169),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.r),
          ClipRRect(
            borderRadius: BorderRadius.circular(999.r),
            child: Container(
              height: 11.r,
              width: double.infinity,
              color: const Color(0xFF0E0922),
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: clampedProgress),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) {
                  return FractionallySizedBox(
                    widthFactor: animatedValue.clamp(0.0, 1.0),
                    heightFactor: 1.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF33E8B2),
                            Color(0xFF54C2FF),
                            Color(0xFFFFE169),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF33E8B2)
                                .withValues(alpha: 0.55),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingErrorActions extends StatelessWidget {
  final VoidCallback? onRetry;
  final VoidCallback? onExit;

  const _LoadingErrorActions({
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ErrorActionButton(
          label: 'TENTAR NOVAMENTE',
          icon: AppIcons.rotateCw,
          backgroundColor: const Color(0xFF143C3D),
          borderColor: const Color(0xCC33E8B2),
          iconColor: const Color(0xFF66FFCC),
          onTap: onRetry,
        ),
        SizedBox(width: 12.w),
        _ErrorActionButton(
          label: 'VOLTAR AO LOBBY',
          icon: AppIcons.logOut,
          backgroundColor: const Color(0xFF4A1A34),
          borderColor: const Color(0xAAFF788B),
          iconColor: const Color(0xFFFF9EAE),
          onTap: onExit,
        ),
      ],
    );
  }
}

class _ErrorActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const _ErrorActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36.r,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: borderColor,
              width: AppStroke.bubble,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13.r, color: iconColor),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTypography.uiBold(
                  size: 11.5,
                  color: const Color(0xFFFFF9EE),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
