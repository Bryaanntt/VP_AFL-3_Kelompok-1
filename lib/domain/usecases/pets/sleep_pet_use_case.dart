import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import 'advance_time_use_case.dart';

/// Outcome of Sleep: either a rule rejection, or success plus the names of
/// pets that ran away during the 3 hours (FR-PET-09).
class SleepPetResult {
  const SleepPetResult({
    required this.action,
    this.runawayPetNames = const [],
  });

  final ActionResult action;
  final List<String> runawayPetNames;
}

/// Sleep (FR-PET-04): the selected pet sleeps for 3 hours, so the global
/// clock advances 3 times. Each hour runs the full FR-WKT-02 steps through
/// [AdvanceTimeUseCase]; the other pets follow their own state.
class SleepPetUseCase {
  SleepPetUseCase({
    required PetRepository petRepository,
    required ExpeditionRepository expeditionRepository,
    required AdvanceTimeUseCase advanceTime,
  })  : _pets = petRepository,
        _expeditions = expeditionRepository,
        _advanceTime = advanceTime;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final AdvanceTimeUseCase _advanceTime;

  Future<SleepPetResult> call(String petId) async {
    final pet = _pets.petById(petId);
    if (pet == null) throw StateError('Pet $petId does not exist');

    // FR-PET-02: a pet on an expedition cannot receive any action.
    if (_expeditions.isPetOnExpedition(petId)) {
      return SleepPetResult(
        action: ActionResult.rejected(Messages.onExpedition),
      );
    }
    // FR-PET-04: rejected when Energy is 90 or more.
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