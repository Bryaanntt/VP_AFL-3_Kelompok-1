import '../../../domain/models/achievement & expedition/achievement.dart';
import 'achievement_repository.dart';
import '../../../domain/rules/game_rules.dart';
import '../../services/storage_service.dart';

class AchievementRepositoryImpl extends AchievementRepository {
  static const _achievementsKey = 'achievements';
  static const _claimedCountKey = 'claimed_expedition_count';

  final StorageService _storage;

  List<Achievement> _achievements = _defaultAchievements();
  int _claimedExpeditionCount = 0;

  AchievementRepositoryImpl({required StorageService storage})
      : _storage = storage {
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
      return false; // FR-PCP-01: unlocks at most once
    }

    final updated = _achievements[index].copyWith(
      isUnlocked: true,
      unlockedHour: currentHour,
    );

    // State changes BEFORE the first await, so a second call arriving at the
    // same time already sees isUnlocked == true.
    _achievements = [
      ..._achievements.sublist(0, index),
      updated,
      ..._achievements.sublist(index + 1),
    ];

    await _saveAchievements();
    notifyListeners();
    return true;
  }

  // All reward numbers come from GameRules (NFR-ARS-10).
  // Ids, names and descriptions stay in Indonesian: they are in-app text
  // and are referenced by the test cases (TC-03, TC-21, ...).
  static List<Achievement> _defaultAchievements() {
    return const [
      Achievement(
        id: 'sahabat_pertama',
        achievementName: 'Sahabat Pertama',
        description: 'Berhasil memberi makan peliharaan untuk pertama kali',
        rewardCoins: GameRules.rewardFirstFriend,
      ),
      Achievement(
        id: 'dokter_hewan',
        achievementName: 'Dokter Hewan',
        description: 'Memberi Obat ke peliharaan Sakit hingga tidak lagi Sakit',
        rewardCoins: GameRules.rewardVet,
      ),
      Achievement(
        id: 'penjelajah',
        achievementName: 'Penjelajah',
        description: 'Berhasil mengklaim total 3 hadiah ekspedisi',
        rewardCoins: GameRules.rewardExplorer,
      ),
      Achievement(
        id: 'keluarga_besar',
        achievementName: 'Keluarga Besar',
        description: 'Memiliki 3 peliharaan sekaligus',
        rewardCoins: GameRules.rewardBigFamily,
      ),
      Achievement(
        id: 'tumbuh_dewasa',
        achievementName: 'Tumbuh Dewasa',
        description: 'Peliharaan mencapai tahap Dewasa untuk pertama kali',
        rewardCoins: GameRules.rewardGrownUp,
      ),
      Achievement(
        id: 'juragan',
        achievementName: 'Juragan',
        description: 'Memiliki saldo koin minimal 300',
        rewardCoins: GameRules.rewardTycoon,
      ),
    ];
  }

  void _loadFromStorage() {
    _claimedExpeditionCount = _storage.getInt(_claimedCountKey) ?? 0;

    final saved = _storage.getObjectList(_achievementsKey);
    if (saved == null) return;

    // Only the unlock status is trusted from storage. Name, description and
    // reward always come from code, so changing GameRules takes effect.
    final savedById = {
      for (final json in saved) json['id'] as String: Achievement.fromJson(json),
    };

    _achievements = _defaultAchievements().map((def) {
      final old = savedById[def.id];
      if (old == null || !old.isUnlocked) return def;
      return def.copyWith(isUnlocked: true, unlockedHour: old.unlockedHour);
    }).toList();
  }

  Future<void> _saveAchievements() async {
    await _storage.setObjectList(
      _achievementsKey,
      _achievements.map((a) => a.toJson()).toList(),
    );
  }
}