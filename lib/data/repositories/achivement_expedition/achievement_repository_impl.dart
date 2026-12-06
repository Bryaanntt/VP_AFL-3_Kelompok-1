import 'dart:convert';
import '../../../domain/models/achievement_expedition/achievement.dart';
import '../../../domain/repositories/achievement_expedition/achievement_repository.dart';
import '../../services/storage_service.dart';

class AchievementRepositoryImpl extends AchievementRepository {
  static const _achievementsKey = 'achievements';
  static const _claimedCountKey = 'claimed_expedition_count';

  final StorageService _storage;

  late List<Achievement> _achievements;
  int _claimedExpeditionCount = 0;

  AchievementRepositoryImpl({required StorageService storage})
      : _storage = storage {
    _achievements = _defaultAchievements();
    _loadFromStorage();
  }

  @override
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  @override
  int get claimedExpeditionCount => _claimedExpeditionCount;

  @override
  Future<void> incrementClaimedExpeditionCount() async {
    _claimedExpeditionCount++;
    await _storage.setInt(_claimedCountKey, _claimedExpeditionCount);
    notifyListeners();
  }

  @override
  Future<bool> unlock(String achievementId, int currentHour) async {
    final index = _achievements.indexWhere((a) => a.id == achievementId);
    if (index == -1 || _achievements[index].isUnlocked) {
      return false;
    }

    final updated = _achievements[index].copyWith(
      isUnlocked: true,
      unlockedHour: currentHour,
    );

    _achievements = [
      ..._achievements.sublist(0, index),
      updated,
      ..._achievements.sublist(index + 1),
    ];

    await _saveAchievements();
    notifyListeners();
    return true;
  }

  List<Achievement> _defaultAchievements() {
    return const [
      Achievement(
        id: 'sahabat_pertama',
        achievementName: 'Sahabat Pertama',
        description: 'Berhasil memberi makan peliharaan untuk pertama kali',
        rewardCoins: 10,
      ),
      Achievement(
        id: 'dokter_hewan',
        achievementName: 'Dokter Hewan',
        description: 'Memberi Obat ke peliharaan Sakit hingga tidak lagi Sakit',
        rewardCoins: 15,
      ),
      Achievement(
        id: 'penjelajah',
        achievementName: 'Penjelajah',
        description: 'Berhasil mengklaim total 3 hadiah ekspedisi',
        rewardCoins: 30,
      ),
      Achievement(
        id: 'keluarga_besar',
        achievementName: 'Keluarga Besar',
        description: 'Memiliki 3 peliharaan sekaligus',
        rewardCoins: 50,
      ),
      Achievement(
        id: 'tumbuh_dewasa',
        achievementName: 'Tumbuh Dewasa',
        description: 'Peliharaan mencapai tahap Dewasa untuk pertama kali',
        rewardCoins: 40,
      ),
      Achievement(
        id: 'juragan',
        achievementName: 'Juragan',
        description: 'Memiliki saldo koin minimal 300',
        rewardCoins: 20,
      ),
    ];
  }

  void _loadFromStorage() {
    _claimedExpeditionCount = _storage.getInt(_claimedCountKey) ?? 0;

    final raw = _storage.getString(_achievementsKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _achievements = list
          .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveAchievements() async {
    final encoded = jsonEncode(_achievements.map((a) => a.toJson()).toList());
    await _storage.setString(_achievementsKey, encoded);
  }
}