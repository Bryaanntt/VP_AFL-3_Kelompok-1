import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../models/pet.dart';
import '../../models/pet_status.dart';
import '../../rules/game_rules.dart';

/// What happened while the hour passed.
class AdvanceTimeResult {
  const AdvanceTimeResult({this.runawayPetNames = const []});

  /// Names of the pets that ran away this hour (FR-PET-09). The ViewModel
  /// shows Messages.petRanAway(name) for each one.
  final List<String> runawayPetNames;
}

/// Moves the game forward by exactly one hour (FR-WKT-01) and runs the
/// steps of FR-WKT-02 for that hour:
///   1. update every pet's stats (FR-WKT-03, with TW-01 and TW-12)
///   2. update the sick-hour counters (FR-PET-09)
///   3. process pets that run away
///
/// Steps 4 to 6 (allowance, finished expeditions, achievements) need the
/// wallet and the modules of B and C, and are added when those contracts
/// exist. This is a use-case because it needs two repositories (NFR-ARS-05).
class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required PetRepository petRepository,
    required GameClockRepository gameClockRepository,
  })  : _petRepository = petRepository,
        _gameClockRepository = gameClockRepository;

  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;

  /// [sleepingPetIds] are the pets sleeping during this hour, and
  /// [expeditionPetIds] the pets away on an expedition. Both come from the
  /// caller, because sleeping is not stored and expeditions belong to
  /// Module C.
  Future<AdvanceTimeResult> call({
    Set<String> sleepingPetIds = const {},
    Set<String> expeditionPetIds = const {},
  }) async {
    await _gameClockRepository.advanceOneHour();
    final hour = _gameClockRepository.hour;

    final pets = _petRepository.pets;
    // Nothing to update. Skipping replaceAll also keeps isNewGame correct
    // when time is advanced before the first pet exists.
    if (pets.isEmpty) return const AdvanceTimeResult();

    final survivors = <Pet>[];
    final runawayNames = <String>[];

    for (final pet in pets) {
      final onExpedition = expeditionPetIds.contains(pet.id);
      final sleeping = sleepingPetIds.contains(pet.id);

      // Step 1: hourly stats. Step 2: sick-hour counter.
      var next = _applyHourlyStats(
        pet,
        hour: hour,
        sleeping: sleeping,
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

    await _petRepository.replaceAll(survivors);
    return AdvanceTimeResult(runawayPetNames: runawayNames);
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
    // extra Happiness every hour. Assumption: it only applies at home,
    // because sleeping and expedition list their own stat changes.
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