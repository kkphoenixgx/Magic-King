import 'dart:async';

import 'package:flutter/material.dart';
import 'package:magic_king/core/game_mode.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/field/models/arena_hotspot_models.dart';
import 'package:magic_king/screens/field/partials/field_arena_stage_partial.dart';
import 'package:magic_king/screens/field/partials/field_loading_partial.dart';
import 'package:magic_king/screens/field/services/arena_interaction_service.dart';
import 'package:magic_king/screens/field/services/arena_vfx_asset_resolver.dart';
import 'package:magic_king/screens/field/services/field_battle_service.dart';
import 'package:magic_king/screens/field/services/field_card_scale_calculator.dart';
import 'package:magic_king/screens/field/services/field_orientation_controller.dart';
import 'package:magic_king/screens/field/services/field_service.dart';
import 'package:magic_king/screens/home/home_screen.dart';
import 'package:magic_king/screens/postMatch/post_match_screen.dart';
import 'package:magic_king/screens/postMatch/services/post_match_service.dart';
import 'package:magic_king/screens/report/report_screen.dart';
import 'package:magic_king/screens/report/services/report_service.dart';

/// Tela isolada de batalha (`FieldScreen`).
///
/// Exibe exclusivamente [FieldLoadingPartial] enquanto libera o lobby,
/// inicializa assets da arena/deck e popula o cache dedicado do adversário.
/// Ao transitar para [FieldReady], libera Portrait + Landscape via
/// [IFieldOrientationController] e monta o estágio de 6 camadas
/// ([FieldArenaStagePartial]). Somente ao sair da arena libera os recursos de
/// batalha, restaura Landscape fixo e navega para [HomeScreen] ou
/// [PostMatchScreen].
class FieldScreen extends StatefulWidget {
  final GameMode mode;
  final String opponentName;
  final IFieldService? service;
  final IFieldBattleService? battleService;
  final IArenaInteractionService? arenaInteractionService;
  final IArenaVfxAssetResolver? vfxAssetResolver;
  final IFieldCardScaleCalculator? scaleCalculator;
  final IFieldOrientationController? orientationController;
  final Future<void> Function(String assetPath)? precacheAsset;
  final Duration precacheTimeout;

  const FieldScreen({
    super.key,
    required this.mode,
    this.opponentName = 'Kaelen',
    this.service,
    this.battleService,
    this.arenaInteractionService,
    this.vfxAssetResolver,
    this.scaleCalculator,
    this.orientationController,
    this.precacheAsset,
    this.precacheTimeout = const Duration(milliseconds: 1200),
  });

  @override
  State<FieldScreen> createState() => _FieldScreenState();
}

class _FieldScreenState extends State<FieldScreen> {
  late final IFieldService _service;
  late final bool _ownsService;
  late final IFieldBattleService _battleService;
  late final bool _ownsBattleService;
  late final IArenaInteractionService _arenaService;
  late final bool _ownsArenaService;
  late final IArenaVfxAssetResolver _vfxResolver;
  late final IFieldCardScaleCalculator _scaleCalculator;
  late final IFieldOrientationController _orientationController;

  double _dpr = 1.0;
  bool _hasStartedInit = false;
  bool _hasEnteredArenaReady = false;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ??
        FieldService(
          mode: widget.mode,
          opponentName: widget.opponentName,
        );

    _ownsBattleService = widget.battleService == null;
    _battleService = widget.battleService ??
        FieldBattleService(
          mode: widget.mode,
          opponentName: widget.opponentName,
        );

    _ownsArenaService = widget.arenaInteractionService == null;
    _arenaService = widget.arenaInteractionService ??
        ArenaInteractionService(
          theme: ArenaTheme.fromGameMode(widget.mode),
        );

    _vfxResolver = widget.vfxAssetResolver ?? ArenaVfxAssetResolver();
    _scaleCalculator =
        widget.scaleCalculator ?? const FieldCardScaleCalculator();
    _orientationController =
        widget.orientationController ?? const SystemFieldOrientationController();

    _service.addListener(_handleFieldServiceChanged);
    if (_service.isReady) {
      _onEnteredArenaReady();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dpr = MediaQuery.devicePixelRatioOf(context);
    if (_hasStartedInit) return;
    _hasStartedInit = true;
    _startInitialize();
  }

  @override
  void dispose() {
    _service.removeListener(_handleFieldServiceChanged);
    unawaited(_orientationController.lockLandscapeOnly());

    if (_ownsBattleService) {
      _battleService.dispose();
    }
    if (_ownsArenaService) {
      _arenaService.dispose();
    }
    if (_ownsService) {
      _service.dispose();
    } else {
      _service.releaseMatchResources(notify: false);
    }
    super.dispose();
  }

  void _handleFieldServiceChanged() {
    if (_service.isReady) {
      _onEnteredArenaReady();
    }
  }

  void _onEnteredArenaReady() {
    if (_hasEnteredArenaReady || _isExiting) return;
    _hasEnteredArenaReady = true;
    unawaited(_orientationController.allowBattleOrientations());
    unawaited(_vfxResolver.probeAvailableAssets());
  }

