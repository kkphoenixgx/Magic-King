import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/report/partials/report_reason_grid_partial.dart';
import 'package:magic_king/screens/report/services/report_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_screen_shell.dart';

/// Tela de Reporte de Problema ou Jogador (`05 - Config, Conquistas e Report · Col/Report`).
///
/// Toda validação e estado do formulário ficam sob o contrato [IReportService].
class ReportScreen extends StatefulWidget {
  final IReportService? service;

  const ReportScreen({
    super.key,
    this.service,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late final IReportService _service;
  late final bool _ownsService;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? ReportService();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _handleSubmit() {
    final sent = _service.submitReport();
    if (!sent || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF24193D),
          content: Text(
            'Reporte enviado para análise da Guarda Real!',
            style: AppTypography.uiBold(
              size: 11.5,
              color: const Color(0xFF33E8B2),
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return StarryScreenShell(
      title: 'REPORTAR PROBLEMA OU JOGADOR',
      titleColor: const Color(0xFFFF9EAE),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 24.w,
        vertical: 14.r,
      ),
      tintGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xD92E1129), Color(0xEB140D2C)],
      ),
      trailing: Container(
        height: 28.r,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF241947),
          borderRadius: AppRadius.sharpBorder,
          border: Border.all(
            color: const Color(0x88FF788B),
            width: 1.6,
          ),
        ),
        child: Text(
          _service.matchContextLabel,
          style: AppTypography.bubbleButton(
            size: 10.5,
            color: const Color(0xFFEAE4F8),
          ),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xEB231747),
          borderRadius: AppRadius.sharpBorder,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.20),
            width: AppStroke.hairline,
          ),
        ),
        child: ListenableBuilder(
          listenable: _service,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Selecione o motivo do reporte (pode escolher mais de um):',
                  style: AppTypography.uiBold(
                    size: 12,
                    color: const Color(0xFFD7CAF5),
                  ),
                ),
                SizedBox(height: 12.r),
                Expanded(
                  child: ReportReasonGridPartial(
                    selectedReasons: _service.selectedReasons,
                    onReasonToggled: _service.toggleReason,
                  ),
                ),
                SizedBox(height: 12.r),
                SizedBox(
                  height: 48.r,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48.r,
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: const Color(0xFF150E2D),
                            borderRadius: AppRadius.sharpBorder,
                            border: Border.all(
                              color: const Color(0xFF39286B),
                              width: AppStroke.bubble,
                            ),
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            enabled: !_service.submitted,
                            onChanged: _service.updateDescription,
                            style: AppTypography.uiBody(
                              size: 11.5,
                              color: const Color(0xFFFFF9EE),
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText:
                                  'Descreva o que aconteceu na partida (opcional)...',
                              hintStyle: AppTypography.uiBody(
                                size: 11.5,
                                color: const Color(0xFF8D7CB8),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      StarryBubbleButton.danger(
                        label: _service.submitted ? 'ENVIADO ✓' : 'REPORTAR',
                        icon: _service.submitted ? AppIcons.check : AppIcons.send,
                        width: 172,
                        height: 48,
                        fontSize: 15.5,
                        onTap: _service.canSubmit ? _handleSubmit : null,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ).animate().fadeIn(duration: 240.ms).slideY(
            begin: 0.05,
            end: 0,
            curve: Curves.easeOutCubic,
          ),
    );
  }
}
