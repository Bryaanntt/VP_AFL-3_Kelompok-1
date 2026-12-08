import 'package:afl_03/data/repositories/shop%20&%20wallet/shop_repository.dart';
import 'package:afl_03/domain/models/shop%20&%20wallet/item.dart';

class FakeShopRepository implements ShopRepository {
  FakeShopRepository({
    List<Item>? catalog,
    this.shouldFailFetch = false,
    this.shouldFailPurchase = false,
    this.delay = Duration.zero,
  }) : _catalog = catalog ?? defaultCatalog;

  static const List<Item> defaultCatalog = [
    Item(
      id: 'biskuit',
      name: 'Biskuit',
      price: 10,
      type: 'food',
      hunger: 15,
    ),
    Item(
      id: 'ikan',
      name: 'Ikan Bakar',
      price: 25,
      type: 'food',
      hunger: 35,
    ),
    Item(
      id: 'obat',
      name: 'Obat',
      price: 40,
      type: 'medicine',
    ),
    Item(
      id: 'vitamin',
      name: 'Vitamin',
      price: 35,
      type: 'supplement',
    ),
    Item(
      id: 'bola',
      name: 'Bola',
      price: 30,
      type: 'toy',
    ),
  ];

  final List<Item> _catalog;
  bool shouldFailFetch;
  bool shouldFailPurchase;
  Duration delay;

  int fetchCalls = 0;
  int purchaseCalls = 0;
  String? lastPurchasedItemId;
  int? lastPurchasedQuantity;

  @override
  Future<List<Item>> fetchCatalog() async {
    fetchCalls++;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldFailFetch) {
      throw Exception('shop_unavailable');
    }
    return List.unmodifiable(_catalog);
  }

  @override
  Future<void> purchase(String itemId, int quantity) async {
    purchaseCalls++;
    lastPurchasedItemId = itemId;
    lastPurchasedQuantity = quantity;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (shouldFailPurchase) {
      throw Exception('shop_busy');
    }
  }
}