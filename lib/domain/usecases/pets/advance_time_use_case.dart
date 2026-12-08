import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/pets & time/pet.dart';
import '../../models/pets & time/pet_status.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expeditions/achievement_tracker.dart';

class AdvanceTimeResult {
  const AdvanceTimeResult({this.runawayPetNames = const []});

  
  final List<String> runawayPetNames;
}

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

  Future<AdvanceTimeResult> call({
    Set<String> sleepingPetIds = const {},
  }) async {
    await _clock.advanceOneHour();
    final hour = _clock.hour;

    final runawayNames = await _updatePets(hour, sleepingPetIds);

    if (hour % GameRules.hoursPerDay == 0) {
      await _wallet.record(
        hour: hour,
        amount: GameRules.allowanceCoins,
        description: Messages.allowance,
      );
    }

    await _expeditions.completeFinishedExpeditions(hour);

    await _tracker.evaluate();

    return AdvanceTimeResult(runawayPetNames: runawayNames);
  }

  Future<List<String>> _updatePets(int hour, Set<String> sleepingIds) async {
    final pets = _pets.pets;
    if (pets.isEmpty) return const [];

    final survivors = <Pet>[];
    final runawayNames = <String>[];

    for (final pet in pets) {
      final onExpedition = _expeditions.isPetOnExpedition(pet.id);

      var next = _applyHourlyStats(
        pet,
        hour: hour,
        sleeping: sleepingIds.contains(pet.id),
        onExpedition: onExpedition,
      );
      if (!onExpedition) next = _updateSickHours(next);

      if (next.sickHours >= GameRules.runAwaySickHours) {
        runawayNames.add(next.name);
      } else {
        survivors.add(next);
      }
    }

    await _pets.replaceAll(survivors);
    return runawayNames;
  }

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

    // TW-12 (Bored): a pet that has not played for 12 hours loses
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

  Pet _updateSickHours(Pet pet) {
    return pet.copyWith(
      sickHours: pet.status == PetStatus.sakit ? pet.sickHours + 1 : 0,
    );
  }
}