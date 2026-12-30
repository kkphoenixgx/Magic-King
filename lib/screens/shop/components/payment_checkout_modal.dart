import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/services/payment_gateway.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Abre o modal de checkout real (`PaymentCheckoutModal`) no estilo
/// *Starry Bubble Glass* para compra de pacotes de Diamantes.
Future<PaymentApproved?> showPaymentCheckoutModal({
  required BuildContext context,
  required IShopService service,
  required ShopItem item,
}) {
  return showDialog<PaymentApproved?>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xB8090514),
    builder: (_) => PaymentCheckoutModal(
      service: service,
      item: item,
    ),
  );
}

/// Modal coeso de checkout de recarga de Dimas (Pix, Cartão e Loja Oficial),
/// otimizado para landscape `915×412` e teclado virtual sem overflow.
class PaymentCheckoutModal extends StatefulWidget {
  final IShopService service;
  final ShopItem item;

  const PaymentCheckoutModal({
    super.key,
    required this.service,
    required this.item,
  });

  @override
  State<PaymentCheckoutModal> createState() => _PaymentCheckoutModalState();
}

class _PaymentCheckoutModalState extends State<PaymentCheckoutModal> {
  PaymentMethod _selectedMethod = PaymentMethod.pix;
  bool _pixCopied = false;
  String? _errorMessage;
  PaymentApproved? _approvedReceipt;

  late final String _pixCode;
  late final TextEditingController _cardHolderController;
  late final TextEditingController _cardLast4Controller;
  late final FocusNode _cardHolderFocusNode;
  late final FocusNode _cardLast4FocusNode;

  @override
  void initState() {
    super.initState();
    _pixCode = widget.service.generatePixCodeForItem(widget.item);
    _cardHolderController = TextEditingController();
    _cardLast4Controller = TextEditingController();
    _cardHolderFocusNode = FocusNode();
    _cardLast4FocusNode = FocusNode();
  }

  @override
  void dispose() {
    _cardHolderFocusNode.dispose();
    _cardLast4FocusNode.dispose();
    _cardHolderController.dispose();
    _cardLast4Controller.dispose();
    super.dispose();
  }

  void _selectMethod(PaymentMethod method) {
    if (_selectedMethod == method || widget.service.isProcessingPayment) return;
    setState(() {
      _selectedMethod = method;
      _errorMessage = null;
    });
  }

  void _copyPixCode() {
    if (_pixCode.isEmpty) return;
    unawaited(
      Clipboard.setData(ClipboardData(text: _pixCode)).catchError((_) {}),
    );
    setState(() => _pixCopied = true);
  }

