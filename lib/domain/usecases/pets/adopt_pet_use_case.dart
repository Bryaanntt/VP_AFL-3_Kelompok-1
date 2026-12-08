import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/pet.dart';
import '../../models/pet_stage.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expeditions/achievement_tracker.dart';

/// Adds a pet. One use-case covers three situations:
///  - first launch (UI-01): the first pet is free, no conditions
///  - all pets ran away (FR-PET-08): one free pet, no conditions; coins and
///    inventory are kept
///  - normal adoption (FR-PET-07): costs [GameRules.adoptCost] coins
///
/// It needs the pets, the wallet and the clock, so it is a use-case
/// (NFR-ARS-05).
class AdoptPetUseCase {
  AdoptPetUseCase({
    required this._pets,
    required this._wallet,
    required this._clock,
    required this._tracker,
    String Function()? idGenerator,
  }) : _newId = idGenerator ?? _timestampId;

  final PetRepository _pets;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final AchievementTracker _tracker;

  /// Injectable so tests can get predictable ids later.
  final String Function() _newId;

  Future<ActionResult> call(String rawName) async {
    final current = _pets.pets;
    final isFree = current.isEmpty;

    // FR-PET-07: the checks run in this order, the first rejection stops.
    if (!isFree) {
      // (1) Maximum number of pets.
      if (current.length >= GameRules.maxPets) {
        return ActionResult.rejected(Messages.maxPets);
      }
      // (2) At least one Teen or Adult pet.
      final hasTeen = current.any((p) => p.stage.isAtLeast(PetStage.remaja));
      if (!hasTeen) {
        return ActionResult.rejected(Messages.needTeenPet);
      }
      // (3) Enough coins.
      if (_wallet.balance < GameRules.adoptCost) {
        return ActionResult.rejected(Messages.notEnoughCoins);
      }
    }

  /// The lowest look that no current pet uses, so up to 3 pets always look
  /// different from each other.
  int freeAppearance(List<Pet> current) {
    final used = current.map((p) => p.appearance).toSet();
    for (var i = 0; i < GameRules.petAppearanceCount; i++) {
      if (!used.contains(i)) return i;
    }
    return current.length % GameRules.petAppearanceCount;
  }
  
    // FR-PET-01: 1-12 characters and unique. Spaces around are ignored and
    // the uniqueness check ignores upper/lower case.
    final name = rawName.trim();
    if (name.length < GameRules.petNameMinLength ||
        name.length > GameRules.petNameMaxLength) {
      return ActionResult.rejected(Messages.petNameLength);
    }
    final taken = current.any((p) => p.name.toLowerCase() == name.toLowerCase());
    if (taken) {
      return ActionResult.rejected(Messages.petNameTaken);
    }

    final hour = _clock.hour;

    // Pay first, so a pet is never created without paying. Every coin
    // change is a transaction (FR-TKO-05).
    if (!isFree) {
      final paid = await _wallet.record(
        hour: hour,
        amount: -GameRules.adoptCost,
        description: Messages.adopt(name),
      );
      if (!paid.isSuccess) return paid;
    }

      await _pets.addPet(
      Pet.newborn(
        id: _newId(),
        name: name,
        currentHour: hour,
        appearance: freeAppearance(current),
      ),
    );

    // Keluarga Besar may unlock when the 3rd pet arrives (FR-PCP-02).
    await _tracker.evaluate();
    return ActionResult.success();
  }
}

String _timestampId() => 'pet_${DateTime.now().microsecondsSinceEpoch}';