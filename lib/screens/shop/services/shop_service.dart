import 'package:flutter/material.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/services/payment_gateway.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Categorias principais da barra lateral da `Loja Real`.
enum ShopCategory {
  skins(
    label: 'Skins',
    icon: AppIcons.sparkles,
    iconColor: Color(0xFFFFFFFF),
  ),
  packs(
    label: 'Packs',
    icon: AppIcons.package,
    iconColor: Color(0xFF33E8B2),
  ),
  wardrobe(
    label: 'Wardrobe',
    icon: AppIcons.shirt,
    iconColor: Color(0xFF54C2FF),
  ),
  dimas(
    label: 'Dimas',
    icon: AppIcons.dima,
    iconColor: Color(0xFF7DD4FF),
  );

  final String label;
  final IconData icon;
  final Color iconColor;

  const ShopCategory({
    required this.label,
    required this.icon,
    required this.iconColor,
  });
}

/// Sub-filtros da barra superior da `Loja Real`.
enum ShopSubFilter {
  todas('Todas'),
  versos('Versos'),
  cartas('Cartas'),
  ondas('Ondas'),
  efeitos('Efeitos');

  final String label;

  const ShopSubFilter(this.label);
}

/// Moeda usada na precificação de um item da loja.
enum ShopCurrency {
  dimas,
  coins,
}

/// Tipo de representação visual do item no card e no palco de preview ao vivo.
enum ShopItemVisualKind {
  cardBack,
  assetImage,
  iconBox,
}

/// Modelo imutável de um item exibido na `Loja Real`.
@immutable
class ShopItem {
  final String id;
  final String name;
  final String tag;
  final String rarityLabel;
  final String description;
  final int price;
  final ShopCurrency currency;
  final ShopCategory category;
  final ShopSubFilter subFilter;
  final Color accentColor;
  final ShopItemVisualKind visualKind;
  final String? assetPath;
  final IconData? icon;
  final List<String> elementAssetPaths;
  final bool isOwned;
  final bool isEquipped;
  final int? grantedDimas;
  final double? realPriceBrl;
  final int? bonusDimas;
  final int? grantedCoins;

  const ShopItem({
    required this.id,
    required this.name,
    required this.tag,
    required this.rarityLabel,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.subFilter,
    required this.accentColor,
    required this.visualKind,
    this.assetPath,
    this.icon,
    this.elementAssetPaths = const [],
    this.isOwned = false,
    this.isEquipped = false,
    this.grantedDimas,
    this.realPriceBrl,
    this.bonusDimas,
    this.grantedCoins,
  });

  /// Indica se o item é um pacote de Diamantes comprado em dinheiro real (BRL).
  bool get isRealMoneyPack => realPriceBrl != null;

  /// Indica se o item converte Diamantes da carteira em Moedas.
  bool get isCoinConversionPack => grantedCoins != null;

  /// Total de Diamantes concedidos pelo pacote (base + bônus).
  int get totalGrantedDimas => (grantedDimas ?? 0) + (bonusDimas ?? 0);

  /// Preço formatado em Real brasileiro (ex.: `R$ 14,90`) quando aplicável.
  String? get formattedRealPriceBrl {
    final priceBrl = realPriceBrl;
    if (priceBrl == null) return null;
    return 'R\$ ${priceBrl.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  ShopItem copyWith({
    bool? isOwned,
    bool? isEquipped,
  }) {
    return ShopItem(
      id: id,
      name: name,
      tag: tag,
      rarityLabel: rarityLabel,
      description: description,
      price: price,
      currency: currency,
      category: category,
      subFilter: subFilter,
      accentColor: accentColor,
      visualKind: visualKind,
      assetPath: assetPath,
      icon: icon,
      elementAssetPaths: elementAssetPaths,
      isOwned: isOwned ?? this.isOwned,
      isEquipped: isEquipped ?? this.isEquipped,
      grantedDimas: grantedDimas,
      realPriceBrl: realPriceBrl,
      bonusDimas: bonusDimas,
      grantedCoins: grantedCoins,
    );
  }
}

/// Mensagem efêmera de feedback após compra, recarga, conversão ou equipamento.
@immutable
class ShopFeedback {
  final String message;
  final bool isError;
  final int sequence;

  const ShopFeedback({
    required this.message,
    required this.isError,
    required this.sequence,
  });
}

