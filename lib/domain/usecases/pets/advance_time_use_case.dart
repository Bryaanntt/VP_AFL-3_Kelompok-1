import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/pet.dart';
import '../../models/pet_status.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expeditions/achievement_tracker.dart';

/// What happened while the hour passed.
class AdvanceTimeResult {
  const AdvanceTimeResult({this.runawayPetNames = const []});

  /// Names of the pets that ran away this hour (FR-PET-09). The ViewModel
  /// shows Messages.petRanAway(name) for each one.
  final List<String> runawayPetNames;
}

/// Moves the game forward by exactly one hour (FR-WKT-01) and runs the six
/// steps of FR-WKT-02, in this order:
///   1. update every pet's stats (FR-WKT-03)
///   2. update the sick-hour counters (FR-PET-09)
///   3. process pets that run away
///   4. daily allowance (FR-WKT-04)
///   5. mark finished expeditions (FR-EKS-04)
///   6. evaluate achievements (FR-PCP-02)
///
/// This is a use-case because it needs several repositories, and
/// repositories must not know each other (NFR-ARS-05).
class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository gameClockRepository,
    required WalletRepository walletRepository,
    required ExpeditionRepository expeditionRepository,
    required AchievementTracker achievementTracker,
  })  : _pets = petRepository,
        _clock = gameClockRepository,
        _wallet = walletRepository,
        _expeditions = expeditionRepository,
        _tracker = achievementTracker;

  final PetRepository _pets;
  final GameClockRepository _clock;
  final WalletRepository _wallet;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _tracker;

  /// [sleepingPetIds] are the pets sleeping during this hour. Sleeping is
  /// not stored, so the caller (SleepPetUseCase) tells us. Who is on an
  /// expedition is read from ExpeditionRepository (Module C's contract).
  Future<AdvanceTimeResult> call({
    Set<String> sleepingPetIds = const {},
  }) async {
    await _clock.advanceOneHour();
    final hour = _clock.hour;

    // Steps 1-3. The expedition check happens BEFORE step 5, so the end
    // hour is still processed as an expedition hour (FR-EKS-04).
    final runawayNames = await _updatePets(hour, sleepingPetIds);

    // Step 4: allowance when the clock reaches 24, 48, ... (FR-WKT-04).
    if (hour % GameRules.hoursPerDay == 0) {
      await _wallet.record(
        hour: hour,
        amount: GameRules.allowanceCoins,
        description: Messages.allowance,
      );
    }

    // Step 5: pets whose expedition ends this hour go home, and one
    // pending reward is created for each (FR-EKS-04).
    await _expeditions.completeFinishedExpeditions(hour);

    // Step 6: achievements (FR-PCP-02).
    await _tracker.evaluate();

    return AdvanceTimeResult(runawayPetNames: runawayNames);
  }

  /// Steps 1-3 for every pet. Returns the names of runaway pets.
  Future<List<String>> _updatePets(int hour, Set<String> sleepingIds) async {
    final pets = _pets.pets;
    // Nothing to update. Skipping replaceAll also keeps isNewGame correct
    // when time is advanced before the first pet exists.
    if (pets.isEmpty) return const [];

    final survivors = <Pet>[];
    final runawayNames = <String>[];

    for (final pet in pets) {
      final onExpedition = _expeditions.isPetOnExpedition(pet.id);

      // Step 1: hourly stats. Step 2: sick-hour counter.
      var next = _applyHourlyStats(
        pet,
        hour: hour,
        sleeping: sleepingIds.contains(pet.id),
        onExpedition: onExpedition,
      );
      if (!onExpedition) next = _updateSickHours(next);

      // Step 3: running away.
      if (next.sickHours >= GameRules.runAwaySickHours) {
        runawayNames.add(next.name);
      } else {
        survivors.add(next);
      }
    }

    await _pets.replaceAll(survivors);
    return runawayNames;
  }

  /// FR-WKT-03. Every pet gains 1 hour of age. copyWith clamps the stats.
  Pet _applyHourlyStats(
    Pet pet, {
    required int hour,
    required bool sleeping,
    required bool onExpedition,
  }) {
    if (onExpedition) {
      return pet.copyWith(
        age: pet.age + 1,
        hunger: pet.hunger + GameRules.expeditionHungerGain,
      );
    }
    if (sleeping) {
      return pet.copyWith(
        age: pet.age + 1,
        hunger: pet.hunger + GameRules.sleepHungerGain,
        energy: pet.energy + GameRules.sleepEnergyGain,
      );
    }

    // At home. TW-12 (Bored): a pet that has not played for 12 hours loses
    // extra Happiness every hour.
    final bored = hour - pet.lastPlayedHour >= GameRules.boredAfterHours;
    final happinessLoss = GameRules.homeHappinessLoss +
        (bored ? GameRules.boredHappinessLoss : 0);
    return pet.copyWith(
      age: pet.age + 1,
      hunger: pet.hunger + GameRules.homeHungerGain,
      happiness: pet.happiness - happinessLoss,
      energy: pet.energy - GameRules.homeEnergyLoss,
    );
  }

  /// FR-PET-09: +1 while sick, otherwise back to 0.
  Pet _updateSickHours(Pet pet) {
    return pet.copyWith(
      sickHours: pet.status == PetStatus.sakit ? pet.sickHours + 1 : 0,
    );
  }
}