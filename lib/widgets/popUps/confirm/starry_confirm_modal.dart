import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Abre o modal de confirmação padrão do Magic King (`06 · Pop-ups — Bloco 6B`).
Future<bool> showStarryConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String cancelLabel = 'Cancelar',
  String confirmLabel = 'CONFIRMAR',
  bool isDanger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0xB3090514),
    builder: (dialogContext) {
      return StarryConfirmModal(
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        isDanger: isDanger,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      );
    },
  );
  return result ?? false;
}

/// Modal de Confirmação genérico (`Modal / ConfirmDialog`).
class StarryConfirmModal extends StatelessWidget {
  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final bool isDanger;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const StarryConfirmModal({
    super.key,
    required this.title,
    required this.message,
    required this.onCancel,
    required this.onConfirm,
    this.cancelLabel = 'Cancelar',
    this.confirmLabel = 'CONFIRMAR',
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return StarryModalSurface(
      width: 410,
      maxHeight: 162,
      padding: EdgeInsets.all(14.r),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xF526194A), Color(0xFA1B113B)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.uiBold(
                  size: 15,
                  color: const Color(0xFFEAE4F8),
                ),
              ),
              SizedBox(height: 4.r),
              Text(
                message,
                style: AppTypography.uiBody(
                  size: 10.5,
                  color: const Color(0xFFD7CAF5),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.r),
          SizedBox(
            height: 38.r,
            child: Row(
              children: [
                Expanded(
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onCancel,
                      child: Container(
                        height: 38.r,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF322361),
                          borderRadius: AppRadius.sharpBorder,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Text(
                          cancelLabel,
                          style: AppTypography.uiBold(
                            size: 12,
                            color: const Color(0xFFFFF9EE),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: isDanger
                      ? StarryBubbleButton.danger(
                          label: confirmLabel,
                          height: 38,
                          fontSize: 13.5,
                          onTap: onConfirm,
                        )
                      : StarryBubbleButton(
                          label: confirmLabel,
                          height: 38,
                          fontSize: 13.5,
                          onTap: onConfirm,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 180.ms).scale(
          begin: const Offset(0.94, 0.94),
          end: const Offset(1.0, 1.0),
          curve: Curves.easeOutBack,
        );
  }
}
