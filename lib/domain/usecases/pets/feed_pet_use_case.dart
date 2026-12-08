import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../models/pets & time/pet.dart';
import '../../models/pets & time/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expeditions/achievement_tracker.dart';

/// Feed (FR-PET-05, FR-PET-06)
class FeedPetUseCase {
  FeedPetUseCase({
    required PetRepository petRepository,
    required ExpeditionRepository expeditionRepository,
    required InventoryRepository inventoryRepository,
    required GameClockRepository gameClockRepository,
    required AchievementTracker achievementTracker,
  })  : _pets = petRepository,
        _expeditions = expeditionRepository,
        _inventory = inventoryRepository,
        _clock = gameClockRepository,
        _tracker = achievementTracker;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;
  final AchievementTracker _tracker;

  Future<ActionResult> call({
    required String petId,
    required String itemId,
  }) async {
    final pet = _pets.petById(petId);
    if (pet == null) throw StateError('Pet $petId does not exist');
    // The View only offers feedable items, so this is a programming error.
    if (!GameRules.feedableItemIds.contains(itemId)) {
      throw ArgumentError.value(itemId, 'itemId', 'is not feedable');
    }

    // FR-PET-02: a pet on an expedition cannot receive any action.
    if (_expeditions.isPetOnExpedition(petId)) {
      return ActionResult.rejected(Messages.onExpedition);
    }

    // FR-PET-05: checks run in this order and stop at the first rejection.
    final isMedicine = itemId == GameRules.obatItemId;
    final isSick = pet.status == PetStatus.sakit;

    if (_inventory.quantityOf(itemId) < 1) {
      return ActionResult.rejected(Messages.outOfStock);
    }
    if (isSick && !isMedicine) {
      return ActionResult.rejected(Messages.sickGiveMedicine);
    }
    if (!isSick && isMedicine) {
      return ActionResult.rejected(Messages.notSick);
    }
    if (GameRules.foodItemIds.contains(itemId) &&
        pet.hunger < GameRules.minHungerToEat) {
      return ActionResult.rejected(Messages.stillFull);
    }
    if (itemId == GameRules.vitaminItemId &&
        pet.lastVitaminDay == _clock.day) {
      return ActionResult.rejected(Messages.vitaminAlreadyTaken);
    }

    if (!await _inventory.remove(itemId, 1)) {
      return ActionResult.rejected(Messages.outOfStock);
    }
    final next = _applyEffect(pet, itemId);
    await _pets.updatePet(next);

    // Achievements (FR-PCP-02).
    await _tracker.onFeedSucceeded();
    if (isMedicine) {
      await _tracker.onMedicineGiven(before: pet, after: next);
    }
    await _tracker.evaluate();
    return ActionResult.success();
  }

  Pet _applyEffect(Pet pet, String itemId) {
    final cp = pet.carePoints + GameRules.carePointsPerAction;
    return switch (itemId) {
      GameRules.biskuitItemId => pet.copyWith(
          hunger: pet.hunger - GameRules.biskuitHungerReduction,
          carePoints: cp,
        ),
      GameRules.ikanItemId => pet.copyWith(
          hunger: pet.hunger - GameRules.ikanBakarHungerReduction,
          carePoints: cp,
        ),
      GameRules.obatItemId => pet.copyWith(
          hunger: pet.hunger - GameRules.obatHungerReduction,
          happiness: pet.happiness + GameRules.obatHappinessGain,
          carePoints: cp,
        ),
      GameRules.vitaminItemId => pet.copyWith(
          energy: pet.energy + GameRules.vitaminEnergyGain,
          carePoints: cp,
          lastVitaminDay: _clock.day,
        ),
      _ => throw ArgumentError.value(itemId, 'itemId'),
    };
  }
}