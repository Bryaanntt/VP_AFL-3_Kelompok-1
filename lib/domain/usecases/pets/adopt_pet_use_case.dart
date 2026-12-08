import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/pets & time/pet.dart';
import '../../models/pets & time/pet_stage.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import '../expedition/achievement_tracker.dart';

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

  final String Function() _newId;

  Future<ActionResult> call(String rawName) async {
    final current = _pets.pets;
    final isFree = current.isEmpty;

    // FR-PET-07
    if (!isFree) {
      if (current.length >= GameRules.maxPets) {
        return ActionResult.rejected(Messages.maxPets);
      }
      final hasTeen = current.any((p) => p.stage.isAtLeast(PetStage.remaja));
      if (!hasTeen) {
        return ActionResult.rejected(Messages.needTeenPet);
      }
      if (_wallet.balance < GameRules.adoptCost) {
        return ActionResult.rejected(Messages.notEnoughCoins);
      }
    }

    int freeAppearance(List<Pet> current) {
      final used = current.map((p) => p.appearance).toSet();
      for (var i = 0; i < GameRules.petAppearanceCount; i++) {
        if (!used.contains(i)) return i;
      }
      return current.length % GameRules.petAppearanceCount;
    }

    final name = rawName.trim();
    if (name.length < GameRules.petNameMinLength ||
        name.length > GameRules.petNameMaxLength) {
      return ActionResult.rejected(Messages.petNameLength);
    }
    final taken = current.any(
      (p) => p.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) {
      return ActionResult.rejected(Messages.petNameTaken);
    }

    final hour = _clock.hour;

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

    await _tracker.evaluate();
    return ActionResult.success();
  }
}

String _timestampId() => 'pet_${DateTime.now().microsecondsSinceEpoch}';
