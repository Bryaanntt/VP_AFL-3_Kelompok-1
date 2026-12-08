import 'package:flutter/foundation.dart';

import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../../domain/models/shop & wallet/wallet_transaction.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({required WalletRepository walletRepository})
      : _wallet = walletRepository {
    _wallet.addListener(notifyListeners);
  }

  final WalletRepository _wallet;

  int get balance => _wallet.balance;

  /// 20 transaksi terbaru, terbaru lebih dulu (FR-TKO-05).
  List<WalletTransaction> get recentTransactions =>
      _wallet.recentTransactions();

  @override
  void dispose() {
    _wallet.removeListener(notifyListeners);
    super.dispose();
  }
}
