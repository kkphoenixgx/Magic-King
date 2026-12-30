import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Modal coeso de edição de Bio preparado para teclado virtual em landscape.
///
/// Mantém um único [TextField] em posição estável na árvore de widgets e um
/// [FocusNode] persistente para evitar perda de foco quando `viewInsets.bottom`
/// muda ao abrir ou fechar o teclado virtual.
class EditBioDialog extends StatefulWidget {
  final String initialBio;

  const EditBioDialog({
    super.key,
    required this.initialBio,
  });

  @override
  State<EditBioDialog> createState() => _EditBioDialogState();
}

class _EditBioDialogState extends State<EditBioDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialBio);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    if (_validationError != null && value.trim().isNotEmpty) {
      setState(() => _validationError = null);
    }
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _validationError = 'Digite ao menos 1 caractere.');
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final verticalInset = keyboardOpen ? 6.r : 14.r;
    final availableHeight =
        (media.size.height - media.viewInsets.bottom - (verticalInset * 2))
            .clamp(80.0, 260.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: verticalInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480.w,
          maxHeight: availableHeight,
        ),
        child: Container(
          padding: EdgeInsets.all(keyboardOpen ? 10.r : 14.r),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF2281B4F), Color(0xFA191036)],
            ),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: AppStroke.hairline,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0xB3090514),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EDITAR BIO',
                      style: AppTypography.sectionTitle(size: 15),
                    ),
                    StarryCloseButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                SizedBox(height: keyboardOpen ? 6.r : 10.r),
                // Estrutura fixa (sem ramificação condicional) para preservar
                // EditableTextState, FocusNode e conexão IME com o teclado.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _BioTextFieldBox(
                        controller: _controller,
                        focusNode: _focusNode,
                        onChanged: _handleChanged,
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    StarryBubbleButton(
                      label: 'SALVAR BIO',
                      height: 36,
                      fontSize: 12.5,
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      onTap: _submit,
                    ),
                  ],
                ),
                if (_validationError != null) ...[
                  SizedBox(height: 6.r),
                  Text(
                    _validationError!,
                    style: AppTypography.uiBold(
                      size: 10,
                      color: const Color(0xFFFF8CA3),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BioTextFieldBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _BioTextFieldBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => focusNode.requestFocus(),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF140C29),
          borderRadius: AppRadius.sharpBorder,
          border: Border.all(
            color: const Color(0xFF39286B),
            width: 1.5,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: true,
          keyboardType: TextInputType.text,
          enableInteractiveSelection: true,
          minLines: 1,
          maxLines: 2,
          maxLength: 90,
          textInputAction: TextInputAction.done,
          cursorColor: AppColors.textPrimary,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: AppTypography.uiBody(
            size: 11.5,
            color: const Color(0xFFFFF9EE),
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 10.w,
              vertical: 8.r,
            ),
            hintText: 'Escreva sua bio de duelista...',
            hintStyle: AppTypography.uiBody(
              size: 11.5,
              color: AppColors.textMuted,
            ),
            counterText: '',
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
