import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../models/achievement & expedition/destination.dart';
import '../../models/achievement & expedition/expedition.dart';
import '../../models/pet_stage.dart';
import '../../models/pet_status.dart';
import '../../results/action_result.dart';
import '../../rules/messages.dart';

/// Sends a pet on an expedition (FR-EKS-02, FR-EKS-03).
///
/// It never contacts the server: [Destination] was already loaded by the
/// Expeditions screen (FR-EKS-01).
class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required PetRepository pets,
    required ExpeditionRepository expeditions,
    required GameClockRepository clock,
  })  : _pets = pets,
        _expeditions = expeditions,
        _clock = clock;

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final GameClockRepository _clock;

  Future<ActionResult> call({
    required String petId,
    required Destination destination,
  }) async {
    final pet = _pets.petById(petId);
    if (pet == null) throw StateError('Pet $petId does not exist');

    // FR-EKS-02: the checks run in this exact order and stop at the first
    // rejection.

    // (1) Already on an expedition.
    if (_expeditions.isPetOnExpedition(petId)) {
      return const ActionRejected(Messages.onExpedition);
    }

    // (2) Stage too low. The 'minStage' string from the service matches the
    // PetStage enum names ('remaja', 'dewasa').
    final requiredStage = PetStage.values.byName(destination.minStage);
    if (!pet.stage.isAtLeast(requiredStage)) {
      return ActionRejected(
        requiredStage == PetStage.dewasa
            ? Messages.needAdultStage
            : Messages.needTeenStage,
      );
    }

    // (3) Only Sakit and Lapar block departure. Lelah is decided by (4).
    if (pet.status == PetStatus.sakit || pet.status == PetStatus.lapar) {
      return const ActionRejected(Messages.mustBeHealthy);
    }

    // (4) Not enough energy.
    if (pet.energy < destination.minEnergy) {
      return const ActionRejected(Messages.notEnoughEnergy);
    }

    final startHour = _clock.hour;
    final expedition = Expedition(
      id: 'exp_${petId}_$startHour',
      petId: petId,
      destinationId: destination.id,
      destinationName: destination.destinationName,
      startHour: startHour,
      endHour: startHour + destination.hours,
    );

    // Record the expedition FIRST. Everything above and the start of
    // addExpedition run without an await in between, so a second tap right
    // behind this one already sees the pet on an expedition and gets
    // rejection (1). If energy were deducted first, two quick taps could
    // both pass the checks and charge the energy twice.
    await _expeditions.addExpedition(expedition);

    final current = _pets.petById(petId) ?? pet;
    await _pets.updatePet(
      current.copyWith(energy: current.energy - destination.energyCost),
    );

    return const ActionSuccess();
  }
}