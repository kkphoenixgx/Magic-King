import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/services/payment_gateway.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/shop/components/payment_checkout_modal.dart';
import 'package:magic_king/screens/shop/components/shop_sub_filter_pills.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/screens/shop/shop_sceen.dart';

class _ControlledPaymentGateway implements IPaymentGateway {
  final SimulatedPaymentGateway _delegate = SimulatedPaymentGateway(
    simulatedLatency: Duration.zero,
  );
  Future<PaymentResult> Function(PaymentRequest request)? onCheckout;
  int checkoutCalls = 0;

  @override
  String generatePixCopyPasteCode(PaymentRequest request) =>
      _delegate.generatePixCopyPasteCode(request);

  @override
  Future<PaymentResult> checkout(PaymentRequest request) {
    checkoutCalls++;
    final handler = onCheckout;
    if (handler != null) {
      return handler(request);
    }
    return _delegate.checkout(request);
  }
}

Widget _buildLandscapeHarness(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(home: child),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    AppServices.resetForTesting(
      wallet: WalletService(),
      paymentGateway: SimulatedPaymentGateway(
        simulatedLatency: Duration.zero,
      ),
    );
  });

  group('ShopService & ShopSceen (Loja Real · landscape 915×412)', () {
    test(
      'ShopService filtra categorias, memoiza lista, compra item, equipa no Wardrobe e converte Dimas',
      () {
        final wallet = WalletService();
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final IShopService service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        expect(service.activeCategory, ShopCategory.skins);
        final initialFiltered = service.filteredItems;
        expect(initialFiltered.length, 6);
        // Memoização P2.2: mesma referência enquanto filtros não mudam
        expect(identical(service.filteredItems, initialFiltered), isTrue);
        expect(service.selectedItem?.id, 'verso_noite_real');
        expect(service.dimasBalance, 340);

        // Compra Verso Noite Real (180 Dimas -> sobram 160)
        expect(service.purchaseOrEquipSelected(), isTrue);
        expect(service.dimasBalance, 160);
        expect(wallet.diamonds, 160);
        expect(service.selectedItem?.isOwned, isTrue);

        // Equipa o item adquirido
        expect(service.purchaseOrEquipSelected(), isTrue);
        expect(service.selectedItem?.isEquipped, isTrue);

        // Tenta comprar item caro sem saldo suficiente (Brasão Clássico 300 Dimas)
        service.selectItem('brasao_classico');
        expect(service.purchaseOrEquipSelected(), isFalse);
        expect(service.lastFeedback?.isError, isTrue);

        // Aba Dimas lista 4 pacotes BRL + 3 pacotes de conversão Dimas -> Moedas
        service.selectCategory(ShopCategory.dimas);
        expect(service.filteredItems.length, 7);

        // Converte 50 Dimas em 1.000 Moedas
        service.selectItem('coins_conv_1000');
        expect(service.purchaseOrEquipSelected(), isTrue);
        expect(service.dimasBalance, 110);
        expect(service.coinsBalance, 5850);
        expect(wallet.diamonds, 110);
        expect(wallet.coins, 5850);
        expect(service.lastFeedback?.message, '+1.000 Moedas convertidas!');

        // Wardrobe inclui o item recém-comprado
        service.selectCategory(ShopCategory.wardrobe);
        expect(
          service.filteredItems.any((i) => i.id == 'verso_noite_real'),
          isTrue,
        );
      },
    );

    test(
      'ShopService processa compra real via Pix e credita Diamantes + bônus na IWalletService',
      () async {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final IShopService service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        service.selectItem('dimas_pack_350');
        final selected = service.selectedItem!;
        expect(selected.realPriceBrl, 14.90);
        expect(selected.totalGrantedDimas, 385);

        final pixCode = service.generatePixCodeForSelected(PaymentMethod.pix);
        expect(pixCode, contains('BR.GOV.BCB.PIX'));
        expect(pixCode, contains('14.90'));

        final result = await service.purchaseRealMoneyPack(
          item: selected,
          method: PaymentMethod.pix,
        );

        expect(result, isA<PaymentApproved>());
        final approved = result as PaymentApproved;
        expect(approved.totalDiamondsGranted, 385);
        expect(service.lastReceipt?.receiptCode, approved.receiptCode);
        expect(service.isProcessingPayment, isFalse);
        expect(wallet.diamonds, 340 + 385);
        expect(service.dimasBalance, 725);
        expect(wallet.transactions.first.paymentMethodLabel, 'Pix');
      },
    );

    test(
      'ShopService retorna PaymentFailed no Cartão sem dados sem alterar saldo da carteira',
      () async {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final IShopService service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        final pack = service.selectedItem!;

        // Sem nome do titular
        final missingHolder = await service.purchaseRealMoneyPack(
          item: pack,
          method: PaymentMethod.creditCard,
          cardHolderName: '',
          cardLast4: '',
        );
        expect(missingHolder, isA<PaymentFailed>());
        expect(
          (missingHolder as PaymentFailed).errorMessage,
          contains('titular'),
        );
        expect(wallet.diamonds, 340);

        // Com nome mas sem 4 dígitos válidos
        final invalidLast4 = await service.purchaseRealMoneyPack(
          item: pack,
          method: PaymentMethod.creditCard,
          cardHolderName: 'Maria Silva',
          cardLast4: '12',
        );
        expect(invalidLast4, isA<PaymentFailed>());
        expect(
          (invalidLast4 as PaymentFailed).errorMessage,
          contains('4 últimos dígitos'),
        );
        expect(wallet.diamonds, 340);
      },
    );

    testWidgets(
      'renderiza Loja Real sem overflow e opera filtros, Girar, compra e Wardrobe',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService();
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final service = ShopService(wallet: wallet, paymentGateway: gateway);
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(ShopSceen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 450));

        expect(find.text('Loja Real'), findsOneWidget);
        expect(find.text('Skins'), findsOneWidget);
        expect(find.text('Packs'), findsOneWidget);
        expect(find.text('Wardrobe'), findsOneWidget);
        expect(find.text('Dimas'), findsOneWidget);
        expect(find.text('Verso Noite Real'), findsNWidgets(2));
        expect(find.text('Coroa Astral'), findsOneWidget);
        expect(find.text('Pacote Fênix ×5'), findsOneWidget);
        expect(find.text('Onda Safira Viva'), findsOneWidget);
        expect(find.text('DUB Estelar'), findsOneWidget);
        expect(find.text('Brasão Clássico'), findsOneWidget);
        expect(find.text('COMPRAR'), findsOneWidget);

        // Aciona Girar no preview ao vivo
        await tester.tap(find.text('Girar'));
        await tester.pump(const Duration(milliseconds: 520));
        expect(service.isPreviewRotated, isTrue);

        // Compra Verso Noite Real -> CTA muda para EQUIPAR -> EQUIPADO
        await tester.tap(find.text('COMPRAR'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('160'), findsOneWidget);
        expect(find.text('EQUIPAR'), findsOneWidget);

        await tester.tap(find.text('EQUIPAR'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('EQUIPADO'), findsOneWidget);

        // Filtra sub-categoria Ondas
        await tester.tap(find.text('Ondas'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Onda Safira Viva'), findsNWidgets(2));
        expect(find.text('Coroa Astral'), findsNothing);

        // Abre Wardrobe
        await tester.tap(find.text('Wardrobe'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('Verso Noite Real'), findsWidgets);
      },
    );

    testWidgets(
      'fluxo completo de PaymentCheckoutModal (Pix aprovado, erro no Cartão e conversão Dimas → Moedas)',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(
            ShopSceen(
              service: service,
              initialCategory: ShopCategory.dimas,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 450));

        // Pacotes em BRL e badge de conversão visíveis
        expect(find.text('100 Dimas'), findsNWidgets(2));
        expect(find.text('R\$ 4,90'), findsNWidgets(2));
        expect(find.text('Bolsa de 1.000 Moedas'), findsOneWidget);
        expect(find.text('Dimas → Moedas'), findsWidgets);

        // Abre checkout do pacote 100 Dimas (R$ 4,90)
        await tester.tap(find.text('COMPRAR'));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('CHECKOUT DE RECARGA'), findsOneWidget);
        expect(find.text('Pix Copia e Cola'), findsOneWidget);
        expect(find.text('Copiar Pix'), findsOneWidget);
        expect(find.text('CONFIRMAR PIX'), findsOneWidget);

        // Valida erro no Cartão sem preencher os campos
        await tester.tap(find.text('Cartão'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('PAGAR COM CARTÃO'), findsOneWidget);

        await tester.tap(find.text('PAGAR COM CARTÃO'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          find.descendant(
            of: find.byType(PaymentCheckoutModal),
            matching: find.text('Informe o nome do titular do cartão.'),
          ),
          findsOneWidget,
        );
        expect(wallet.diamonds, 340);

        // Volta para Pix e conclui pagamento aprovado
        await tester.tap(find.text('Pix'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text('CONFIRMAR PIX'));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Pagamento aprovado!'), findsOneWidget);
        expect(find.text('+100 Dimas creditados'), findsOneWidget);
        expect(wallet.diamonds, 440);

        await tester.tap(find.text('CONCLUIR'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('440'), findsOneWidget);

        // Converte 50 Dimas -> 1.000 Moedas e verifica ambos os saldos na UI
        await tester.tap(find.text('Bolsa de 1.000 Moedas'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.text('CONVERTER'), findsOneWidget);

        await tester.tap(find.text('CONVERTER'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(wallet.diamonds, 390);
        expect(wallet.coins, 5850);
        expect(find.text('390'), findsOneWidget);
        expect(find.text('5.850'), findsOneWidget);
        expect(find.text('+1.000 Moedas convertidas!'), findsOneWidget);
      },
    );

    testWidgets(
      'PaymentCheckoutModal adapta-se sem overflow com teclado aberto em landscape e pílula de moedas abre aba Dimas',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final service = ShopService(wallet: wallet, paymentGateway: gateway);
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(ShopSceen(service: service)),
        );
        await tester.pump(const Duration(milliseconds: 350));

        // Tocar na pílula de Moedas (4.850) alterna para ShopCategory.dimas
        expect(service.activeCategory, ShopCategory.skins);
        await tester.tap(find.text('4.850'));
        await tester.pump(const Duration(milliseconds: 220));
        expect(service.activeCategory, ShopCategory.dimas);

        // Abre checkout com teclado virtual simulado (viewInsets.bottom = 170)
        await tester.tap(find.text('COMPRAR'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.text('Cartão'));
        await tester.pump(const Duration(milliseconds: 200));

        tester.view.viewInsets = const FakeViewPadding(bottom: 170);
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.text('Nome no cartão'), findsOneWidget);
        expect(find.text('•••• •••• •••• ••••'), findsOneWidget);
      },
    );

    test(
      'R2: double-submit concorrente no ShopService dispara gateway apenas uma vez e credita saldo uma única vez',
      () async {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final completer = Completer<PaymentResult>();
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (_) => completer.future;
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        final pack = service.filteredItems.first;
        final firstFuture = service.purchaseRealMoneyPack(
          item: pack,
          method: PaymentMethod.pix,
        );
        expect(service.isProcessingPayment, isTrue);

        // Segunda submissão concorrente é bloqueada imediatamente.
        final secondResult = await service.purchaseRealMoneyPack(
          item: pack,
          method: PaymentMethod.pix,
        );
        expect(secondResult, isA<PaymentFailed>());
        expect(gateway.checkoutCalls, 1);

        completer.complete(
          PaymentApproved(
            transactionId: 'MK-PIX-0001',
            receiptCode: 'REC-PIX-0001',
            totalDiamondsGranted: pack.totalGrantedDimas,
            method: PaymentMethod.pix,
          ),
        );
        final firstResult = await firstFuture;

        expect(firstResult, isA<PaymentApproved>());
        expect(service.isProcessingPayment, isFalse);
        expect(wallet.diamonds, 340 + pack.totalGrantedDimas);
      },
    );

    test(
      'R2: exceção lançada por IPaymentGateway.checkout() retorna PaymentFailed sem alterar saldo',
      () async {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (_) async => throw StateError('Gateway offline');
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        final result = await service.purchaseRealMoneyPack(
          item: service.filteredItems.first,
          method: PaymentMethod.pix,
        );

        expect(result, isA<PaymentFailed>());
        expect(
          (result as PaymentFailed).errorMessage,
          contains('Gateway offline'),
        );
        expect(service.isProcessingPayment, isFalse);
        expect(service.lastFeedback?.isError, isTrue);
        expect(wallet.diamonds, 340);
      },
    );

    test(
      'R2: dispose de ShopService durante await checkout pendente aborta sem mutar estado ou carteira',
      () async {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final completer = Completer<PaymentResult>();
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (_) => completer.future;
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(wallet.dispose);

        var notificationsAfterDispose = 0;
        var disposed = false;
        service.addListener(() {
          if (disposed) notificationsAfterDispose++;
        });

        final future = service.purchaseRealMoneyPack(
          item: service.filteredItems.first,
          method: PaymentMethod.pix,
        );

        disposed = true;
        service.dispose();

        completer.complete(
          const PaymentApproved(
            transactionId: 'MK-PIX-9999',
            receiptCode: 'REC-PIX-9999',
            totalDiamondsGranted: 100,
            method: PaymentMethod.pix,
          ),
        );
        await future;

        expect(notificationsAfterDispose, 0);
        expect(wallet.diamonds, 340);
      },
    );

    test(
      'R2: purchaseOrEquipSelected emite 1 única notificação atômica (nunca saldo debitado com isOwned == false)',
      () {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final service = ShopService(
          wallet: wallet,
          paymentGateway: SimulatedPaymentGateway(
            simulatedLatency: Duration.zero,
          ),
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        var notifications = 0;
        var sawInconsistentState = false;
        service.addListener(() {
          notifications++;
          if (service.dimasBalance < 340 &&
              !(service.selectedItem?.isOwned ?? false)) {
            sawInconsistentState = true;
          }
        });

        expect(service.purchaseOrEquipSelected(), isTrue);
        expect(notifications, 1);
        expect(sawInconsistentState, isFalse);
        expect(service.dimasBalance, 160);
        expect(service.selectedItem?.isOwned, isTrue);
      },
    );

    test(
      'R2: claimDailyCoinBonus credita apenas uma vez (anti-exploit) e updateSearchQuery sincroniza selectedItem',
      () {
        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final service = ShopService(
          wallet: wallet,
          paymentGateway: SimulatedPaymentGateway(
            simulatedLatency: Duration.zero,
          ),
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        expect(service.dailyBonusClaimed, isFalse);
        service.claimDailyCoinBonus();
        expect(service.dailyBonusClaimed, isTrue);
        expect(service.coinsBalance, 5100);
        expect(wallet.coins, 5100);

        // Segunda tentativa não credita novamente.
        service.claimDailyCoinBonus();
        expect(service.coinsBalance, 5100);
        expect(wallet.coins, 5100);
        expect(service.lastFeedback?.message, contains('já foi coletado'));

        // updateSearchQuery mantém selectedItem coerente com os resultados filtrados.
        service.updateSearchQuery('Safira');
        expect(service.filteredItems.length, 1);
        expect(service.selectedItem?.id, 'onda_safira_viva');
      },
    );

    test(
      'R2: ShopService.dispose() não descarta AppServices.instance.wallet compartilhado',
      () {
        final sharedWallet = AppServices.instance.wallet;
        final service = ShopService();
        service.dispose();

        var listenerCalled = false;
        void listener() => listenerCalled = true;
        sharedWallet.addListener(listener);
        sharedWallet.creditCoins(100, reason: 'Teste pós-dispose da loja');
        sharedWallet.removeListener(listener);

        expect(listenerCalled, isTrue);
        expect(sharedWallet.coins, 4950);
      },
    );

    testWidgets(
      'R2: PaymentCheckoutModal bloqueia PopScope durante processamento, impede double-submit e trata dispose mid-checkout',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final completer = Completer<PaymentResult>();
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (_) => completer.future;
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        final pack = service.filteredItems.first;
        late BuildContext modalContext;

        await tester.pumpWidget(
          _buildLandscapeHarness(
            Builder(
              builder: (context) {
                modalContext = context;
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => showPaymentCheckoutModal(
                        context: context,
                        service: service,
                        item: pack,
                      ),
                      child: const Text('ABRIR'),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('ABRIR'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.byType(PaymentCheckoutModal), findsOneWidget);

        // Inicia pagamento (fica pendente no Completer).
        await tester.tap(find.text('CONFIRMAR PIX'));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Processando Pix...'), findsOneWidget);
        expect(gateway.checkoutCalls, 1);

        // PopScope deve impedir fechar o modal via Back/maybePop durante processamento.
        final popScope = tester.widget<PopScope>(find.byType(PopScope));
        expect(popScope.canPop, isFalse);
        await Navigator.of(modalContext).maybePop();
        await tester.pump();
        expect(find.byType(PaymentCheckoutModal), findsOneWidget);

        // Desmonta o modal durante checkout pendente e completa o future depois -> zero erro.
        await tester.pumpWidget(const SizedBox());
        completer.complete(
          PaymentApproved(
            transactionId: 'MK-PIX-0077',
            receiptCode: 'REC-PIX-0077',
            totalDiamondsGranted: pack.totalGrantedDimas,
            method: PaymentMethod.pix,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'R2: PaymentCheckoutModal com item != selectedItem gera Pix do widget.item, copia Pix e exibe erro quando gateway lança exceção',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // Intercepta chamadas de Clipboard para garantir ausência de erro de plataforma.
        String? copiedClipboardText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedClipboardText =
                (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
          }
          return null;
        });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (_) async => throw StateError('Servidor indisponível');
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        // selectedItem = dimas_pack_100 (R$ 4,90), mas abrimos modal para dimas_pack_2000 (R$ 69,90).
        service.selectItem('dimas_pack_100');
        final pack2000 = service.filteredItems.firstWhere(
          (i) => i.id == 'dimas_pack_2000',
        );
        final expectedPix = service.generatePixCodeForItem(pack2000);
        expect(expectedPix, contains('69.90'));
        expect(expectedPix, contains('2400'));

        await tester.pumpWidget(
          _buildLandscapeHarness(
            Scaffold(
              body: Center(
                child: PaymentCheckoutModal(
                  service: service,
                  item: pack2000,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));

        // Pix exibido corresponde exatamente ao widget.item (R$ 69,90), nunca ao selectedItem.
        expect(find.text(expectedPix), findsOneWidget);

        // Copiar Pix muda rótulo para 'Pix copiado!' e envia o código correto.
        await tester.tap(find.text('Copiar Pix'));
        await tester.pump();
        expect(find.text('Pix copiado!'), findsOneWidget);
        expect(copiedClipboardText, expectedPix);

        // Exceção do gateway exibe banner de erro, reseta isProcessingPayment e mantém saldo.
        await tester.tap(find.text('CONFIRMAR PIX'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(service.isProcessingPayment, isFalse);
        expect(find.textContaining('Servidor indisponível'), findsOneWidget);
        expect(wallet.diamonds, 340);
      },
    );

    testWidgets(
      'R2: PaymentCheckoutModal aprova Cartão, aprova Store IAP, trata PaymentCancelled e oculta sub-filtros em Dimas',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final wallet = WalletService(initialDiamonds: 340, initialCoins: 4850);
        var returnCancelled = false;
        final delegate = SimulatedPaymentGateway(
          simulatedLatency: Duration.zero,
        );
        final gateway = _ControlledPaymentGateway()
          ..onCheckout = (req) async {
            if (returnCancelled) {
              return const PaymentCancelled(
                reason: 'Compra cancelada pelo usuário.',
              );
            }
            return delegate.checkout(req);
          };
        final service = ShopService(
          wallet: wallet,
          paymentGateway: gateway,
          initialCategory: ShopCategory.dimas,
        );
        addTearDown(() {
          service.dispose();
          wallet.dispose();
        });

        await tester.pumpWidget(
          _buildLandscapeHarness(
            ShopSceen(
              service: service,
              initialCategory: ShopCategory.dimas,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));

        // Sub-filtros de skins ficam ocultos na aba Dimas.
        expect(find.byType(ShopSubFilterPills), findsNothing);

        // 1) Fluxo de PaymentCancelled no Pix.
        returnCancelled = true;
        await tester.tap(find.text('COMPRAR'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.text('CONFIRMAR PIX'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.descendant(
            of: find.byType(PaymentCheckoutModal),
            matching: find.text('Compra cancelada pelo usuário.'),
          ),
          findsOneWidget,
        );
        expect(wallet.diamonds, 340);

        // 2) Fluxo de Cartão aprovado.
        returnCancelled = false;
        await tester.tap(find.text('Cartão'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('•••• •••• •••• ••••'), findsOneWidget);

        final textFields = find.descendant(
          of: find.byType(PaymentCheckoutModal),
          matching: find.byType(TextField),
        );
        await tester.enterText(textFields.at(0), 'MARIA SILVA');
        await tester.enterText(textFields.at(1), '4242');
        await tester.pump();
        expect(find.text('•••• •••• •••• 4242'), findsOneWidget);

        await tester.tap(find.text('PAGAR COM CARTÃO'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Pagamento aprovado!'), findsOneWidget);
        expect(wallet.diamonds, 440);

        await tester.tap(find.text('CONCLUIR'));
        await tester.pump(const Duration(milliseconds: 250));

        // 3) Fluxo de Store IAP aprovado.
        await tester.tap(find.text('COMPRAR'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.text('Loja App / IAP'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('CONFIRMAR NA LOJA'), findsOneWidget);

        await tester.tap(find.text('CONFIRMAR NA LOJA'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Pagamento aprovado!'), findsOneWidget);
        expect(wallet.diamonds, 540);

        await tester.tap(find.text('CONCLUIR'));
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('540'), findsOneWidget);
      },
    );
  });
}
