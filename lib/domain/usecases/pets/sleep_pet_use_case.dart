import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import 'advance_time_use_case.dart';

/// (FR-PET-09).
class SleepPetResult {
  const SleepPetResult({
    required this.action,
    this.runawayPetNames = const [],
  });

  final ActionResult action;
  final List<String> runawayPetNames;
}

/// Sleep (FR-PET-04)
class SleepPetUseCase {
    SleepPetUseCase({
    required PetRepository petRepository,
    required ExpeditionRepository expeditionRepository,
    required this._advanceTime,
  })  : _pets = petRepository,
        _expeditions = expeditionRepository;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final AdvanceTimeUseCase _advanceTime;

  Future<SleepPetResult> call(String petId) async {
    final pet = _pets.petById(petId);
    if (pet == null) throw StateError('Pet $petId does not exist');

    if (_expeditions.isPetOnExpedition(petId)) {
      return SleepPetResult(
        action: ActionResult.rejected(Messages.onExpedition),
      );
    }
    
    if (pet.energy >= GameRules.sleepRejectEnergyMin) {
      return SleepPetResult(
        action: ActionResult.rejected(Messages.notSleepy),
      );
    }

    final runawayNames = <String>[];
    for (var i = 0; i < GameRules.sleepHours; i++) {
      final result = await _advanceTime(sleepingPetIds: {petId});
      runawayNames.addAll(result.runawayPetNames);
    }
    return SleepPetResult(
      action: ActionResult.success(),
      runawayPetNames: runawayNames,
    );
  }
}