/// Contrato explícito do serviço da tela `Loja Real` (`ShopSceen`).
abstract interface class IShopService implements Listenable {
  ShopCategory get activeCategory;
  ShopSubFilter get activeSubFilter;
  String get searchQuery;
  int get dimasBalance;
  int get coinsBalance;
  String get dailyOfferCountdown;
  bool get dailyBonusClaimed;
  List<ShopItem> get filteredItems;
  ShopItem? get selectedItem;
  bool get isPreviewRotated;
  ShopFeedback? get lastFeedback;
  bool get isProcessingPayment;
  PaymentApproved? get lastReceipt;

  String formatNumber(int value);
  String formatCurrencyBrl(double value);

  void selectCategory(ShopCategory category);
  void selectSubFilter(ShopSubFilter filter);
  void updateSearchQuery(String query);
  void selectItem(String itemId);
  void togglePreviewRotation();
  bool purchaseOrEquipSelected();
  void openDimasCategory();
  void claimDailyCoinBonus();

  String generatePixCodeForItem(ShopItem item);
  String generatePixCodeForSelected(PaymentMethod method);
  Future<PaymentResult> purchaseRealMoneyPack({
    required ShopItem item,
    required PaymentMethod method,
    String? cardHolderName,
    String? cardLast4,
    String? pixPayerKey,
  });

  void dispose();
}

/// Implementação do serviço da `Loja Real` integrada à carteira compartilhada
/// ([IWalletService]) e ao gateway de pagamentos ([IPaymentGateway]).
class ShopService extends ChangeNotifier implements IShopService {
  final IWalletService _wallet;
  final IPaymentGateway _paymentGateway;

  ShopCategory _activeCategory;
  ShopSubFilter _activeSubFilter = ShopSubFilter.todas;
  String _searchQuery = '';
  String _selectedItemId = 'verso_noite_real';
  bool _isPreviewRotated = false;
  bool _isProcessingPayment = false;
  bool _isDisposed = false;
  bool _suppressWalletForwarding = false;
  bool _dailyBonusClaimed = false;
  int _feedbackSequence = 0;
  ShopFeedback? _lastFeedback;
  PaymentApproved? _lastReceipt;
  late final List<ShopItem> _items;

  List<ShopItem>? _cachedFilteredItems;
  ShopItem? _cachedSelectedItem;

  ShopService({
    IWalletService? wallet,
    IPaymentGateway? paymentGateway,
    ShopCategory initialCategory = ShopCategory.skins,
  })  : _wallet = wallet ?? AppServices.instance.wallet,
        _paymentGateway = paymentGateway ?? AppServices.instance.paymentGateway,
        _activeCategory = initialCategory {
    _items = _buildInitialCatalog();
    _syncSelectedItemToFilter();
    _wallet.addListener(_handleWalletChanged);
  }

  @override
  ShopCategory get activeCategory => _activeCategory;

  @override
  ShopSubFilter get activeSubFilter => _activeSubFilter;

  @override
  String get searchQuery => _searchQuery;

  @override
  int get dimasBalance => _wallet.diamonds;

  @override
  int get coinsBalance => _wallet.coins;

  @override
  String get dailyOfferCountdown => 'Renova em 08h 14m';

  @override
  bool get dailyBonusClaimed => _dailyBonusClaimed;

  @override
  bool get isPreviewRotated => _isPreviewRotated;

  @override
  ShopFeedback? get lastFeedback => _lastFeedback;

  @override
  bool get isProcessingPayment => _isProcessingPayment;

  @override
  PaymentApproved? get lastReceipt => _lastReceipt;

