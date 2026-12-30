import 'package:flutter/foundation.dart';

/// Registro imutável de uma movimentação financeira da carteira do jogador.
@immutable
class WalletTransaction {
  final String id;
  final String title;
  final int diamondsDelta;
  final int coinsDelta;
  final DateTime timestamp;
  final String? paymentMethodLabel;

  const WalletTransaction({
    required this.id,
    required this.title,
    this.diamondsDelta = 0,
    this.coinsDelta = 0,
    required this.timestamp,
    this.paymentMethodLabel,
  });
}

/// Contrato explícito do serviço compartilhado de carteira (Diamantes e Moedas).
abstract interface class IWalletService implements Listenable {
  int get diamonds;
  int get coins;
  List<WalletTransaction> get transactions;

  bool canAffordDiamonds(int amount);
  bool canAffordCoins(int amount);

  void creditDiamonds(
    int amount, {
    required String reason,
    String? paymentMethodLabel,
  });

  bool debitDiamonds(int amount, {required String reason});

  void creditCoins(int amount, {required String reason});

  bool debitCoins(int amount, {required String reason});

  bool convertDiamondsToCoins({
    required int diamondsCost,
    required int coinsGranted,
    String reason = 'Conversão de Diamantes em Moedas',
  });

  String formatNumber(int value);

  void dispose();
}

/// Implementação em memória (Fase 1) da carteira central do Magic King.
class WalletService extends ChangeNotifier implements IWalletService {
  static const int defaultInitialDiamonds = 340;
  static const int defaultInitialCoins = 4850;
  static const int maxSafeBalance = 999999999;

  final DateTime Function() _clock;
  final List<WalletTransaction> _transactions;

  int _diamonds;
  int _coins;
  int _transactionSequence;
  bool _isDisposed = false;

  WalletService({
    int initialDiamonds = defaultInitialDiamonds,
    int initialCoins = defaultInitialCoins,
    List<WalletTransaction>? initialTransactions,
    DateTime Function()? clock,
  })  : _diamonds = initialDiamonds.clamp(0, maxSafeBalance),
        _coins = initialCoins.clamp(0, maxSafeBalance),
        _transactions = List<WalletTransaction>.from(
          initialTransactions ?? const <WalletTransaction>[],
        ),
        _transactionSequence = _resolveInitialSequence(
          initialTransactions ?? const <WalletTransaction>[],
        ),
        _clock = clock ?? DateTime.now;

  static int _resolveInitialSequence(List<WalletTransaction> transactions) {
    var sequence = transactions.length;
    for (final tx in transactions) {
      if (tx.id.startsWith('tx-')) {
        final parsed = int.tryParse(tx.id.substring(3));
        if (parsed != null && parsed > sequence) {
          sequence = parsed;
        }
      }
    }
    return sequence;
  }

  @override
  int get diamonds => _diamonds;

  @override
  int get coins => _coins;

  @override
  List<WalletTransaction> get transactions =>
      List<WalletTransaction>.unmodifiable(_transactions);

  @override
  bool canAffordDiamonds(int amount) => amount > 0 && _diamonds >= amount;

  @override
  bool canAffordCoins(int amount) => amount > 0 && _coins >= amount;

  /// Credita diamantes na carteira e registra a transação no histórico.
  @override
  void creditDiamonds(
    int amount, {
    required String reason,
    String? paymentMethodLabel,
  }) {
    if (_isDisposed || amount <= 0) return;
    final headroom = maxSafeBalance - _diamonds;
    if (headroom <= 0) return;
    final applied = amount > headroom ? headroom : amount;
    _diamonds += applied;
    _recordTransaction(
      title: reason,
      diamondsDelta: applied,
      paymentMethodLabel: paymentMethodLabel,
    );
    notifyListeners();
  }

  /// Debita diamantes caso haja saldo suficiente; retorna `false` se inválido.
  @override
  bool debitDiamonds(int amount, {required String reason}) {
    if (_isDisposed || !canAffordDiamonds(amount)) return false;
    _diamonds -= amount;
    _recordTransaction(
      title: reason,
      diamondsDelta: -amount,
    );
    notifyListeners();
    return true;
  }

  /// Credita moedas na carteira e registra a transação no histórico.
  @override
  void creditCoins(int amount, {required String reason}) {
    if (_isDisposed || amount <= 0) return;
    final headroom = maxSafeBalance - _coins;
    if (headroom <= 0) return;
    final applied = amount > headroom ? headroom : amount;
    _coins += applied;
    _recordTransaction(
      title: reason,
      coinsDelta: applied,
    );
    notifyListeners();
  }

  /// Debita moedas caso haja saldo suficiente; retorna `false` se inválido.
  @override
  bool debitCoins(int amount, {required String reason}) {
    if (_isDisposed || !canAffordCoins(amount)) return false;
    _coins -= amount;
    _recordTransaction(
      title: reason,
      coinsDelta: -amount,
    );
    notifyListeners();
    return true;
  }

  /// Converte diamantes em moedas em uma única operação atômica.
  @override
  bool convertDiamondsToCoins({
    required int diamondsCost,
    required int coinsGranted,
    String reason = 'Conversão de Diamantes em Moedas',
  }) {
    if (_isDisposed ||
        diamondsCost <= 0 ||
        coinsGranted <= 0 ||
        !canAffordDiamonds(diamondsCost) ||
        coinsGranted > maxSafeBalance - _coins) {
      return false;
    }
    _diamonds -= diamondsCost;
    _coins += coinsGranted;
    _recordTransaction(
      title: reason,
      diamondsDelta: -diamondsCost,
      coinsDelta: coinsGranted,
    );
    notifyListeners();
    return true;
  }

  /// Formata inteiros com separador de milhar em ponto (`4850` -> `'4.850'`).
  @override
  String formatNumber(int value) {
    final isNegative = value < 0;
    final raw = value.toString();
    final digits = isNegative ? raw.substring(1) : raw;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return isNegative ? '-$buffer' : buffer.toString();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    super.dispose();
  }

  void _recordTransaction({
    required String title,
    int diamondsDelta = 0,
    int coinsDelta = 0,
    String? paymentMethodLabel,
  }) {
    _transactionSequence += 1;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx-$_transactionSequence',
        title: title,
        diamondsDelta: diamondsDelta,
        coinsDelta: coinsDelta,
        timestamp: _clock(),
        paymentMethodLabel: paymentMethodLabel,
      ),
    );
  }
}
