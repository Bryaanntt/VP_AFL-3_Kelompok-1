import 'package:flutter/foundation.dart';

import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../data/repositories/shop & wallet/shop_repository.dart';
import '../../../domain/models/shop & wallet/item.dart';
import '../../../domain/rules/game_rules.dart';
import '../../../domain/rules/messages.dart';
import '../../../domain/usecases/shop/buy_item_use_case.dart';
import '../../../domain/usecases/shop/sell_item_use_case.dart';

/// Satu baris inventori untuk ditampilkan. [item] null bila katalog belum dimuat.
class InventoryLine {
  const InventoryLine({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.item,
    required this.sellPrice,
  });
  final String itemId;
  final String name;
  final int quantity;
  final Item? item;
  final int? sellPrice;
}

class ShopViewModel extends ChangeNotifier {
  ShopViewModel({
    required ShopRepository shopRepository,
    required InventoryRepository inventoryRepository,
    required BuyItemUseCase buyItem,
    required SellItemUseCase sellItem,
  })  : _shop = shopRepository,
        _inventory = inventoryRepository,
        _buyItem = buyItem,
        _sellItem = sellItem {
    _inventory.addListener(notifyListeners);
  }

  final ShopRepository _shop;
  final InventoryRepository _inventory;
  final BuyItemUseCase _buyItem;
  final SellItemUseCase _sellItem;

  List<Item> _catalog = const [];
  bool _isLoadingCatalog = false;
  String? _catalogError;
  bool _isBuying = false;
  String? _message;
  final Map<String, int> _quantities = {};

  List<Item> get catalog => _catalog;
  bool get isLoadingCatalog => _isLoadingCatalog;
  String? get catalogError => _catalogError;
  bool get isBuying => _isBuying;
  String get capacityLabel =>
      '${_inventory.totalCount}/${GameRules.inventoryCapacity}';

  List<InventoryLine> get inventoryLines {
    return _inventory.entries.map((e) {
      Item? item;
      for (final c in _catalog) {
        if (c.id == e.itemId) item = c;
      }
      return InventoryLine(
        itemId: e.itemId,
        name: item?.name ?? e.itemId,
        quantity: e.quantity,
        item: item,
        sellPrice: item == null ? null : SellItemUseCase.sellPriceOf(item),
      );
    }).toList();
  }

  int quantityFor(Item item) => _quantities[item.id] ?? 1;

  void setQuantity(Item item, int value) {
    _quantities[item.id] =
        value.clamp(1, GameRules.maxBuyQuantity).toInt();
    notifyListeners();
  }

  String effectLabel(Item item) {
    switch (item.type) {
      case 'food':
        return 'Mengurangi lapar ${item.hunger ?? 0}';
      case 'medicine':
        return 'Menyembuhkan peliharaan yang sakit';
      case 'supplement':
        return 'Menambah energi, 1x sehari per peliharaan';
      case 'toy':
        return 'Menambah kesenangan saat bermain (maks. 1)';
      default:
        return '';
    }
  }

  /// Pesan sekali-pakai untuk SnackBar; dibaca View lalu dihapus.
  String? takeMessage() {
    final m = _message;
    _message = null;
    return m;
  }

  /// FR-TKO-01: dipanggil saat layar pertama dibuka dan saat Retry.
  Future<void> loadCatalog() async {
    if (_isLoadingCatalog) return;
    _isLoadingCatalog = true;
    _catalogError = null;
    notifyListeners();
    try {
      _catalog = await _shop.fetchCatalog();
    } catch (_) {
      _catalogError = Messages.shopUnavailable; // NFR-ARS-09
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  /// FR-TKO-08: flag diset sinkron sebelum await, ketukan berikutnya diabaikan.
  Future<void> buy(Item item) async {
    if (_isBuying) return;
    _isBuying = true;
    notifyListeners();
    try {
      final result = await _buyItem(item, quantityFor(item));
      if (!result.isSuccess) _message = result.message;
    } catch (_) {
      _message = Messages.shopBusy;
    } finally {
      _isBuying = false;
      notifyListeners();
    }
  }

  Future<void> sell(Item item) async {
    try {
      final result = await _sellItem(item);
      if (!result.isSuccess) _message = result.message;
    } catch (_) {
      _message = Messages.shopBusy;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _inventory.removeListener(notifyListeners);
    super.dispose();
  }
}
