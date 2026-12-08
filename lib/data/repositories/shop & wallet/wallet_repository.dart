import 'package:flutter/foundation.dart';

import '../../../domain/models/shop & wallet/wallet_transaction.dart';
import '../../../domain/results/action_result.dart';

/// Pemilik tunggal koin dan transaksi (NFR-ARS-07, FR-TKO-05..07).
/// Semua modul mengubah koin hanya lewat [record].
abstract class WalletRepository extends ChangeNotifier {
  int get balance;

  /// Seluruh transaksi, urut dari yang terlama.
  List<WalletTransaction> get transactions;

  /// Transaksi terbaru lebih dulu; default 20 (FR-TKO-05).
  List<WalletTransaction> recentTransactions({int? limit});

  /// Mencatat satu transaksi. Ditolak "Koin tidak cukup" bila saldo < 0.
  Future<ActionResult> record({
    required int hour,
    required int amount,
    required String description,
  });
}
