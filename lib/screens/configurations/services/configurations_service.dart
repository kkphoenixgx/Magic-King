import 'package:flutter/foundation.dart';

/// Contrato explícito do service da tela de Configurações.
abstract interface class IConfigurationsService implements Listenable {
  double get musicVolume;
  double get effectsVolume;
  double get uiVolume;
  bool get muteInBackground;
  bool get vanGoghAnimations;
  bool get confirmDubAction;
  String get selectedLanguage;
  List<String> get availableLanguages;

  void setMusicVolume(double value);
  void setEffectsVolume(double value);
  void setUiVolume(double value);
  void setMuteInBackground(bool enabled);
  void setVanGoghAnimations(bool enabled);
  void setConfirmDubAction(bool enabled);
  void selectLanguage(String language);
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IConfigurationsService].
class ConfigurationsService extends ChangeNotifier
    implements IConfigurationsService {
  double _musicVolume;
  double _effectsVolume;
  double _uiVolume;
  bool _muteInBackground;
  bool _vanGoghAnimations;
  bool _confirmDubAction;
  String _selectedLanguage;

  ConfigurationsService({
    double initialMusicVolume = 0.75,
    double initialEffectsVolume = 0.90,
    double initialUiVolume = 0.60,
    bool initialMuteInBackground = true,
    bool initialVanGoghAnimations = true,
    bool initialConfirmDubAction = false,
    String initialLanguage = 'Português (Brasil)',
  })  : _musicVolume = initialMusicVolume.clamp(0.0, 1.0),
        _effectsVolume = initialEffectsVolume.clamp(0.0, 1.0),
        _uiVolume = initialUiVolume.clamp(0.0, 1.0),
        _muteInBackground = initialMuteInBackground,
        _vanGoghAnimations = initialVanGoghAnimations,
        _confirmDubAction = initialConfirmDubAction,
        _selectedLanguage = initialLanguage;

  @override
  double get musicVolume => _musicVolume;

  @override
  double get effectsVolume => _effectsVolume;

  @override
  double get uiVolume => _uiVolume;

  @override
  bool get muteInBackground => _muteInBackground;

  @override
  bool get vanGoghAnimations => _vanGoghAnimations;

  @override
  bool get confirmDubAction => _confirmDubAction;

  @override
  String get selectedLanguage => _selectedLanguage;

  @override
  List<String> get availableLanguages => const [
        'Português (Brasil)',
        'English (US)',
        'Español (LATAM)',
      ];

  @override
  void setMusicVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_musicVolume == clamped) return;
    _musicVolume = clamped;
    notifyListeners();
  }

  @override
  void setEffectsVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_effectsVolume == clamped) return;
    _effectsVolume = clamped;
    notifyListeners();
  }

  @override
  void setUiVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_uiVolume == clamped) return;
    _uiVolume = clamped;
    notifyListeners();
  }

  @override
  void setMuteInBackground(bool enabled) {
    if (_muteInBackground == enabled) return;
    _muteInBackground = enabled;
    notifyListeners();
  }

  @override
  void setVanGoghAnimations(bool enabled) {
    if (_vanGoghAnimations == enabled) return;
    _vanGoghAnimations = enabled;
    notifyListeners();
  }

  @override
  void setConfirmDubAction(bool enabled) {
    if (_confirmDubAction == enabled) return;
    _confirmDubAction = enabled;
    notifyListeners();
  }

  @override
  void selectLanguage(String language) {
    if (!availableLanguages.contains(language) ||
        _selectedLanguage == language) {
      return;
    }
    _selectedLanguage = language;
    notifyListeners();
  }
}
