/// Item model available in the shop catalog and inventory.
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.hunger,
  });

  final String id;
  final String name;
  final int price;
  final String type;
  final int? hunger;

  Item copyWith({
    String? id,
    String? name,
    int? price,
    String? type,
    int? hunger,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      type: type ?? this.type,
      hunger: hunger ?? this.hunger,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          other.id == id &&
          other.name == name &&
          other.price == price &&
          other.type == type &&
          other.hunger == hunger;

  @override
  int get hashCode => Object.hash(id, name, price, type, hunger);
}
