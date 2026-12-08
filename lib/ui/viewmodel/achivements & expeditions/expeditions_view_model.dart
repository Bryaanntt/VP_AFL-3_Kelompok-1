import 'package:flutter/foundation.dart';

import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../domain/models/achievement & expedition/destination.dart';
import '../../../domain/models/achievement & expedition/expedition.dart';
import '../../../domain/models/achievement & expedition/pending_reward.dart';
import '../../../domain/models/pets & time/pet.dart';
import '../../../domain/results/action_result.dart';
import '../../../domain/rules/messages.dart';
import '../../../domain/usecases/expeditions/claim_reward_use_case.dart';
import '../../../domain/usecases/expeditions/start_expedition_use_case.dart';

/// State and actions for the Expeditions screen (UI-05, FR-EKS-01..05).
class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required ExpeditionRepository expeditions,
    required PetRepository pets,
    required GameClockRepository clock,
    required StartExpeditionUseCase startExpedition,
    required ClaimRewardUseCase claimReward,
  })  : _expeditions = expeditions,
        _pets = pets,
        _clock = clock,
        _startExpedition = startExpedition,
        _claimReward = claimReward {
    _expeditions.addListener(_onDependencyChanged);
    _pets.addListener(_onDependencyChanged);
    _clock.addListener(_onDependencyChanged);
    _syncSelectedPet();
  }

  final ExpeditionRepository _expeditions;
  final PetRepository _pets;
  final GameClockRepository _clock;
  final StartExpeditionUseCase _startExpedition;
  final ClaimRewardUseCase _claimReward;

  bool _isLoadingDestinations = false;
  String? _destinationsError;
  String? _claimError;
  String? _selectedPetId;
  final Set<String> _claimingIds = {};

  bool get isLoadingDestinations => _isLoadingDestinations;
  String? get destinationsError => _destinationsError;
  String? get claimError => _claimError;

  List<Destination> get destinations => _expeditions.destinations;
  List<Expedition> get runningExpeditions => _expeditions.runningExpeditions;
  List<PendingReward> get pendingRewards => _expeditions.pendingRewards;
  List<Pet> get pets => _pets.pets;
  int get currentHour => _clock.hour;

  String? get selectedPetId {
    _syncSelectedPet();
    return _selectedPetId;
  }

  Pet? get selectedPet {
    final id = selectedPetId;
    if (id == null) return null;
    return _pets.petById(id);
  }

  bool isClaiming(String rewardId) => _claimingIds.contains(rewardId);

  bool get isClaimingAny => _claimingIds.isNotEmpty;

  bool isPetOnExpedition(String petId) => _expeditions.isPetOnExpedition(petId);

  String petNameFor(String petId) => _pets.petById(petId)?.name ?? petId;

  int remainingHours(Expedition expedition) =>
      expedition.remainingHours(_clock.hour);

  void selectPet(String petId) {
    if (_selectedPetId == petId) return;
    _selectedPetId = petId;
    notifyListeners();
  }

  void clearClaimError() {
    if (_claimError == null) return;
    _claimError = null;
    notifyListeners();
  }

  /// Loads destinations from ExpeditionService (FR-EKS-01, NFR-UX-01).
  Future<void> loadDestinations() async {
    if (_isLoadingDestinations) return;
    _isLoadingDestinations = true;
    _destinationsError = null;
    notifyListeners();

    try {
      await _expeditions.fetchDestinations();
    } catch (_) {
      // NFR-ARS-09: turn service exceptions into screen state.
      _destinationsError = Messages.expeditionUnavailable;
    } finally {
      _isLoadingDestinations = false;
      notifyListeners();
    }
  }

  /// Sends the currently selected pet on [destination] (FR-EKS-02).
  Future<ActionResult> depart(Destination destination) async {
    final petId = selectedPetId;
    if (petId == null) {
      return const ActionRejected(Messages.noPetSelected);
    }
    return _startExpedition(petId: petId, destination: destination);
  }

  /// Claims [reward], guarding against double taps and turning server errors
  /// into [Messages.claimFailed] (FR-EKS-05, TC-19, NFR-ARS-09).
  Future<String?> claim(PendingReward reward) async {
    if (_claimingIds.contains(reward.id)) {
      return null;
    }
    _claimingIds.add(reward.id);
    _claimError = null;
    notifyListeners();

    try {
      await _claimReward(reward);
      return null;
    } on StateError {
      // Double tap or already claimed: ignore without showing an error banner.
      return null;
    } catch (_) {
      _claimError = Messages.claimFailed;
      return _claimError;
    } finally {
      _claimingIds.remove(reward.id);
      notifyListeners();
    }
  }

  void _onDependencyChanged() {
    _syncSelectedPet();
    notifyListeners();
  }

  void _syncSelectedPet() {
    final currentPets = _pets.pets;
    if (currentPets.isEmpty) {
      _selectedPetId = null;
      return;
    }
    if (_selectedPetId == null ||
        !currentPets.any((pet) => pet.id == _selectedPetId)) {
      _selectedPetId = currentPets.first.id;
    }
  }

  @override
  void dispose() {
    _expeditions.removeListener(_onDependencyChanged);
    _pets.removeListener(_onDependencyChanged);
    _clock.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
