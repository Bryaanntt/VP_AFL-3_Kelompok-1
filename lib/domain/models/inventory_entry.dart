/// An entry representing item quantity stored in the player's inventory.
class InventoryEntry {
  const InventoryEntry({
    required this.itemId,
    required this.quantity,
  });

  final String itemId;
  final int quantity;

  InventoryEntry copyWith({
    String? itemId,
    int? quantity,
  }) {
    return InventoryEntry(
      itemId: itemId ?? this.itemId,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryEntry &&
          other.itemId == itemId &&
          other.quantity == quantity;

  @override
  int get hashCode => Object.hash(itemId, quantity);
}