  /// Lista memoizada de itens filtrados; recalculada apenas quando categoria,
  /// sub-filtro, busca ou estado do catálogo são alterados.
  @override
  List<ShopItem> get filteredItems {
    final cached = _cachedFilteredItems;
    if (cached != null) return cached;

    final needle = _searchQuery.trim().toLowerCase();
    final result = List<ShopItem>.unmodifiable(
      _items.where((item) {
        final matchesCategory = switch (_activeCategory) {
          ShopCategory.skins => item.category == ShopCategory.skins,
          ShopCategory.packs =>
            item.category == ShopCategory.packs || item.tag == 'PACK',
          ShopCategory.wardrobe => item.isOwned,
          ShopCategory.dimas => item.category == ShopCategory.dimas,
        };
        if (!matchesCategory) return false;

        if (_activeSubFilter != ShopSubFilter.todas &&
            _activeCategory != ShopCategory.dimas &&
            item.subFilter != _activeSubFilter) {
          return false;
        }

        if (needle.isNotEmpty) {
          final matchesQuery = item.name.toLowerCase().contains(needle) ||
              item.tag.toLowerCase().contains(needle) ||
              item.description.toLowerCase().contains(needle);
          if (!matchesQuery) return false;
        }

        return true;
      }),
    );

    _cachedFilteredItems = result;
    return result;
  }

  /// Item atualmente em foco no palco de preview, resolvido em cache sem
  /// recalcular o filtro a cada acesso.
  @override
  ShopItem? get selectedItem {
    final cached = _cachedSelectedItem;
    if (cached != null) return cached;

    final list = filteredItems;
    ShopItem? resolved;
    for (final item in list) {
      if (item.id == _selectedItemId) {
        resolved = item;
        break;
      }
    }
    resolved ??= list.isNotEmpty ? list.first : _findItemById(_selectedItemId);
    resolved ??= _items.isEmpty ? null : _items.first;
    _cachedSelectedItem = resolved;
    return resolved;
  }

  @override
  String formatNumber(int value) => _wallet.formatNumber(value);

