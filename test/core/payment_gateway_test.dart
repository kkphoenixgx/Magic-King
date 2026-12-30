import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/services/payment_gateway.dart';

/// Valida a estrutura TLV (Tag-2 / Length-2 / Value-N) de um payload Pix EMV.
Map<String, String> _parseEmvTlv(String payload) {
  final fields = <String, String>{};
  var cursor = 0;
  while (cursor < payload.length) {
    expect(
      cursor + 4,
      lessThanOrEqualTo(payload.length),
      reason: 'Cabeçalho TLV truncado na posição $cursor',
    );
    final tag = payload.substring(cursor, cursor + 2);
    final lenStr = payload.substring(cursor + 2, cursor + 4);
    final length = int.tryParse(lenStr);
    expect(
      length,
      isNotNull,
      reason: 'Comprimento TLV inválido "$lenStr" para tag $tag',
    );
    final valueStart = cursor + 4;
    final valueEnd = valueStart + length!;
    expect(
      valueEnd,
      lessThanOrEqualTo(payload.length),
      reason: 'Valor TLV excede tamanho do payload na tag $tag',
    );
    fields[tag] = payload.substring(valueStart, valueEnd);
    cursor = valueEnd;
  }
  expect(cursor, payload.length);
  return fields;
}

void main() {
  group('SimulatedPaymentGateway', () {
    late SimulatedPaymentGateway gateway;
    final fixedNow = DateTime.utc(2026, 5, 10, 14, 30);

    setUp(() {
      gateway = SimulatedPaymentGateway(
        simulatedLatency: Duration.zero,
        clock: () => fixedNow,
      );
    });

    test('rejeita valores inválidos de preço, diamantes, bônus e packageId',
        () async {
      final invalidRequests = <PaymentRequest>[
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Zero',
          priceBrl: 0,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Negativo',
          priceBrl: -19.90,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'NaN',
          priceBrl: double.nan,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Infinity',
          priceBrl: double.infinity,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'NegInfinity',
          priceBrl: double.negativeInfinity,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Sem diamantes',
          priceBrl: 19.90,
          diamondsAmount: 0,
          bonusDiamonds: 50,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Diamantes negativos',
          priceBrl: 19.90,
          diamondsAmount: -10,
          bonusDiamonds: 50,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: 'pkg-1',
          packageName: 'Bônus negativo',
          priceBrl: 19.90,
          diamondsAmount: 100,
          bonusDiamonds: -5,
          method: PaymentMethod.pix,
        ),
        const PaymentRequest(
          packageId: '   ',
          packageName: 'ID vazio',
          priceBrl: 19.90,
          diamondsAmount: 100,
          method: PaymentMethod.pix,
        ),
      ];

      for (final request in invalidRequests) {
        final pixCode = gateway.generatePixCopyPasteCode(request);
        expect(pixCode, isEmpty);
        expect(pixCode.contains('NaN'), isFalse);
        expect(pixCode.contains('Infinity'), isFalse);

        final result = await gateway.checkout(request);
        expect(result, isA<PaymentFailed>());
      }
    });

    test('valida cartão de crédito rejeitando titular vazio ou last4 inválido',
        () async {
      final invalidCardRequests = <PaymentRequest>[
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: '   ',
          cardLast4: '4242',
        ),
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Ana Clara',
          cardLast4: '12a4',
        ),
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Ana Clara',
          cardLast4: ' 4242 ',
        ),
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Ana Clara',
          cardLast4: '42 4',
        ),
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Ana Clara',
          cardLast4: '424',
        ),
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Ana Clara',
          cardLast4: '42421',
        ),
      ];

      for (final req in invalidCardRequests) {
        final result = await gateway.checkout(req);
        expect(result, isA<PaymentFailed>());
      }

      final validResult = await gateway.checkout(
        const PaymentRequest(
          packageId: 'pkg-card',
          packageName: 'Baú',
          priceBrl: 29.90,
          diamondsAmount: 300,
          bonusDiamonds: 45,
          method: PaymentMethod.creditCard,
          cardHolderName: '  Ana Clara  ',
          cardLast4: '4242',
        ),
      );

      expect(validResult, isA<PaymentApproved>());
      final approved = validResult as PaymentApproved;
      expect(approved.transactionId, 'MK-CARD-0001');
      expect(approved.receiptCode, 'REC-CARD-0001-4242');
      expect(approved.totalDiamondsGranted, 345);
      expect(approved.method, PaymentMethod.creditCard);
      expect(approved.approvedAt, fixedNow);
    });

    test('aprova checkout via storeIap com recibo e contagem corretos',
        () async {
      final result = await gateway.checkout(
        const PaymentRequest(
          packageId: 'pack_emerald_500',
          packageName: 'Esmeralda',
          priceBrl: 49.90,
          diamondsAmount: 500,
          bonusDiamonds: 100,
          method: PaymentMethod.storeIap,
        ),
      );

      expect(result, isA<PaymentApproved>());
      final approved = result as PaymentApproved;
      expect(approved.transactionId, 'MK-IAP-0001');
      expect(approved.receiptCode, 'REC-IAP-0001-PACKEM');
      expect(approved.totalDiamondsGranted, 600);
      expect(approved.method, PaymentMethod.storeIap);
      expect(approved.approvedAt, fixedNow);
    });

    test('gera Pix determinístico e mantém TLV válido para pixPayerKey > 80 chars',
        () async {
      final longKey = '${'usuario-muito-longo-' * 5}\r\nchave-extra@magicking.gg';
      expect(longKey.length, greaterThan(80));

      final request = PaymentRequest(
        packageId: 'pkg-pix-01',
        packageName: 'Saco de Gemas',
        priceBrl: 19.90,
        diamondsAmount: 180,
        bonusDiamonds: 20,
        method: PaymentMethod.pix,
        pixPayerKey: longKey,
      );

      final code1 = gateway.generatePixCopyPasteCode(request);
      final code2 = gateway.generatePixCopyPasteCode(request);

      expect(code1, isNotEmpty);
      expect(code1, equals(code2));
      expect(code1.contains('\r'), isFalse);
      expect(code1.contains('\n'), isFalse);

      final topLevel = _parseEmvTlv(code1);
      expect(topLevel['00'], '01');
      expect(topLevel['54'], '19.90');
      expect(topLevel['63'], hasLength(4));

      final merchantAccount = topLevel['26']!;
      expect(merchantAccount.length, lessThanOrEqualTo(99));

      final subFields = _parseEmvTlv(merchantAccount);
      expect(subFields['00'], 'BR.GOV.BCB.PIX');
      expect(subFields['01']!.length, lessThanOrEqualTo(60));

      final checkoutResult = await gateway.checkout(request);
      expect(checkoutResult, isA<PaymentApproved>());
      final approved = checkoutResult as PaymentApproved;
      expect(approved.method, PaymentMethod.pix);
      expect(approved.totalDiamondsGranted, 200);
      expect(approved.receiptCode.endsWith(topLevel['63']!), isTrue);
    });
  });
}