  void _startInitialize() {
    unawaited(
      _service.initializeMatch(
        precacheAsset: widget.precacheAsset ?? _precacheAsset,
      ),
    );
  }

  void _retryInitialize() {
    if (!mounted || _isExiting) return;
    _startInitialize();
  }

  Future<void> _precacheAsset(String assetPath) async {
    if (!mounted) return;
    final provider = _service.imageCachePolicy.resizedAssetProvider(
      assetPath,
      logicalWidth: 220.0,
      devicePixelRatio: _dpr,
    );
    final effectiveTimeout = WidgetsBinding.instance is WidgetsFlutterBinding
        ? widget.precacheTimeout
        : (widget.precacheTimeout < const Duration(milliseconds: 24)
            ? widget.precacheTimeout
            : const Duration(milliseconds: 24));
    await precacheImage(
      provider,
      context,
      onError: (_, _) {},
    ).timeout(
      effectiveTimeout,
      onTimeout: () {},
    );
  }

  Future<void> _openReport() async {
    if (_isExiting || !mounted) return;
    await _orientationController.lockLandscapeOnly();
    if (!mounted || _isExiting) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportScreen(
          service: ReportService(
            matchContextLabel: _buildReportContextLabel(),
          ),
        ),
      ),
    );

    if (mounted && !_isExiting && _service.isReady) {
      await _orientationController.allowBattleOrientations();
    }
  }

  String _buildReportContextLabel() {
    final modeLabel = switch (widget.mode) {
      GameMode.classic => 'Clássico',
      GameMode.story => 'História',
      GameMode.ranked => 'Ranked',
      GameMode.custom => 'Custom',
    };
    return 'Duelo $modeLabel · vs ${widget.opponentName}';
  }

  void _exitToHome() {
    if (_isExiting) return;
    _isExiting = true;
    _service.releaseMatchResources();
    unawaited(_orientationController.lockLandscapeOnly());
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  void _finishMatchWithVictory() {
    if (_isExiting) return;
    _isExiting = true;
    _service.releaseMatchResources();
    unawaited(_orientationController.lockLandscapeOnly());

    final postMatchService = PostMatchService(
      summary: _buildVictorySummary(),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => PostMatchScreen(service: postMatchService),
      ),
      (_) => false,
    );
  }

  void _finishMatchWithDefeat() {
    if (_isExiting) return;
    _isExiting = true;
    _service.releaseMatchResources();
    unawaited(_orientationController.lockLandscapeOnly());

    final postMatchService = PostMatchService(
      summary: PostMatchSummary.defeatSample,
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => PostMatchScreen(service: postMatchService),
      ),
      (_) => false,
    );
  }

  PostMatchSummary _buildVictorySummary() {
    const base = PostMatchSummary.victorySample;
    final modeLabel = switch (widget.mode) {
      GameMode.classic => 'Clássico',
      GameMode.story => 'História',
      GameMode.ranked => 'Ranked',
      GameMode.custom => 'Custom',
    };

    return PostMatchSummary(
      mode: widget.mode,
      isVictory: true,
      headline: base.headline,
      lpBadgeLabel: base.lpBadgeLabel,
      matchSubtitle: '$modeLabel · Bullet · 9 Turnos · 04m 18s',
      earnedCoins: base.earnedCoins,
      earnedDimas: base.earnedDimas,
      dimasBonusTag: base.dimasBonusTag,
      divisionLabel: base.divisionLabel,
      lpProgressLabel: base.lpProgressLabel,
      lpDeltaLabel: base.lpDeltaLabel,
      lpProgress: base.lpProgress,
      xpProgressLabel: base.xpProgressLabel,
      xpDeltaLabel: base.xpDeltaLabel,
      xpProgress: base.xpProgress,
      totalDamage: base.totalDamage,
      dubTriggers: base.dubTriggers,
      cardsPlayed: base.cardsPlayed,
      mvpCardName: base.mvpCardName,
      mvpCardSubtitle: base.mvpCardSubtitle,
      mvpElementAssetPaths: base.mvpElementAssetPaths,
      mvpPeekData: base.mvpPeekData,
      opponentName: widget.opponentName,
      opponentTag: base.opponentTag,
      opponentSubtitle: _battleService.opponentSubtitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgStarryBase,
      resizeToAvoidBottomInset: false,
      body: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          if (!_service.isReady) {
            return FieldLoadingPartial(
              service: _service,
              onRetry: _retryInitialize,
              onExit: _exitToHome,
            );
          }

          return FieldArenaStagePartial(
            battleService: _battleService,
            arenaService: _arenaService,
            vfxResolver: _vfxResolver,
            scaleCalculator: _scaleCalculator,
            imageCachePolicy: _service.imageCachePolicy,
            onOpenReport: _openReport,
            onFinishVictory: _finishMatchWithVictory,
            onFinishDefeat: _finishMatchWithDefeat,
            onExitToHome: _exitToHome,
          );
        },
      ),
    );
  }
}