  @override
  String formatCurrencyBrl(double value) =>
      'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  void selectCategory(ShopCategory category) {
    if (_activeCategory == category) return;
    _activeCategory = category;
    _activeSubFilter = ShopSubFilter.todas;
    _isPreviewRotated = false;
    _invalidateFilterCache();
    _syncSelectedItemToFilter();
    _safeNotifyListeners();
  }

  @override
  void selectSubFilter(ShopSubFilter filter) {
    if (_activeSubFilter == filter) return;
    _activeSubFilter = filter;
    _invalidateFilterCache();
    _syncSelectedItemToFilter();
    _safeNotifyListeners();
  }

  @override
  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _invalidateFilterCache();
    _syncSelectedItemToFilter();
    _safeNotifyListeners();
  }

  @override
  void selectItem(String itemId) {
    if (_selectedItemId == itemId) return;
    _selectedItemId = itemId;
    _isPreviewRotated = false;
    _cachedSelectedItem = null;
    _safeNotifyListeners();
  }

  @override
  void togglePreviewRotation() {
    _isPreviewRotated = !_isPreviewRotated;
    _safeNotifyListeners();
  }

  @override
  void openDimasCategory() {
    selectCategory(ShopCategory.dimas);
  }

  @override
  void claimDailyCoinBonus() {
    if (_dailyBonusClaimed) {
      _emitFeedback(
        'Bônus da Oferta Diária já foi coletado hoje!',
        isError: false,
      );
      _safeNotifyListeners();
      return;
    }

    _dailyBonusClaimed = true;
    _runWithoutWalletForwarding(
      () => _wallet.creditCoins(250, reason: 'Oferta Diária da Loja'),
    );
    _emitFeedback('+250 moedas coletadas da Oferta Diária!', isError: false);
    _safeNotifyListeners();
  }

  /// Gera código Pix Copia e Cola determinístico para um item específico.
  @override
  String generatePixCodeForItem(ShopItem item) {
    if (!item.isRealMoneyPack || item.grantedDimas == null) {
      return '';
    }
    final request = _buildPaymentRequest(
      item: item,
      method: PaymentMethod.pix,
    );
    return _paymentGateway.generatePixCopyPasteCode(request);
  }

  /// Gera código Pix Copia e Cola determinístico para o pacote selecionado.
  @override
  String generatePixCodeForSelected(PaymentMethod method) {
    final item = selectedItem;
    if (item == null) return '';
    return generatePixCodeForItem(item);
  }

  /// Processa a compra de um pacote de Diamantes em dinheiro real (BRL) via
  /// [IPaymentGateway] e credita os Diamantes na carteira compartilhada ao aprovar.
  @override
  Future<PaymentResult> purchaseRealMoneyPack({
    required ShopItem item,
    required PaymentMethod method,
    String? cardHolderName,
    String? cardLast4,
    String? pixPayerKey,
  }) async {
    if (_isDisposed) {
      return const PaymentCancelled(reason: 'Serviço da loja encerrado.');
    }

    if (_isProcessingPayment) {
      return const PaymentFailed(
        errorMessage: 'Já existe um pagamento em andamento.',
      );
    }

    if (!item.isRealMoneyPack || item.grantedDimas == null) {
      const failure = PaymentFailed(
        errorMessage: 'Este item não é um pacote de recarga em reais.',
      );
      _emitFeedback(failure.errorMessage, isError: true);
      _safeNotifyListeners();
      return failure;
    }

    _isProcessingPayment = true;
    _lastReceipt = null;
    _safeNotifyListeners();

    try {
      final request = _buildPaymentRequest(
        item: item,
        method: method,
        cardHolderName: cardHolderName,
        cardLast4: cardLast4,
        pixPayerKey: pixPayerKey,
      );
      final result = await _paymentGateway.checkout(request);
      if (_isDisposed) return result;

      switch (result) {
        case PaymentApproved():
          _lastReceipt = result;
          _runWithoutWalletForwarding(
            () => _wallet.creditDiamonds(
              result.totalDiamondsGranted,
              reason: 'Recarga ${item.name}',
              paymentMethodLabel: method.label,
            ),
          );
          _emitFeedback(
            '+${formatNumber(result.totalDiamondsGranted)} Dimas creditados!',
            isError: false,
          );
        case PaymentCancelled(:final reason):
          _emitFeedback(reason, isError: true);
        case PaymentFailed(:final errorMessage):
          _emitFeedback(errorMessage, isError: true);
      }

      return result;
    } catch (error) {
      if (_isDisposed) {
        return const PaymentFailed(
          errorMessage: 'Pagamento interrompido.',
        );
      }
      final failure = PaymentFailed(
        errorMessage: 'Falha inesperada no pagamento: $error',
      );
      _emitFeedback(failure.errorMessage, isError: true);
      return failure;
    } finally {
      if (!_isDisposed) {
        _isProcessingPayment = false;
        _safeNotifyListeners();
      }
    }
  }

  @override
  bool purchaseOrEquipSelected() {
    final item = selectedItem;
    if (item == null) return false;
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index == -1) return false;

    //? Conversão direta Dimas -> Moedas na carteira compartilhada
    if (item.grantedCoins != null) {
      final converted = _runWithoutWalletForwarding(
        () => _wallet.convertDiamondsToCoins(
          diamondsCost: item.price,
          coinsGranted: item.grantedCoins!,
          reason: 'Conversão ${item.name}',
        ),
      );
      if (!converted) {
        _emitFeedback('Dimas insuficientes para ${item.name}.', isError: true);
        _safeNotifyListeners();
        return false;
      }
      _emitFeedback(
        '+${formatNumber(item.grantedCoins!)} Moedas convertidas!',
        isError: false,
      );
      _safeNotifyListeners();
      return true;
    }

    //? Pacotes de recarga em reais exigem fluxo completo de checkout
    if (item.isRealMoneyPack) {
      _emitFeedback(
        'Escolha um método de pagamento no checkout para concluir.',
        isError: false,
      );
      _safeNotifyListeners();
      return false;
    }

    //? Pacotes promocionais de Dimas sem valor BRL
    if (item.grantedDimas != null) {
      _runWithoutWalletForwarding(
        () => _wallet.creditDiamonds(
          item.totalGrantedDimas,
          reason: 'Recarga ${item.name}',
        ),
      );
      _emitFeedback(
        '+${formatNumber(item.totalGrantedDimas)} Dimas adicionados à sua conta!',
        isError: false,
      );
      _safeNotifyListeners();
      return true;
    }

    //? Se já possui, alterna equipamento no Wardrobe
    if (item.isOwned) {
      for (var i = 0; i < _items.length; i++) {
        if (_items[i].tag == item.tag && _items[i].isEquipped) {
          _items[i] = _items[i].copyWith(isEquipped: false);
        }
      }
      _items[index] = _items[index].copyWith(isEquipped: true);
      _invalidateFilterCache();
      _emitFeedback('${item.name} equipado no Wardrobe!', isError: false);
      _safeNotifyListeners();
      return true;
    }

    //? Valida e debita saldo diretamente na carteira compartilhada de forma atômica
    final debited = _runWithoutWalletForwarding(
      () => item.currency == ShopCurrency.dimas
          ? _wallet.debitDiamonds(item.price, reason: 'Compra ${item.name}')
          : _wallet.debitCoins(item.price, reason: 'Compra ${item.name}'),
    );

    if (!debited) {
      final currencyLabel =
          item.currency == ShopCurrency.dimas ? 'Dimas' : 'Moedas';
      _emitFeedback(
        '$currencyLabel insuficientes para ${item.name}.',
        isError: true,
      );
      _safeNotifyListeners();
      return false;
    }

    //? Packs são consumíveis; cosméticos vão para o Wardrobe
    if (item.tag == 'PACK') {
      _emitFeedback(
        '${item.name} aberto! Novas cartas enviadas ao Deck Composer.',
        isError: false,
      );
    } else {
      _items[index] = item.copyWith(isOwned: true);
      _invalidateFilterCache();
      _emitFeedback(
        '${item.name} adquirido e salvo no Wardrobe!',
        isError: false,
      );
    }
    _safeNotifyListeners();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _wallet.removeListener(_handleWalletChanged);
    super.dispose();
  }

  void _handleWalletChanged() {
    if (_suppressWalletForwarding) return;
    _safeNotifyListeners();
  }

  T _runWithoutWalletForwarding<T>(T Function() action) {
    _suppressWalletForwarding = true;
    try {
      return action();
    } finally {
      _suppressWalletForwarding = false;
    }
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void _invalidateFilterCache() {
    _cachedFilteredItems = null;
    _cachedSelectedItem = null;
  }

  void _syncSelectedItemToFilter() {
    final current = filteredItems;
    if (current.isNotEmpty &&
        !current.any((item) => item.id == _selectedItemId)) {
      _selectedItemId = current.first.id;
      _cachedSelectedItem = current.first;
    }
  }

  ShopItem? _findItemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  PaymentRequest _buildPaymentRequest({
    required ShopItem item,
    required PaymentMethod method,
    String? cardHolderName,
    String? cardLast4,
    String? pixPayerKey,
  }) {
    return PaymentRequest(
      packageId: item.id,
      packageName: item.name,
      priceBrl: item.realPriceBrl ?? 0,
      diamondsAmount: item.grantedDimas ?? 0,
      bonusDiamonds: item.bonusDimas ?? 0,
      method: method,
      cardHolderName: cardHolderName,
      cardLast4: cardLast4,
      pixPayerKey: pixPayerKey,
    );
  }

  void _emitFeedback(String message, {required bool isError}) {
    _feedbackSequence++;
    _lastFeedback = ShopFeedback(
      message: message,
      isError: isError,
      sequence: _feedbackSequence,
    );
  }

  static List<ShopItem> _buildInitialCatalog() {
    return [
      //? 6 itens em destaque da vitrine oficial (screen_shop_final.png)
      const ShopItem(
        id: 'verso_noite_real',
        name: 'Verso Noite Real',
        tag: 'VERSO',
        rarityLabel: 'ÉPICO · VERSO',
        description:
            'Verso estrelado inspirado em Van Gogh com brilho arcano ao comprar cartas do Ciclo.',
        price: 180,
        currency: ShopCurrency.dimas,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.versos,
        accentColor: Color(0xFF33E8B2),
        visualKind: ShopItemVisualKind.cardBack,
        assetPath: 'assets/images/welcome_card.png',
        elementAssetPaths: [ElementAssets.noturno, ElementAssets.magico],
      ),
      const ShopItem(
        id: 'coroa_astral',
        name: 'Coroa Astral',
        tag: 'AVATAR',
        rarityLabel: 'LENDÁRIO · AVATAR',
        description:
            'Emblema real forjado nas 3 Gemas do Ciclo Temporal para exibir no perfil e lobby.',
        price: 950,
        currency: ShopCurrency.coins,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.cartas,
        accentColor: Color(0xFFDF9EFF),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/magic_king_logo.png',
        elementAssetPaths: [ElementAssets.luz, ElementAssets.primordial],
      ),
      const ShopItem(
        id: 'pacote_fenix_5',
        name: 'Pacote Fênix ×5',
        tag: 'PACK',
        rarityLabel: 'RARO · PACK',
        description:
            'Contém 5 cartas garantidas da edição Fênix com chance elevada de cartas Ouro e Rainbow.',
        price: 500,
        currency: ShopCurrency.coins,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.cartas,
        accentColor: Color(0xFFFF788B),
        visualKind: ShopItemVisualKind.iconBox,
        icon: AppIcons.flame,
        elementAssetPaths: [
          ElementAssets.fogo,
          ElementAssets.vento,
          ElementAssets.luz,
        ],
      ),
      const ShopItem(
        id: 'onda_safira_viva',
        name: 'Onda Safira Viva',
        tag: 'ONDA',
        rarityLabel: 'ÉPICO · ONDA',
        description:
            'Substitui a maré do lobby e do tabuleiro por uma correnteza azul safira cintilante.',
        price: 220,
        currency: ShopCurrency.dimas,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.ondas,
        accentColor: Color(0xFF54C2FF),
        visualKind: ShopItemVisualKind.iconBox,
        icon: AppIcons.waves,
        elementAssetPaths: [ElementAssets.agua, ElementAssets.gelo],
      ),
      const ShopItem(
        id: 'dub_estelar',
        name: 'DUB Estelar',
        tag: 'EFEITO',
        rarityLabel: 'LENDÁRIO · EFEITO',
        description:
            'Adiciona explosão constelar de partículas e rastro temporal ao ativar o efeito DUB.',
        price: 1200,
        currency: ShopCurrency.coins,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.efeitos,
        accentColor: Color(0xFF33E8B2),
        visualKind: ShopItemVisualKind.iconBox,
        icon: AppIcons.cycle,
        elementAssetPaths: [ElementAssets.tempo, ElementAssets.arcano],
      ),
      const ShopItem(
        id: 'brasao_classico',
        name: 'Brasão Clássico',
        tag: 'EMBLEMA',
        rarityLabel: 'ÉPICO · EMBLEMA',
        description:
            'Brasão das espadas cruzadas e da coroa para personalizar sua moldura em duelos.',
        price: 300,
        currency: ShopCurrency.dimas,
        category: ShopCategory.skins,
        subFilter: ShopSubFilter.cartas,
        accentColor: Color(0xFFE35BC0),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/GameTypeArtClassic.png',
        elementAssetPaths: [ElementAssets.combate, ElementAssets.defensivo],
      ),

      //? Pacotes extras exibidos na aba Packs
      const ShopItem(
        id: 'pacote_staff_5',
        name: 'Pacote The Staff ×5',
        tag: 'PACK',
        rarityLabel: 'ÉPICO · PACK',
        description:
            '5 cartas da coleção The Staff focadas em manipulação de Tempo, Arcano e relíquias 1VB.',
        price: 650,
        currency: ShopCurrency.coins,
        category: ShopCategory.packs,
        subFilter: ShopSubFilter.cartas,
        accentColor: Color(0xFF54C2FF),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/staffIcon.png',
        elementAssetPaths: [ElementAssets.arcano, ElementAssets.tempo],
      ),
      const ShopItem(
        id: 'pacote_rosas_5',
        name: 'Rosas de Ferro ×5',
        tag: 'PACK',
        rarityLabel: 'RARO · PACK',
        description:
            '5 cartas com equipamentos metálicos e sinergias defensivas da edição Rosas de Ferro.',
        price: 550,
        currency: ShopCurrency.coins,
        category: ShopCategory.packs,
        subFilter: ShopSubFilter.cartas,
        accentColor: Color(0xFFE35BC0),
        visualKind: ShopItemVisualKind.iconBox,
        icon: AppIcons.shield,
        elementAssetPaths: [ElementAssets.natureza, ElementAssets.defensivo],
      ),

      //? Item inicial do Wardrobe (já adquirido e equipado)
      const ShopItem(
        id: 'verso_classico_inicial',
        name: 'Verso Real Clássico',
        tag: 'VERSO',
        rarityLabel: 'PADRÃO · VERSO',
        description:
            'Verso tradicional do Magic King presente em todos os baralhos iniciais.',
        price: 0,
        currency: ShopCurrency.coins,
        category: ShopCategory.wardrobe,
        subFilter: ShopSubFilter.versos,
        accentColor: Color(0xFFDF9EFF),
        visualKind: ShopItemVisualKind.cardBack,
        assetPath: 'assets/images/welcome_card.png',
        elementAssetPaths: [ElementAssets.magico, ElementAssets.tempo],
        isOwned: true,
        isEquipped: true,
      ),

      //? Pacotes de recarga de Diamantes em dinheiro real (BRL)
      const ShopItem(
        id: 'dimas_pack_100',
        name: '100 Dimas',
        tag: 'DIMAS',
        rarityLabel: 'OFERTA · 100 DIMAS',
        description:
            'Recarga rápida de 100 Dimas via Pix, Cartão ou Loja Oficial.',
        price: 100,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFF54C2FF),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/diamond-icon.png',
        elementAssetPaths: [ElementAssets.agua],
        grantedDimas: 100,
        realPriceBrl: 4.90,
      ),
      const ShopItem(
        id: 'dimas_pack_350',
        name: '350 Dimas +35 bônus',
        tag: 'DIMAS',
        rarityLabel: 'POPULAR · +35 BÔNUS',
        description:
            'Pacote favorito dos duelistas: 350 Dimas com +35 Dimas bônus (385 no total).',
        price: 385,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFF33E8B2),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/diamond-icon.png',
        elementAssetPaths: [ElementAssets.agua, ElementAssets.luz],
        grantedDimas: 350,
        bonusDimas: 35,
        realPriceBrl: 14.90,
      ),
      const ShopItem(
        id: 'dimas_pack_800',
        name: '800 Dimas +120 bônus',
        tag: 'DIMAS',
        rarityLabel: 'DESTAQUE · +120 BÔNUS',
        description:
            'Reserva estelar de 800 Dimas com +120 Dimas bônus (920 no total).',
        price: 920,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFFDF9EFF),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/diamond-icon.png',
        elementAssetPaths: [ElementAssets.arcano, ElementAssets.luz],
        grantedDimas: 800,
        bonusDimas: 120,
        realPriceBrl: 29.90,
      ),
      const ShopItem(
        id: 'dimas_pack_2000',
        name: '2.000 Dimas +400 bônus',
        tag: 'DIMAS',
        rarityLabel: 'REAL · +400 BÔNUS',
        description:
            'Tesouro da coroa: 2.000 Dimas com +400 Dimas extras para toda a Temporada I.',
        price: 2400,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFFFFE169),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/diamond-icon.png',
        elementAssetPaths: [ElementAssets.luz, ElementAssets.infinito],
        grantedDimas: 2000,
        bonusDimas: 400,
        realPriceBrl: 69.90,
      ),

      //? Pacotes de conversão direta Dimas -> Moedas (A1)
      const ShopItem(
        id: 'coins_conv_1000',
        name: 'Bolsa de 1.000 Moedas',
        tag: 'Dimas → Moedas',
        rarityLabel: 'CONVERSÃO · +1.000',
        description:
            'Converte 50 Dimas da sua carteira em 1.000 Moedas na hora.',
        price: 50,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFFFFE169),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/coin-icon.png',
        elementAssetPaths: [ElementAssets.luz],
        grantedCoins: 1000,
      ),
      const ShopItem(
        id: 'coins_conv_3500',
        name: 'Baú de 3.500 Moedas',
        tag: 'Dimas → Moedas',
        rarityLabel: 'CONVERSÃO · +3.500',
        description:
            'Converte 150 Dimas em 3.500 Moedas com taxa bonificada para packs.',
        price: 150,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFFFFE169),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/coin-icon.png',
        elementAssetPaths: [ElementAssets.luz, ElementAssets.tempo],
        grantedCoins: 3500,
      ),
      const ShopItem(
        id: 'coins_conv_9000',
        name: 'Tesouro de 9.000 Moedas',
        tag: 'Dimas → Moedas',
        rarityLabel: 'CONVERSÃO · +9.000',
        description:
            'Converte 350 Dimas em 9.000 Moedas com a melhor taxa real da loja.',
        price: 350,
        currency: ShopCurrency.dimas,
        category: ShopCategory.dimas,
        subFilter: ShopSubFilter.todas,
        accentColor: Color(0xFFFFE169),
        visualKind: ShopItemVisualKind.assetImage,
        assetPath: 'assets/images/coin-icon.png',
        elementAssetPaths: [ElementAssets.luz, ElementAssets.infinito],
        grantedCoins: 9000,
      ),
    ];
  }
}