  Future<void> _submitPayment() async {
    if (widget.service.isProcessingPayment) return;
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    try {
      final result = await widget.service.purchaseRealMoneyPack(
        item: widget.item,
        method: _selectedMethod,
        cardHolderName: _selectedMethod == PaymentMethod.creditCard
            ? _cardHolderController.text
            : null,
        cardLast4: _selectedMethod == PaymentMethod.creditCard
            ? _cardLast4Controller.text
            : null,
      );

      if (!mounted) return;
      switch (result) {
        case PaymentApproved():
          setState(() {
            _approvedReceipt = result;
            _errorMessage = null;
          });
        case PaymentCancelled(:final reason):
          setState(() => _errorMessage = reason);
        case PaymentFailed(:final errorMessage):
          setState(() => _errorMessage = errorMessage);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Falha inesperada no pagamento: $error');
    }
  }

  String get _ctaLabel => switch (_selectedMethod) {
        PaymentMethod.pix => 'CONFIRMAR PIX',
        PaymentMethod.creditCard => 'PAGAR COM CARTÃO',
        PaymentMethod.storeIap => 'CONFIRMAR NA LOJA',
      };

  IconData get _ctaIcon => switch (_selectedMethod) {
        PaymentMethod.pix => AppIcons.sparkles,
        PaymentMethod.creditCard => AppIcons.creditCard,
        PaymentMethod.storeIap => AppIcons.shop,
      };

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final isProcessing = widget.service.isProcessingPayment;
        final receipt = _approvedReceipt;

        return PopScope(
          canPop: !isProcessing,
          child: StarryModalSurface(
            width: 620,
            maxHeight: 356,
            padding: EdgeInsets.all(keyboardOpen ? 10.r : 14.r),
            borderColor: receipt != null
                ? const Color(0x8833E8B2)
                : const Color(0x4DDF9EFF),
            borderWidth: 1.2,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //? Cabeçalho do modal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 26.r,
                            height: 26.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: receipt != null
                                  ? const Color(0x3333E8B2)
                                  : const Color(0x33B84DFF),
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: receipt != null
                                    ? const Color(0x9933E8B2)
                                    : const Color(0x99DF9EFF),
                                width: AppStroke.hairline,
                              ),
                            ),
                            child: Icon(
                              receipt != null
                                  ? AppIcons.check
                                  : AppIcons.creditCard,
                              size: 14.r,
                              color: receipt != null
                                  ? const Color(0xFF66FFCC)
                                  : const Color(0xFFDF9EFF),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            receipt != null
                                ? 'COMPROVANTE DE RECARGA'
                                : 'CHECKOUT DE RECARGA',
                            style: AppTypography.sectionTitle(
                              size: 15,
                              color: const Color(0xFFFFF9EE),
                            ),
                          ),
                        ],
                      ),
                      IgnorePointer(
                        ignoring: isProcessing,
                        child: Opacity(
                          opacity: isProcessing ? 0.45 : 1.0,
                          child: StarryCloseButton(
                            onTap: () => Navigator.of(context).pop(receipt),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: keyboardOpen ? 8.r : 10.r),

                  //? Conteúdo: Comprovante Aprovado ou Formulário de Pagamento
                  if (receipt != null)
                    _ApprovedReceiptView(
                      item: widget.item,
                      receipt: receipt,
                      service: widget.service,
                      onDone: () => Navigator.of(context).pop(receipt),
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //? Resumo do pacote à esquerda
                        SizedBox(
                          width: 188.w,
                          child: _PackageSummaryCard(
                            item: widget.item,
                            service: widget.service,
                          ),
                        ),
                        SizedBox(width: 12.w),

                        //? Meios de pagamento e CTA à direita
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PaymentMethodSelector(
                                selectedMethod: _selectedMethod,
                                enabled: !isProcessing,
                                onSelect: _selectMethod,
                              ),
                              SizedBox(height: 8.r),
                              _buildMethodBody(isProcessing),
                              if (_errorMessage != null) ...[
                                SizedBox(height: 6.r),
                                _ErrorBanner(message: _errorMessage!),
                              ],
                              SizedBox(height: 8.r),
                              if (isProcessing)
                                _ProcessingBanner(method: _selectedMethod)
                              else
                                StarryBubbleButton(
                                  label: _ctaLabel,
                                  icon: _ctaIcon,
                                  height: 38,
                                  fontSize: 13.5,
                                  onTap: _submitPayment,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 180.ms).scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.0, 1.0),
                curve: Curves.easeOutBack,
              ),
        );
      },
    );
  }

  Widget _buildMethodBody(bool isProcessing) {
    return switch (_selectedMethod) {
      PaymentMethod.pix => _PixMethodPanel(
          pixCode: _pixCode,
          copied: _pixCopied,
          onCopy: _copyPixCode,
        ),
      PaymentMethod.creditCard => _CreditCardMethodPanel(
          holderController: _cardHolderController,
          last4Controller: _cardLast4Controller,
          holderFocusNode: _cardHolderFocusNode,
          last4FocusNode: _cardLast4FocusNode,
          enabled: !isProcessing,
          onSubmitted: _submitPayment,
        ),
      PaymentMethod.storeIap => _StoreIapMethodPanel(
          item: widget.item,
          service: widget.service,
        ),
    };
  }
}

class _PackageSummaryCard extends StatelessWidget {
  final ShopItem item;
  final IShopService service;

