import 'package:flutter/foundation.dart';

import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';

/// State of the app bar shown on every screen: the coin balance and the
/// current hour (SRS 3.1). Both values are read from their single owners
/// (WalletRepository and GameClockRepository, NFR-ARS-07), so every screen
/// shows identical values (TC-24).
class StatusBarViewModel extends ChangeNotifier {
  StatusBarViewModel({
    required this._walletRepository,
    required this._gameClockRepository,
  }) {
    _walletRepository.addListener(notifyListeners);
    _gameClockRepository.addListener(notifyListeners);
  }

  final WalletRepository _walletRepository;
  final GameClockRepository _gameClockRepository;

  int get balance => _walletRepository.balance;
  int get hour => _gameClockRepository.hour;

  @override
  void dispose() {
    _walletRepository.removeListener(notifyListeners);
    _gameClockRepository.removeListener(notifyListeners);
    super.dispose();
  }
}
