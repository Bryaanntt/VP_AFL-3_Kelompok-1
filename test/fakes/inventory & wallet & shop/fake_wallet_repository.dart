import 'package:afl_03/data/repositories/shop%20&%20wallet/wallet_repository.dart';
import 'package:afl_03/domain/models/shop%20&%20wallet/wallet_transaction.dart';
import 'package:afl_03/domain/results/action_result.dart';
import 'package:afl_03/domain/rules/game_rules.dart';
import 'package:afl_03/domain/rules/messages.dart';
import 'package:flutter/foundation.dart';

class FakeWalletRepository extends ChangeNotifier implements WalletRepository {
  FakeWalletRepository({int startingCoins = GameRules.startingCoins})
      : _balance = startingCoins;

  int _balance;
  final List<WalletTransaction> _transactions = [];

  @override
  int get balance => _balance;

  @override
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  @override
  List<WalletTransaction> recentTransactions({int? limit}) =>
      _transactions.reversed
          .take(limit ?? GameRules.walletHistoryLimit)
          .toList();

  @override
  Future<ActionResult> record({
    required int hour,
    required int amount,
    required String description,
  }) async {
    if (_balance + amount < 0) {
      return ActionResult.rejected(Messages.notEnoughCoins);
    }
    _balance += amount;
    _transactions.add(
        WalletTransaction(hour: hour, amount: amount, description: description));
    notifyListeners();
    return ActionResult.success();
  }
}
