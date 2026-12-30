import 'package:flutter/foundation.dart';

/// Métodos de pagamento suportados no checkout da Loja Real.
enum PaymentMethod {
  pix(
    label: 'Pix',
    subtitle: 'Aprovação instantânea via copia e cola',
    badge: 'INSTANTÂNEO',
  ),
  creditCard(
    label: 'Cartão de Crédito',
    subtitle: 'Crédito nacional e internacional',
    badge: 'ATÉ 3×',
  ),
  storeIap(
    label: 'Loja Oficial',
    subtitle: 'Google Play / App Store',
    badge: 'NATIVO',
  );

  final String label;
  final String subtitle;
  final String badge;

  const PaymentMethod({
    required this.label,
    required this.subtitle,
    required this.badge,
  });
}

/// Dados imutáveis da solicitação de compra enviada ao gateway de pagamento.
@immutable
class PaymentRequest {
  final String packageId;
  final String packageName;
  final double priceBrl;
  final int diamondsAmount;
  final int bonusDiamonds;
  final PaymentMethod method;
  final String? cardLast4;
  final String? cardHolderName;
  final String? pixPayerKey;

  const PaymentRequest({
    required this.packageId,
    required this.packageName,
    required this.priceBrl,
    required this.diamondsAmount,
    this.bonusDiamonds = 0,
    required this.method,
    this.cardLast4,
    this.cardHolderName,
    this.pixPayerKey,
  });

  /// Total de diamantes concedidos (base + bônus).
  int get totalDiamonds => diamondsAmount + bonusDiamonds;

  /// Preço formatado em Real brasileiro (ex.: `R$ 19,90`).
  String get formattedPriceBrl =>
      'R\$ ${priceBrl.toStringAsFixed(2).replaceAll('.', ',')}';
}

/// Resultado tipado e exaustivo de uma tentativa de checkout.
sealed class PaymentResult {
  const PaymentResult();
}

/// Pagamento aprovado com identificador de transação e recibo.
final class PaymentApproved extends PaymentResult {
  final String transactionId;
  final String receiptCode;
  final int totalDiamondsGranted;
  final PaymentMethod? method;
  final DateTime? approvedAt;

  const PaymentApproved({
    required this.transactionId,
    required this.receiptCode,
    required this.totalDiamondsGranted,
    this.method,
    this.approvedAt,
  });
}

/// Pagamento cancelado voluntariamente antes da confirmação.
final class PaymentCancelled extends PaymentResult {
  final String reason;

  const PaymentCancelled({required this.reason});
}

/// Pagamento recusado por validação ou erro de processamento.
final class PaymentFailed extends PaymentResult {
  final String errorMessage;

  const PaymentFailed({required this.errorMessage});
}

/// Contrato explícito do gateway de pagamentos do Magic King.
abstract interface class IPaymentGateway {
  String generatePixCopyPasteCode(PaymentRequest request);
  Future<PaymentResult> checkout(PaymentRequest request);
}

/// Implementação simulada (Fase 1) do gateway de pagamento com validação local.
class SimulatedPaymentGateway implements IPaymentGateway {
  static final RegExp _fourDigitsPattern = RegExp(r'^\d{4}$');
  static const int _maxPixPayerTagLength = 60;
  static const int _maxEmvFieldLength = 99;

  final Duration simulatedLatency;
  final DateTime Function() _clock;
  int _sequence = 0;

