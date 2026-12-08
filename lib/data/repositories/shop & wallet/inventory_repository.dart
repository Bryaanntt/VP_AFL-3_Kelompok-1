import 'package:flutter/foundation.dart';

import '../../../domain/models/shop & wallet/inventory_entry.dart';

/// Pemilik tunggal data inventori (NFR-ARS-07). Kontrak antar-modul:
/// Module A (Feed/Play) dan Module C (klaim hadiah) memakai kelas ini.
abstract class InventoryRepository extends ChangeNotifier {
  List<InventoryEntry> get entries;
  int get totalCount;
  int quantityOf(String itemId);
  Future<void> add(String itemId, int quantity);

  /// Mengurangi [quantity]; mengembalikan false jika stok tidak cukup.
  Future<bool> remove(String itemId, int quantity);
}
