import 'dart:async';

import '../../../data/repositories/achievement & expedition/achievement_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/achievement & expedition/achievement.dart';
import '../../models/pets & time/pet.dart';
import '../../models/pets & time/pet_stage.dart';
import '../../models/pets & time/pet_status.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

/// Unlocks achievements and pays their reward (FR-PCP-01 to FR-PCP-03).


/// Event path: Sahabat Pertama and Dokter Hewan are things that happened,
/// reported by Module A through [onFeedSucceeded] and [onMedicineGiven].

/// Unlocking twice is harmless: AchievementRepository.unlock returns false
/// for an achievement that is already unlocked, and then nothing is paid.
class AchievementTracker {
  AchievementTracker({
    required AchievementRepository achievements,
    required WalletRepository wallet,
    required PetRepository pets,
    required GameClockRepository clock,
  })  : _achievements = achievements,
        _wallet = wallet,
        _pets = pets,
        _clock = clock;

  final AchievementRepository _achievements;
  final WalletRepository _wallet;
  final PetRepository _pets;
  final GameClockRepository _clock;

  final StreamController<Achievement> _unlockedController =
      StreamController<Achievement>.broadcast();

  /// Emits every achievement right after it unlocks (banner UI-07).
  Stream<Achievement> get unlocked => _unlockedController.stream;

  /// Call once after all repositories are loaded (see dependencies.dart).
  void start() {
    _wallet.addListener(_onStateChanged);
    _pets.addListener(_onStateChanged);
    _onStateChanged();
  }

  void dispose() {
    _wallet.removeListener(_onStateChanged);
    _pets.removeListener(_onStateChanged);
    _unlockedController.close();
  }

  void _onStateChanged() => unawaited(evaluate());

  /// Checks every achievement that depends on the current state.
  /// Module A calls this at the end of each advanced hour (FR-WKT-02
  /// step 6); ClaimRewardUseCase calls it after counting a claim.
  Future<void> evaluate() async {
    if (_wallet.balance >= GameRules.tycoonBalanceTarget) {
      await _unlock(AchievementIds.tycoon);
    }
    if (_pets.pets.length >= GameRules.bigFamilyPetTarget) {
      await _unlock(AchievementIds.bigFamily);
    }
    if (_pets.pets.any((pet) => pet.stage == PetStage.dewasa)) {
      await _unlock(AchievementIds.grownUp);
    }
    if (_achievements.claimedExpeditionCount >=
        GameRules.explorerClaimTarget) {
      await _unlock(AchievementIds.explorer);
    }
  }

  /// Called by FeedPetUseCase after any successful feed.
  Future<void> onFeedSucceeded() => _unlock(AchievementIds.firstFriend);

  /// Called by FeedPetUseCase after Obat was given: the pet was Sakit and
  /// is no longer Sakit.
  Future<void> onMedicineGiven({
    required Pet before,
    required Pet after,
  }) async {
    if (before.status == PetStatus.sakit && after.status != PetStatus.sakit) {
      await _unlock(AchievementIds.vet);
    }
  }

  Future<void> _unlock(String id) async {
    final hour = _clock.hour;

    // The repository changes state before its first await, so a concurrent
    // second call gets false and pays nothing.
    final isNew = await _achievements.unlock(id, hour);
    if (!isNew) return;

    final achievement =
        _achievements.achievements.firstWhere((a) => a.id == id);

    await _wallet.record(
      hour: hour,
      amount: achievement.rewardCoins,
      description: Messages.achievementReward(achievement.achievementName),
    );

    if (!_unlockedController.isClosed) {
      _unlockedController.add(achievement);
    }
  }
}