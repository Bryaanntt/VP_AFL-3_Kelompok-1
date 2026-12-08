import 'package:afl_03/data/repositories/shop%20&%20wallet/inventory_repository.dart';
import 'package:afl_03/domain/models/shop%20&%20wallet/inventory_entry.dart';
import 'package:flutter/foundation.dart';

class FakeInventoryRepository extends ChangeNotifier
    implements InventoryRepository {
  FakeInventoryRepository([Map<String, int>? initial])
      : _stock = Map.of(initial ?? {});

  final Map<String, int> _stock;

  @override
  List<InventoryEntry> get entries => _stock.entries
      .map((e) => InventoryEntry(itemId: e.key, quantity: e.value))
      .toList();

  @override
  int get totalCount => _stock.values.fold(0, (a, b) => a + b);

  @override
  int quantityOf(String itemId) => _stock[itemId] ?? 0;

  @override
  Future<void> add(String itemId, int quantity) async {
    _stock[itemId] = quantityOf(itemId) + quantity;
    notifyListeners();
  }

  @override
  Future<bool> remove(String itemId, int quantity) async {
    if (quantityOf(itemId) < quantity) return false;
    final left = quantityOf(itemId) - quantity;
    left == 0 ? _stock.remove(itemId) : _stock[itemId] = left;
    notifyListeners();
    return true;
  }
}
