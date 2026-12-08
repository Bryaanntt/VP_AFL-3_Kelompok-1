import 'package:flutter/foundation.dart';

import '../../../domain/models/achievement & expedition/achievement.dart';

abstract class AchievementRepository extends ChangeNotifier {
  List<Achievement> get achievements;
  int get claimedExpeditionCount;

  /// Menambah hitungan klaim ekspedisi yang sukses (syarat Penjelajah).
  Future<void> incrementClaimedExpeditionCount();

  /// Membuka achievement maksimal 1 kali dan mencatat jam terbukanya.
  /// Mengembalikan true jika baru terbuka, false jika sudah pernah terbuka
  /// (atau id tidak dikenal).
  Future<bool> unlock(String achievementId, int currentHour);
}
