import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/configurations/components/starry_volume_slider.dart';
import 'package:magic_king/screens/configurations/components/toggle_setting_tile.dart';

/// Partial esquerdo da tela de Configurações (`ÁUDIO & SOM`).
class AudioSettingsPanelPartial extends StatelessWidget {
  final double musicVolume;
  final double effectsVolume;
  final double uiVolume;
  final bool muteInBackground;
  final ValueChanged<double> onMusicChanged;
  final ValueChanged<double> onEffectsChanged;
  final ValueChanged<double> onUiChanged;
  final ValueChanged<bool> onMuteInBackgroundChanged;

  const AudioSettingsPanelPartial({
    super.key,
    required this.musicVolume,
    required this.effectsVolume,
    required this.uiVolume,
    required this.muteInBackground,
    required this.onMusicChanged,
    required this.onEffectsChanged,
    required this.onUiChanged,
    required this.onMuteInBackgroundChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xE6231747),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ÁUDIO & SOM',
            style: AppTypography.uiBold(
              size: 14.5,
              color: const Color(0xFFEAE4F8),
            ),
          ),
          StarryVolumeSlider(
            label: 'Música (Trilha Arcana)',
            value: musicVolume,
            onChanged: onMusicChanged,
          ),
          StarryVolumeSlider(
            label: 'Efeitos de Cartas & Dados',
            value: effectsVolume,
            onChanged: onEffectsChanged,
          ),
          StarryVolumeSlider(
            label: 'Sons de Interface',
            value: uiVolume,
            onChanged: onUiChanged,
          ),
          ToggleSettingTile(
            title: 'Silenciar em segundo plano',
            value: muteInBackground,
            onChanged: onMuteInBackgroundChanged,
          ),
        ],
      ),
    );
  }
}
