import 'dart:convert';

import '../../../domain/models/shop & wallet/wallet_transaction.dart';
import '../../../domain/results/action_result.dart';
import '../../../domain/rules/game_rules.dart';
import '../../../domain/rules/messages.dart';
import '../../services/storage_service.dart';
import 'wallet_repository.dart';

/// Keputusan FR-TKO-06: saldo = koin awal + jumlah semua transaksi,
/// dijaga sebagai nilai turunan dari riwayat (satu sumber kebenaran).
class WalletRepositoryImpl extends WalletRepository {
  WalletRepositoryImpl(this._storage);
  final StorageService _storage;

  static const _key = 'wallet.transactions';
  final List<WalletTransaction> _transactions = [];
  int _balance = GameRules.startingCoins;

  Future<void> load() async {
    final raw = await _storage.getString(_key);
    if (raw == null) return;
    _transactions
      ..clear()
      ..addAll(
        (jsonDecode(raw) as List).map(
          (e) => WalletTransaction(
            hour: e['hour'] as int,
            amount: e['amount'] as int,
            description: e['description'] as String,
          ),
        ),
      );
    _balance =
        GameRules.startingCoins +
        _transactions.fold(0, (sum, t) => sum + t.amount);
    notifyListeners();
  }

  @override
  int get balance => _balance;

  @override
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  @override
  List<WalletTransaction> recentTransactions({int? limit}) => _transactions
      .reversed
      .take(limit ?? GameRules.walletHistoryLimit)
      .toList();

  @override
  Future<ActionResult> record({
    required int hour,
    required int amount,
    required String description,
  }) async {
    // Cek + ubah state tanpa await di antaranya: tidak bisa tertukar (FR-TKO-07).
    if (_balance + amount < 0) {
      return ActionResult.rejected(Messages.notEnoughCoins);
    }
    _transactions.add(
      WalletTransaction(hour: hour, amount: amount, description: description),
    );
    _balance += amount;
    notifyListeners();
    await _save();
    return ActionResult.success();
  }

  Future<void> _save() => _storage.setString(
    _key,
    jsonEncode(
      _transactions
          .map(
            (t) => {
              'hour': t.hour,
              'amount': t.amount,
              'description': t.description,
            },
          )
          .toList(),
    ),
  );
}
