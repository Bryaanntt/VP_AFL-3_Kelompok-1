import '../../../domain/models/shop & wallet/item.dart';
import '../../services/shop/shop_service.dart';
import 'shop_repository.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(this._service);
  final ShopService _service;

  @override
  Future<List<Item>> fetchCatalog() async {
    final raw = await _service.fetchCatalog();
    // Map mentah -> model domain (SRS 3.2).
    return raw
        .map(
          (m) => Item(
            id: m['id'] as String,
            name: m['name'] as String,
            price: m['price'] as int,
            type: m['type'] as String,
            hunger: m['hunger'] as int?,
          ),
        )
        .toList();
  }

  @override
  Future<void> purchase(String itemId, int quantity) =>
      _service.purchase(itemId, quantity);
}
