import '../../../domain/models/shop & wallet/item.dart';

/// Kontrak katalog toko. Melempar Exception jika server gagal;
/// ViewModel / use-case yang mengubahnya menjadi pesan (NFR-ARS-09).
abstract class ShopRepository {
  Future<List<Item>> fetchCatalog();
  Future<void> purchase(String itemId, int quantity);
}