  SimulatedPaymentGateway({
    this.simulatedLatency = const Duration(milliseconds: 350),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  bool _isValidRequest(PaymentRequest request) {
    return request.packageId.trim().isNotEmpty &&
        request.priceBrl.isFinite &&
        request.priceBrl > 0 &&
        request.diamondsAmount > 0 &&
        request.bonusDiamonds >= 0 &&
        request.totalDiamonds > 0;
  }

  String _sanitizePayerTag(String? rawPayerKey) {
    final cleaned = (rawPayerKey ?? '')
        .replaceAll(RegExp(r'[\r\n]+'), '')
        .trim();
    if (cleaned.isEmpty) {
      return 'magic-king-pay@magicking.gg';
    }
    return cleaned.length > _maxPixPayerTagLength
        ? cleaned.substring(0, _maxPixPayerTagLength)
        : cleaned;
  }

  /// Gera um código Pix EMV-like determinístico para a solicitação informada.
  @override
  String generatePixCopyPasteCode(PaymentRequest request) {
    if (!_isValidRequest(request)) {
      return '';
    }

    final normalizedId = _sanitizeReference(request.packageId);
    final amountText = request.priceBrl.toStringAsFixed(2);
    final amountField = _emvField('54', amountText);
    final txRef = 'MK${normalizedId}D${request.totalDiamonds}';
    final truncatedRef = txRef.length > 25 ? txRef.substring(0, 25) : txRef;
    final additionalData = _emvField('62', _emvField('05', truncatedRef));
    final payerTag = _sanitizePayerTag(request.pixPayerKey);
    final merchantAccount = _emvField(
      '26',
      '${_emvField('00', 'BR.GOV.BCB.PIX')}${_emvField('01', payerTag)}',
    );
    final payloadWithoutCrc = '000201'
        '$merchantAccount'
        '52040000'
        '5303986'
        '$amountField'
        '5802BR'
        '5910MAGIC KING'
        '6009SAO PAULO'
        '$additionalData'
        '6304';
    final crc = _computeDeterministicChecksum(payloadWithoutCrc);
    return '$payloadWithoutCrc$crc';
  }

  /// Processa o checkout de acordo com o método selecionado na requisição.
  @override
  Future<PaymentResult> checkout(PaymentRequest request) async {
    if (!_isValidRequest(request)) {
      return const PaymentFailed(
        errorMessage: 'Pacote de diamantes inválido para pagamento.',
      );
    }

    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    return switch (request.method) {
      PaymentMethod.creditCard => _processCreditCard(request),
      PaymentMethod.pix => _processPix(request),
      PaymentMethod.storeIap => _processStoreIap(request),
    };
  }

  PaymentResult _processCreditCard(PaymentRequest request) {
    final holder = request.cardHolderName?.trim() ?? '';
    if (holder.isEmpty) {
      return const PaymentFailed(
        errorMessage: 'Informe o nome do titular do cartão.',
      );
    }

    final last4 = request.cardLast4 ?? '';
    if (!_fourDigitsPattern.hasMatch(last4)) {
      return const PaymentFailed(
        errorMessage: 'Informe os 4 últimos dígitos válidos do cartão.',
      );
    }

    return _approve(
      request: request,
      methodTag: 'CARD',
      receiptSuffix: last4,
    );
  }

  PaymentResult _processPix(PaymentRequest request) {
    final pixCode = generatePixCopyPasteCode(request);
    if (pixCode.length < 4) {
      return const PaymentFailed(
        errorMessage: 'Não foi possível gerar o código Pix para o pacote.',
      );
    }
    final checksumSuffix = pixCode.substring(pixCode.length - 4);
    return _approve(
      request: request,
      methodTag: 'PIX',
      receiptSuffix: checksumSuffix,
    );
  }

  PaymentResult _processStoreIap(PaymentRequest request) {
    return _approve(
      request: request,
      methodTag: 'IAP',
      receiptSuffix: _sanitizeReference(request.packageId),
    );
  }

  PaymentApproved _approve({
    required PaymentRequest request,
    required String methodTag,
    required String receiptSuffix,
  }) {
    _sequence += 1;
    final paddedSeq = _sequence.toString().padLeft(4, '0');
    final suffix = receiptSuffix.length > 6
        ? receiptSuffix.substring(0, 6)
        : receiptSuffix;
    return PaymentApproved(
      transactionId: 'MK-$methodTag-$paddedSeq',
      receiptCode: 'REC-$methodTag-$paddedSeq-$suffix',
      totalDiamondsGranted: request.totalDiamonds,
      method: request.method,
      approvedAt: _clock(),
    );
  }

  String _emvField(String id, String value) {
    final bounded = value.length > _maxEmvFieldLength
        ? value.substring(0, _maxEmvFieldLength)
        : value;
    final length = bounded.length.toString().padLeft(2, '0');
    return '$id$length$bounded';
  }

  String _sanitizeReference(String raw) {
    final sanitized = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    return sanitized.isEmpty ? 'PKG' : sanitized;
  }

  String _computeDeterministicChecksum(String input) {
    var crc = 0xFFFF;
    for (final unit in input.codeUnits) {
      crc ^= unit << 8;
      for (var bit = 0; bit < 8; bit++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
