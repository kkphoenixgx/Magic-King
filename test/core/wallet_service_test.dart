import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/services/wallet_service.dart';

void main() {
  group('WalletService', () {
    test('clampa saldos iniciais negativos e acima do teto seguro', () {
      final lowWallet = WalletService(
        initialDiamonds: -50,
        initialCoins: -100,
      );
      addTearDown(lowWallet.dispose);

      expect(lowWallet.diamonds, 0);
      expect(lowWallet.coins, 0);

      final highWallet = WalletService(
        initialDiamonds: WalletService.maxSafeBalance + 5000,
        initialCoins: WalletService.maxSafeBalance + 9000,
      );
      addTearDown(highWallet.dispose);

      expect(highWallet.diamonds, WalletService.maxSafeBalance);
      expect(highWallet.coins, WalletService.maxSafeBalance);
    });

    test('ignora valores zero e negativos mantendo consistência com canAfford', () {
      final wallet = WalletService(initialDiamonds: 100, initialCoins: 500);
      addTearDown(wallet.dispose);

      var notifications = 0;
      wallet.addListener(() => notifications++);

      expect(wallet.canAffordDiamonds(0), isFalse);
      expect(wallet.canAffordDiamonds(-10), isFalse);
      expect(wallet.canAffordDiamonds(100), isTrue);
      expect(wallet.canAffordDiamonds(101), isFalse);

      expect(wallet.canAffordCoins(0), isFalse);
      expect(wallet.canAffordCoins(-1), isFalse);
      expect(wallet.canAffordCoins(500), isTrue);
      expect(wallet.canAffordCoins(501), isFalse);

      wallet.creditDiamonds(0, reason: 'zero');
      wallet.creditDiamonds(-20, reason: 'negativo');
      wallet.creditCoins(0, reason: 'zero');
      wallet.creditCoins(-5, reason: 'negativo');

      expect(wallet.debitDiamonds(0, reason: 'zero'), isFalse);
      expect(wallet.debitDiamonds(-10, reason: 'negativo'), isFalse);
      expect(wallet.debitDiamonds(200, reason: 'insuficiente'), isFalse);

      expect(wallet.debitCoins(0, reason: 'zero'), isFalse);
      expect(wallet.debitCoins(-10, reason: 'negativo'), isFalse);
      expect(wallet.debitCoins(600, reason: 'insuficiente'), isFalse);

      expect(
        wallet.convertDiamondsToCoins(diamondsCost: 0, coinsGranted: 100),
        isFalse,
      );
      expect(
        wallet.convertDiamondsToCoins(diamondsCost: -5, coinsGranted: 100),
        isFalse,
      );
      expect(
        wallet.convertDiamondsToCoins(diamondsCost: 10, coinsGranted: 0),
        isFalse,
      );
      expect(
        wallet.convertDiamondsToCoins(diamondsCost: 10, coinsGranted: -50),
        isFalse,
      );
      expect(
        wallet.convertDiamondsToCoins(diamondsCost: 101, coinsGranted: 500),
        isFalse,
      );

      expect(wallet.diamonds, 100);
      expect(wallet.coins, 500);
      expect(wallet.transactions, isEmpty);
      expect(notifications, 0);
    });

    test('registra transações em ordem LIFO e expõe lista imutável', () {
      var tick = 0;
      final seedList = <WalletTransaction>[
        WalletTransaction(
          id: 'tx-1',
          title: 'Saldo Inicial',
          diamondsDelta: 50,
          timestamp: DateTime.utc(2026, 1, 1),
        ),
      ];
      final wallet = WalletService(
        initialDiamonds: 50,
        initialCoins: 100,
        initialTransactions: seedList,
        clock: () => DateTime.utc(2026, 1, 1, 0, ++tick),
      );
      addTearDown(wallet.dispose);

      // Mutar a lista original não afeta o estado interno.
      seedList.clear();
      expect(wallet.transactions, hasLength(1));

      // Lista retornada pelo getter é imutável.
      expect(
        () => wallet.transactions.add(
          WalletTransaction(
            id: 'hack',
            title: 'hack',
            timestamp: DateTime.utc(2026, 1, 1),
          ),
        ),
        throwsUnsupportedError,
      );

      wallet.creditDiamonds(20, reason: 'Pacote', paymentMethodLabel: 'Pix');
      wallet.debitCoins(40, reason: 'Skin');

      expect(wallet.transactions, hasLength(3));
      expect(wallet.transactions[0].title, 'Skin');
      expect(wallet.transactions[0].coinsDelta, -40);
      expect(wallet.transactions[1].title, 'Pacote');
      expect(wallet.transactions[1].diamondsDelta, 20);
      expect(wallet.transactions[1].paymentMethodLabel, 'Pix');
      expect(wallet.transactions[2].id, 'tx-1');
    });

    test('gera IDs únicos sem colisão quando há initialTransactions', () {
      final wallet = WalletService(
        initialDiamonds: 100,
        initialCoins: 100,
        initialTransactions: [
          WalletTransaction(
            id: 'tx-1',
            title: 'Seed 1',
            timestamp: DateTime.utc(2026, 1, 1),
          ),
          WalletTransaction(
            id: 'tx-2',
            title: 'Seed 2',
            timestamp: DateTime.utc(2026, 1, 2),
          ),
        ],
      );
      addTearDown(wallet.dispose);

      wallet.creditDiamonds(10, reason: 'Compra 1');
      wallet.creditCoins(25, reason: 'Recompensa');

      final ids = wallet.transactions.map((tx) => tx.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids, containsAll(['tx-1', 'tx-2', 'tx-3', 'tx-4']));
    });

    test('protege contra integer overflow em créditos e conversões', () {
      final wallet = WalletService(
        initialDiamonds: WalletService.maxSafeBalance - 10,
        initialCoins: WalletService.maxSafeBalance - 50,
      );
      addTearDown(wallet.dispose);

      var notifications = 0;
      wallet.addListener(() => notifications++);

      // Crédito gigante clampa no teto seguro sem wrap negativo.
      wallet.creditDiamonds(0x7fffffffffffffff, reason: 'Overflow Diamantes');
      expect(wallet.diamonds, WalletService.maxSafeBalance);
      expect(wallet.transactions.first.diamondsDelta, 10);
      expect(notifications, 1);

      // Crédito adicional já no teto é no-op.
      wallet.creditDiamonds(100, reason: 'No teto');
      expect(wallet.diamonds, WalletService.maxSafeBalance);
      expect(notifications, 1);

      // Conversão que ultrapassaria o teto de moedas é rejeitada atomicamente.
      final converted = wallet.convertDiamondsToCoins(
        diamondsCost: 5,
        coinsGranted: 100,
      );
      expect(converted, isFalse);
      expect(wallet.diamonds, WalletService.maxSafeBalance);
      expect(wallet.coins, WalletService.maxSafeBalance - 50);
      expect(notifications, 1);

      // Conversão dentro do teto funciona atomicamente.
      final exactConverted = wallet.convertDiamondsToCoins(
        diamondsCost: 5,
        coinsGranted: 50,
      );
      expect(exactConverted, isTrue);
      expect(wallet.diamonds, WalletService.maxSafeBalance - 5);
      expect(wallet.coins, WalletService.maxSafeBalance);
      expect(notifications, 2);

      // Crédito de moedas já no teto é no-op.
      wallet.creditCoins(0x7fffffffffffffff, reason: 'Overflow Moedas');
      expect(wallet.coins, WalletService.maxSafeBalance);
      expect(notifications, 2);
    });

    test('formatNumber formata positivos, zero, negativos e int.minValue', () {
      final wallet = WalletService();
      addTearDown(wallet.dispose);

      const intMinValue = -9223372036854775808;

      expect(wallet.formatNumber(0), '0');
      expect(wallet.formatNumber(999), '999');
      expect(wallet.formatNumber(1000), '1.000');
      expect(wallet.formatNumber(4850), '4.850');
      expect(wallet.formatNumber(1000000), '1.000.000');
      expect(wallet.formatNumber(-1), '-1');
      expect(wallet.formatNumber(-999), '-999');
      expect(wallet.formatNumber(-1000), '-1.000');
      expect(wallet.formatNumber(-4850000), '-4.850.000');
      expect(
        wallet.formatNumber(intMinValue),
        '-9.223.372.036.854.775.808',
      );
    });

    test('ignora mutações e notificações após dispose', () {
      final wallet = WalletService(initialDiamonds: 100, initialCoins: 200);
      var notifications = 0;
      wallet.addListener(() => notifications++);

      wallet.dispose();
      // Segundo dispose deve ser seguro.
      expect(wallet.dispose, returnsNormally);

      wallet.creditDiamonds(50, reason: 'Pós dispose');
      wallet.creditCoins(50, reason: 'Pós dispose');
      expect(wallet.debitDiamonds(10, reason: 'Pós dispose'), isFalse);
      expect(wallet.debitCoins(10, reason: 'Pós dispose'), isFalse);
      expect(
        wallet.convertDiamondsToCoins(diamondsCost: 10, coinsGranted: 50),
        isFalse,
      );

      expect(wallet.diamonds, 100);
      expect(wallet.coins, 200);
      expect(wallet.transactions, isEmpty);
      expect(notifications, 0);
    });
  });
}
