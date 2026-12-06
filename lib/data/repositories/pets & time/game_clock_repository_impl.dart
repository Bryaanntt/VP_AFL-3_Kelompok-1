import 'package:flutter/foundation.dart';

import '../../../domain/rules/game_rules.dart';
import '../../services/storage_service.dart';
import 'game_clock_repository.dart';

class GameClockRepositoryImpl extends ChangeNotifier
    implements GameClockRepository {
  GameClockRepositoryImpl(this._storage);

  static const String _storageKey = 'clock_hour';

  final StorageService _storage;

  int _hour = GameRules.initialHour;

  @override
  int get hour => _hour;

  @override
  int get day => _hour ~/ GameRules.hoursPerDay + 1;

  @override
  Future<void> load() async {
    final raw = await _storage.getString(_storageKey);
    _hour = int.tryParse(raw ?? '') ?? GameRules.initialHour;
    notifyListeners();
  }

  @override
  Future<void> advanceOneHour() async {
    _hour += 1;
    notifyListeners();
    await _storage.setString(_storageKey, _hour.toString());
  }
}