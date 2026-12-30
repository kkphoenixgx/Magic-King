import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/configurations/partials/audio_settings_panel_partial.dart';
import 'package:magic_king/screens/configurations/partials/general_settings_panel_partial.dart';
import 'package:magic_king/screens/configurations/services/configurations_service.dart';
import 'package:magic_king/screens/report/report_screen.dart';
import 'package:magic_king/screens/welcome/welcome_screen.dart';
import 'package:magic_king/widgets/popUps/confirm/starry_confirm_modal.dart';
import 'package:magic_king/widgets/popUps/selects/starry_select_dropdown.dart';
import 'package:magic_king/widgets/starry_screen_shell.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Tela de Configurações (`05 - Config, Conquistas e Report · Col/Config`).
///
/// Consome apenas a interface [IConfigurationsService].
class ConfigurationsScreen extends StatefulWidget {
  final IConfigurationsService? service;

  const ConfigurationsScreen({
    super.key,
    this.service,
  });

  @override
  State<ConfigurationsScreen> createState() => _ConfigurationsScreenState();
}

class _ConfigurationsScreenState extends State<ConfigurationsScreen> {
  late final IConfigurationsService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? ConfigurationsService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _openReportScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ReportScreen()),
    );
  }

  Future<void> _openLanguageSelector() async {
    final chosen = await showStarryOptionSelect<String>(
      context: context,
      title: 'SELECIONAR IDIOMA',
      options: _service.availableLanguages,
      selectedValue: _service.selectedLanguage,
      labelBuilder: (lang) => lang,
    );
    if (!mounted || chosen == null) return;
    _service.selectLanguage(chosen);
  }

  void _openCreditsDialog() {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xB3090514),
      builder: (dialogContext) {
        return StarryModalSurface(
          width: 390,
          maxHeight: 220,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CRÉDITOS & REGRAS',
                    style: AppTypography.sectionTitle(size: 16),
                  ),
                  StarryCloseButton(
                    onTap: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
              SizedBox(height: 10.r),
              Text(
                'Magic King — Reino do Tempo (v1.0)',
                style: AppTypography.uiBold(
                  size: 12.5,
                  color: const Color(0xFF33E8B2),
                ),
              ),
              SizedBox(height: 6.r),
              Text(
                'TCG estratégico em campo D × B × Q (5 Dados), Ciclo Temporal com ação DUB, combate dual por dados e cartas 1VB.',
                style: AppTypography.uiBody(size: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showStarryConfirmDialog(
      context: context,
      title: 'SAIR DA CONTA?',
      message:
          'Você voltará para a tela inicial do Magic King. Deseja encerrar a sessão atual?',
      confirmLabel: 'SAIR',
      isDanger: true,
    );
    if (confirmed && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StarryScreenShell(
      title: 'CONFIGURAÇÕES',
      tintGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xDF181238), Color(0xF0120C29)],
      ),
      trailing: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _openReportScreen,
          child: Container(
            height: 36.r,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B81),
              borderRadius: AppRadius.sharpBorder,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: AppStroke.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.flag,
                  size: 14.r,
                  color: const Color(0xFF120B24),
                ),
                SizedBox(width: 6.w),
                Text(
                  'REPORTAR BUG / JOGADOR',
                  style: AppTypography.uiBold(
                    size: 12,
                    color: const Color(0xFF120B24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ScopedConfigSliceBuilder<_AudioSettingsSlice>(
              listenable: _service,
              selector: () => (
                musicVolume: _service.musicVolume,
                effectsVolume: _service.effectsVolume,
                uiVolume: _service.uiVolume,
                muteInBackground: _service.muteInBackground,
              ),
              builder: (context, audio) {
                return AudioSettingsPanelPartial(
                  musicVolume: audio.musicVolume,
                  effectsVolume: audio.effectsVolume,
                  uiVolume: audio.uiVolume,
                  muteInBackground: audio.muteInBackground,
                  onMusicChanged: _service.setMusicVolume,
                  onEffectsChanged: _service.setEffectsVolume,
                  onUiChanged: _service.setUiVolume,
                  onMuteInBackgroundChanged: _service.setMuteInBackground,
                );
              },
            ).animate().fadeIn(duration: 240.ms).slideX(
                  begin: -0.04,
                  end: 0,
                  curve: Curves.easeOutCubic,
                ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: _ScopedConfigSliceBuilder<_GeneralSettingsSlice>(
              listenable: _service,
              selector: () => (
                vanGoghAnimations: _service.vanGoghAnimations,
                confirmDubAction: _service.confirmDubAction,
                selectedLanguage: _service.selectedLanguage,
              ),
              builder: (context, general) {
                return GeneralSettingsPanelPartial(
                  vanGoghAnimations: general.vanGoghAnimations,
                  confirmDubAction: general.confirmDubAction,
                  selectedLanguage: general.selectedLanguage,
                  onVanGoghChanged: _service.setVanGoghAnimations,
                  onConfirmDubChanged: _service.setConfirmDubAction,
                  onLanguageTap: _openLanguageSelector,
                  onCreditsTap: _openCreditsDialog,
                  onLogoutTap: _confirmLogout,
                );
              },
            ).animate().fadeIn(delay: 70.ms, duration: 240.ms).slideX(
                  begin: 0.04,
                  end: 0,
                  curve: Curves.easeOutCubic,
                ),
          ),
        ],
      ),
    );
  }
}

typedef _AudioSettingsSlice = ({
  double musicVolume,
  double effectsVolume,
  double uiVolume,
  bool muteInBackground,
});

typedef _GeneralSettingsSlice = ({
  bool vanGoghAnimations,
  bool confirmDubAction,
  String selectedLanguage,
});

/// Reconstrói apenas a fatia selecionada de [Listenable] quando os campos
/// efetivamente observados mudam, evitando rebuilds cruzados entre Áudio e Geral.
class _ScopedConfigSliceBuilder<T> extends StatefulWidget {
  final Listenable listenable;
  final T Function() selector;
  final Widget Function(BuildContext context, T value) builder;

  const _ScopedConfigSliceBuilder({
    required this.listenable,
    required this.selector,
    required this.builder,
  });

  @override
  State<_ScopedConfigSliceBuilder<T>> createState() =>
      _ScopedConfigSliceBuilderState<T>();
}

class _ScopedConfigSliceBuilderState<T>
    extends State<_ScopedConfigSliceBuilder<T>> {
  late T _slice;

  @override
  void initState() {
    super.initState();
    _slice = widget.selector();
    widget.listenable.addListener(_handleChanged);
  }

  @override
  void didUpdateWidget(covariant _ScopedConfigSliceBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_handleChanged);
      widget.listenable.addListener(_handleChanged);
      _slice = widget.selector();
    }
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_handleChanged);
    super.dispose();
  }

  void _handleChanged() {
    final next = widget.selector();
    if (next == _slice) return;
    setState(() => _slice = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _slice);
}
