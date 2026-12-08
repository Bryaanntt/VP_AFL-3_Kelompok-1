/// Record of a coin deposit or deduction in the wallet history.
class WalletTransaction {
  const WalletTransaction({
    required this.hour,
    required this.amount,
    required this.description,
  });

  final int hour;
  final int amount;
  final String description;

  WalletTransaction copyWith({
    int? hour,
    int? amount,
    String? description,
  }) {
    return WalletTransaction(
      hour: hour ?? this.hour,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletTransaction &&
          other.hour == hour &&
          other.amount == amount &&
          other.description == description;

  @override
  int get hashCode => Object.hash(hour, amount, description);
}
