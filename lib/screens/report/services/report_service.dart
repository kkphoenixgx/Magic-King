import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';

/// Motivos selecionáveis na grade 2×3 da tela de Report.
enum ReportReason {
  cheat(label: 'Trapaça / Hack', icon: AppIcons.shieldAlert),
  offensiveLanguage(
    label: 'Linguagem Ofensiva',
    icon: AppIcons.messageWarning,
  ),
  afk(label: 'AFK / Abandono', icon: AppIcons.cycle),
  visualBug(label: 'Bug Visual / UI', icon: AppIcons.bug),
  ruleBug(label: 'Bug de Regra / Carta', icon: AppIcons.alertTriangle),
  other(label: 'Outro Problema', icon: AppIcons.helpCircle);

  final String label;
  final IconData icon;

  const ReportReason({
    required this.label,
    required this.icon,
  });
}

/// Contrato explícito do service da tela de Report.
abstract interface class IReportService implements Listenable {
  String get matchContextLabel;
  Set<ReportReason> get selectedReasons;
  String get description;
  bool get canSubmit;
  bool get submitted;

  bool isReasonSelected(ReportReason reason);
  void toggleReason(ReportReason reason);
  void updateDescription(String value);
  bool submitReport();
  void dispose();
}

/// Implementação Fase 1 em memória do contrato [IReportService].
class ReportService extends ChangeNotifier implements IReportService {
  @override
  final String matchContextLabel;
  final Set<ReportReason> _selectedReasons;
  String _description = '';
  bool _submitted = false;

  ReportService({
    this.matchContextLabel = 'Partida #8421 · Mago Cronos',
    Set<ReportReason>? initialReasons,
  }) : _selectedReasons = Set<ReportReason>.of(
          initialReasons ?? const {ReportReason.cheat},
        );

  @override
  Set<ReportReason> get selectedReasons => Set.unmodifiable(_selectedReasons);

  @override
  String get description => _description;

  @override
  bool get canSubmit => _selectedReasons.isNotEmpty && !_submitted;

  @override
  bool get submitted => _submitted;

  @override
  bool isReasonSelected(ReportReason reason) =>
      _selectedReasons.contains(reason);

  @override
  void toggleReason(ReportReason reason) {
    if (_submitted) return;
    if (_selectedReasons.contains(reason)) {
      _selectedReasons.remove(reason);
    } else {
      _selectedReasons.add(reason);
    }
    notifyListeners();
  }

  @override
  void updateDescription(String value) {
    if (_description == value) return;
    _description = value;
    notifyListeners();
  }

  @override
  bool submitReport() {
    if (!canSubmit) return false;
    _submitted = true;
    notifyListeners();
    return true;
  }
}