  const _PackageSummaryCard({
    required this.item,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final baseDimas = item.grantedDimas ?? 0;
    final bonusDimas = item.bonusDimas ?? 0;
    final priceText = item.formattedRealPriceBrl ?? '';

    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xB3281854), Color(0xCC160D33)],
        ),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: item.accentColor.withValues(alpha: 0.55),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/diamond-icon.png',
                width: 24.r,
                height: 22.r,
                cacheWidth: 96,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 11.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.r),
          _SummaryMetricRow(
            label: 'Pacote base',
            value: '${service.formatNumber(baseDimas)} Dimas',
          ),
          if (bonusDimas > 0) ...[
            SizedBox(height: 4.r),
            _SummaryMetricRow(
              label: 'Bônus estelar',
              value: '+${service.formatNumber(bonusDimas)} Dimas',
              valueColor: const Color(0xFF66FFCC),
            ),
          ],
          SizedBox(height: 6.r),
          const Divider(color: Color(0x2EFFFFFF), height: 1),
          SizedBox(height: 6.r),
          _SummaryMetricRow(
            label: 'Total creditado',
            value: '${service.formatNumber(item.totalGrantedDimas)} Dimas',
            valueColor: const Color(0xFF7DD4FF),
          ),
          SizedBox(height: 8.r),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.r),
            decoration: BoxDecoration(
              color: const Color(0xCC120B24),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: const Color(0x6633E8B2),
                width: AppStroke.hairline,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Valor',
                  style: AppTypography.uiBody(
                    size: 9.5,
                    color: const Color(0xFFD8D0EC),
                  ),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      priceText,
                      maxLines: 1,
                      style: AppTypography.bubbleButton(
                        size: 14,
                        color: const Color(0xFF66FFCC),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 6.r),
          Text(
            'Saldo atual: ${service.formatNumber(service.dimasBalance)} Dimas',
            textAlign: TextAlign.center,
            style: AppTypography.uiBody(
              size: 8.5,
              color: const Color(0xFFA698CC),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryMetricRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBody(
              size: 9,
              color: const Color(0xFFC7C0DA),
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.uiBold(
                size: 9.5,
                color: valueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final bool enabled;
  final ValueChanged<PaymentMethod> onSelect;

  const _PaymentMethodSelector({
    required this.selectedMethod,
    required this.enabled,
    required this.onSelect,
  });

  String _shortLabel(PaymentMethod method) => switch (method) {
        PaymentMethod.pix => 'Pix',
        PaymentMethod.creditCard => 'Cartão',
        PaymentMethod.storeIap => 'Loja App / IAP',
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < PaymentMethod.values.length; i++) ...[
          Expanded(
            child: _MethodPill(
              label: _shortLabel(PaymentMethod.values[i]),
              badge: PaymentMethod.values[i].badge,
              isSelected: selectedMethod == PaymentMethod.values[i],
              onTap: enabled
                  ? () => onSelect(PaymentMethod.values[i])
                  : null,
            ),
          ),
          if (i < PaymentMethod.values.length - 1) SizedBox(width: 6.w),
        ],
      ],
    );
  }
}

class _MethodPill extends StatelessWidget {
  final String label;
  final String badge;
  final bool isSelected;
  final VoidCallback? onTap;

  const _MethodPill({
    required this.label,
    required this.badge,
    required this.isSelected,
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.r),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x66B84DFF), Color(0x526E1EA8)],
                  )
                : null,
            color: isSelected ? null : const Color(0xB3160E2E),
            borderRadius: BorderRadius.circular(7.r),
            border: Border.all(
              color: isSelected
                  ? const Color(0xDDDF9EFF)
                  : Colors.white.withValues(alpha: 0.18),
              width: isSelected ? 1.2 : AppStroke.hairline,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.uiBold(
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(height: 1.5.r),
              Text(
                badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uiBold(
                  size: 7,
                  color: isSelected
                      ? const Color(0xFF66FFCC)
                      : const Color(0xFFA698CC),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PixMethodPanel extends StatelessWidget {
  final String pixCode;
  final bool copied;
  final VoidCallback onCopy;

  const _PixMethodPanel({
    required this.pixCode,
    required this.copied,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(9.r),
      decoration: BoxDecoration(
        color: const Color(0xB3140C29),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x4433E8B2),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 68.r,
            height: 68.r,
            padding: EdgeInsets.all(5.r),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9EE),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: const Color(0xFF33E8B2),
                width: 1.4,
              ),
            ),
            child: CustomPaint(
              painter: _StylizedPixQrPainter(seed: pixCode),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pix Copia e Cola',
                  style: AppTypography.uiBold(
                    size: 10.5,
                    color: const Color(0xFF66FFCC),
                  ),
                ),
                SizedBox(height: 4.r),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 7.w,
                    vertical: 5.r,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xCC0D071D),
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: Text(
                    pixCode,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBody(
                      size: 8,
                      color: const Color(0xFFD8D0EC),
                    ),
                  ),
                ),
                SizedBox(height: 6.r),
                Align(
                  alignment: Alignment.centerLeft,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onCopy,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 4.5.r,
                        ),
                        decoration: BoxDecoration(
                          color: copied
                              ? const Color(0x4433E8B2)
                              : const Color(0xFF2D1F57),
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(
                            color: copied
                                ? const Color(0xCC66FFCC)
                                : Colors.white.withValues(alpha: 0.25),
                            width: AppStroke.hairline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              copied ? AppIcons.check : AppIcons.copy,
                              size: 10.r,
                              color: copied
                                  ? const Color(0xFF66FFCC)
                                  : Colors.white,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              copied ? 'Pix copiado!' : 'Copiar Pix',
                              style: AppTypography.uiBold(
                                size: 9,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditCardMethodPanel extends StatelessWidget {
  final TextEditingController holderController;
  final TextEditingController last4Controller;
  final FocusNode holderFocusNode;
  final FocusNode last4FocusNode;
  final bool enabled;
  final VoidCallback onSubmitted;

  const _CreditCardMethodPanel({
    required this.holderController,
    required this.last4Controller,
    required this.holderFocusNode,
    required this.last4FocusNode,
    required this.enabled,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(9.r),
      decoration: BoxDecoration(
        color: const Color(0xB3140C29),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x44DF9EFF),
          width: AppStroke.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Nome no cartão',
            style: AppTypography.uiBold(
              size: 9,
              color: const Color(0xFFD8D0EC),
            ),
          ),
          SizedBox(height: 3.r),
          _CheckoutInputField(
            controller: holderController,
            focusNode: holderFocusNode,
            enabled: enabled,
            hintText: 'Ex.: MARIA SILVA',
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => last4FocusNode.requestFocus(),
          ),
          SizedBox(height: 7.r),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Últimos 4 dígitos',
                      style: AppTypography.uiBold(
                        size: 9,
                        color: const Color(0xFFD8D0EC),
                      ),
                    ),
                    SizedBox(height: 3.r),
                    _CheckoutInputField(
                      controller: last4Controller,
                      focusNode: last4FocusNode,
                      enabled: enabled,
                      hintText: '4242',
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => onSubmitted(),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 7.r,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x88241947),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: AppStroke.hairline,
                    ),
                  ),
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: last4Controller,
                    builder: (_, value, _) {
                      final digits = value.text.isEmpty
                          ? '••••'
                          : value.text.padRight(4, '•');
                      return Text(
                        '•••• •••• •••• $digits',
                        style: AppTypography.uiBody(
                          size: 9.5,
                          color: const Color(0xFFB8A6E8),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckoutInputField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String hintText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String> onSubmitted;

  const _CheckoutInputField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hintText,
    required this.onSubmitted,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0820),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: const Color(0xFF42307A),
          width: 1.1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        onSubmitted: onSubmitted,
        cursorColor: const Color(0xFFDF9EFF),
        style: AppTypography.uiBody(
          size: 10.5,
          color: const Color(0xFFFFF9EE),
        ),
        decoration: InputDecoration(
          isDense: true,
          counterText: '',
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 8.w,
            vertical: 7.r,
          ),
          hintText: hintText,
          hintStyle: AppTypography.uiBody(
            size: 10,
            color: const Color(0xFF8B7DB2),
          ),
        ),
      ),
    );
  }
}

class _StoreIapMethodPanel extends StatelessWidget {
  final ShopItem item;
  final IShopService service;

  const _StoreIapMethodPanel({
    required this.item,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: const Color(0xB3140C29),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x4454C2FF),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0x3354C2FF),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0x8854C2FF),
                width: AppStroke.hairline,
              ),
            ),
            child: Icon(
              AppIcons.shop,
              size: 20.r,
              color: const Color(0xFF7DD4FF),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Google Play / Apple Pay',
                  style: AppTypography.uiBold(
                    size: 10.5,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3.r),
                Text(
                  'Cobrança nativa protegida pela loja oficial (${item.formattedRealPriceBrl ?? ''}) com entrega instantânea de ${service.formatNumber(item.totalGrantedDimas)} Dimas.',
                  style: AppTypography.uiBody(
                    size: 9,
                    color: const Color(0xFFD8D0EC),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.r),
      decoration: BoxDecoration(
        color: const Color(0xD9471429),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: const Color(0xCCFF8599),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.alertTriangle,
            size: 12.r,
            color: const Color(0xFFFF8599),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              message,
              style: AppTypography.uiBold(
                size: 9,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProcessingBanner extends StatelessWidget {
  final PaymentMethod method;

  const _ProcessingBanner({required this.method});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xCC24184A),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x88DF9EFF),
          width: AppStroke.hairline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 14.r,
            height: 14.r,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF66FFCC)),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            'Processando ${method.label}...',
            style: AppTypography.uiBold(
              size: 11,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovedReceiptView extends StatelessWidget {
  final ShopItem item;
  final PaymentApproved receipt;
  final IShopService service;
  final VoidCallback onDone;

  const _ApprovedReceiptView({
    required this.item,
    required this.receipt,
    required this.service,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final grantedFormatted = service.formatNumber(receipt.totalDiamondsGranted);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x66149E7A), Color(0xCC140D2E)],
        ),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x9933E8B2),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x3333E8B2),
            ),
            child: Icon(
              AppIcons.check,
              size: 22.r,
              color: const Color(0xFF66FFCC),
            ),
          ),
          SizedBox(height: 8.r),
          Text(
            'Pagamento aprovado!',
            style: AppTypography.sectionTitle(
              size: 17,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4.r),
          Text(
            '+$grantedFormatted Dimas creditados',
            style: AppTypography.uiBold(
              size: 12.5,
              color: const Color(0xFF66FFCC),
            ),
          ),
          SizedBox(height: 8.r),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.r),
            decoration: BoxDecoration(
              color: const Color(0xB3120B24),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: AppStroke.hairline,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recibo: ${receipt.receiptCode}',
                  style: AppTypography.uiBold(
                    size: 9.5,
                    color: const Color(0xFFFFF9EE),
                  ),
                ),
                Text(
                  '${receipt.method?.label ?? 'Pagamento'} · ${item.formattedRealPriceBrl ?? ''}',
                  style: AppTypography.uiBody(
                    size: 9.5,
                    color: const Color(0xFFD8D0EC),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.r),
          StarryBubbleButton(
            label: 'CONCLUIR',
            icon: AppIcons.check,
            width: 190,
            height: 38,
            fontSize: 13.5,
            onTap: onDone,
          ),
        ],
      ),
    );
  }
}

