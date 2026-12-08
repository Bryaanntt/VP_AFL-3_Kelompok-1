import 'dart:convert';

import '../../../domain/models/shop & wallet/inventory_entry.dart';
import '../../../domain/rules/game_rules.dart';
import '../../services/storage_service.dart';
import 'inventory_repository.dart';

class InventoryRepositoryImpl extends InventoryRepository {
  InventoryRepositoryImpl(this._storage);
  final StorageService _storage;

  static const _key = 'inventory.entries';
  List<InventoryEntry> _entries = [
    const InventoryEntry(
      itemId: GameRules.biskuitItemId,
      quantity: GameRules.startingBiskuit,
    ),
  ];

  /// Panggil sekali dari dependencies.dart sebelum runApp (NFR-DAT-01).
  Future<void> load() async {
    final raw = await _storage.getString(_key);
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    _entries = list
        .map(
          (e) => InventoryEntry(
            itemId: e['itemId'] as String,
            quantity: e['quantity'] as int,
          ),
        )
        .toList();
    notifyListeners();
  }

  @override
  List<InventoryEntry> get entries => List.unmodifiable(_entries);

  @override
  int get totalCount => _entries.fold(0, (sum, e) => sum + e.quantity);

  @override
  int quantityOf(String itemId) {
    for (final e in _entries) {
      if (e.itemId == itemId) return e.quantity;
    }
    return 0;
  }

  @override
  Future<void> add(String itemId, int quantity) async {
    final i = _entries.indexWhere((e) => e.itemId == itemId);
    if (i >= 0) {
      _entries[i] = _entries[i].copyWith(
        quantity: _entries[i].quantity + quantity,
      );
    } else {
      _entries.add(InventoryEntry(itemId: itemId, quantity: quantity));
    }
    notifyListeners();
    await _save();
  }

  @override
  Future<bool> remove(String itemId, int quantity) async {
    final i = _entries.indexWhere((e) => e.itemId == itemId);
    if (i < 0 || _entries[i].quantity < quantity) return false;
    final left = _entries[i].quantity - quantity;
    if (left == 0) {
      _entries.removeAt(i);
    } else {
      _entries[i] = _entries[i].copyWith(quantity: left);
    }
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> _save() => _storage.setString(
    _key,
    jsonEncode(
      _entries
          .map((e) => {'itemId': e.itemId, 'quantity': e.quantity})
          .toList(),
    ),
  );
}
