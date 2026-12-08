import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/pet_stage.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expeditions/achievement_tracker.dart';

/// Play (FR-PET-03). Time does not advance. Needs the pet, the inventory
/// (Bola), the wallet (coins) and the clock, so it is a use-case
/// (NFR-ARS-05).
class PlayPetUseCase {
  PlayPetUseCase({
    required PetRepository petRepository,
    required ExpeditionRepository expeditionRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required GameClockRepository gameClockRepository,
    required AchievementTracker achievementTracker,
  })  : _pets = petRepository,
        _expeditions = expeditionRepository,
        _inventory = inventoryRepository,
        _wallet = walletRepository,
        _clock = gameClockRepository,
        _tracker = achievementTracker;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final AchievementTracker _tracker;

  Future<ActionResult> call(String petId) async {
    final pet = _pets.petById(petId);
    if (pet == null) throw StateError('Pet $petId does not exist');

    // FR-PET-02: a pet on an expedition cannot receive any action.
    if (_expeditions.isPetOnExpedition(petId)) {
      return ActionResult.rejected(Messages.onExpedition);
    }
    // FR-PET-03: rejected when Sakit, then when Energy is too low.
    if (pet.status == PetStatus.sakit) {
      return ActionResult.rejected(Messages.petSick);
    }
    if (pet.energy < GameRules.playMinEnergy) {
      return ActionResult.rejected(Messages.tooTired);
    }

    final hour = _clock.hour;
    // Bola applies to every pet and is never consumed.
    final hasBall = _inventory.quantityOf(GameRules.bolaItemId) > 0;
    // Coins depend on the stage BEFORE this Play adds its care point.
    final coins = _coinsFor(pet.stage);

    final next = pet.copyWith(
      happiness: pet.happiness +
          (hasBall
              ? GameRules.playHappinessGainWithBall
              : GameRules.playHappinessGain),
      energy: pet.energy - GameRules.playEnergyCost,
      hunger: pet.hunger + GameRules.playHungerGain,
      carePoints: pet.carePoints + GameRules.carePointsPerAction,
      lastPlayedHour: hour, // used by TW-12 (Bored)
    );
    await _pets.updatePet(next);

    // Every coin change is a transaction (FR-TKO-05).
    await _wallet.record(
      hour: hour,
      amount: coins,
      description: Messages.play,
    );

    // CP increased, so Tumbuh Dewasa may unlock (FR-PCP-02).
    await _tracker.evaluate();
    return ActionResult.success();
  }

  int _coinsFor(PetStage stage) => switch (stage) {
        PetStage.bayi => GameRules.playCoinsBayi,
        PetStage.remaja => GameRules.playCoinsRemaja,
        PetStage.dewasa => GameRules.playCoinsDewasa,
      };
}