/// Desenho leve e determinístico de QR estilizado reutilizando um único [Paint].
class _StylizedPixQrPainter extends CustomPainter {
  final String seed;
  final Paint _cellPaint = Paint()..color = const Color(0xFF140B29);

  _StylizedPixQrPainter({required this.seed});

  static const int _gridSize = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _gridSize;
    final units = seed.isEmpty ? const [77, 75] : seed.codeUnits;

    for (var row = 0; row < _gridSize; row++) {
      for (var col = 0; col < _gridSize; col++) {
        final isFinder = _isFinderCell(row, col);
        final isData = !isFinder &&
            !_isFinderMargin(row, col) &&
            ((units[(row * _gridSize + col) % units.length] + row * 7 + col * 3) %
                    2 ==
                0);
        if (isFinder || isData) {
          canvas.drawRect(
            Rect.fromLTWH(col * cell, row * cell, cell - 0.4, cell - 0.4),
            _cellPaint,
          );
        }
      }
    }
  }

  bool _isFinderCell(int r, int c) {
    return _inFinderSquare(r, c, 0, 0) ||
        _inFinderSquare(r, c, 0, _gridSize - 3) ||
        _inFinderSquare(r, c, _gridSize - 3, 0);
  }

  bool _inFinderSquare(int r, int c, int top, int left) {
    if (r < top || r >= top + 3 || c < left || c >= left + 3) return false;
    final lr = r - top;
    final lc = c - left;
    return lr == 0 || lr == 2 || lc == 0 || lc == 2 || (lr == 1 && lc == 1);
  }

  bool _isFinderMargin(int r, int c) {
    return (r == 3 && c <= 3) ||
        (c == 3 && r <= 3) ||
        (r == 3 && c >= _gridSize - 4) ||
        (c == _gridSize - 4 && r <= 3) ||
        (r == _gridSize - 4 && c <= 3) ||
        (c == 3 && r >= _gridSize - 4);
  }

  @override
  bool shouldRepaint(covariant _StylizedPixQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}
