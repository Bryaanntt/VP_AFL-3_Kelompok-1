import 'package:flutter/foundation.dart';

import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../domain/models/achievement & expedition/expedition.dart';
import '../../../domain/models/pet.dart';
import '../../../domain/rules/messages.dart';
import '../../../domain/usecases/pets/advance_time_use_case.dart';
import '../../../domain/usecases/pets/sleep_pet_use_case.dart';

/// Screen state of the Pets tab. The View knows only this class (NFR-ARS-02).
/// Play, Feed and Adopt are added here once their use-cases exist.
class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required PetRepository petRepository,
    required GameClockRepository gameClockRepository,
    required ExpeditionRepository expeditionRepository,
    required AdvanceTimeUseCase advanceTime,
    required SleepPetUseCase sleepPet,
  })  : _petRepository = petRepository,
        _gameClockRepository = gameClockRepository,
        _expeditionRepository = expeditionRepository,
        _advanceTime = advanceTime,
        _sleepPet = sleepPet {
    // Repositories own the data (NFR-ARS-07). When it changes, the screen
    // rebuilds automatically.
    _petRepository.addListener(notifyListeners);
    _gameClockRepository.addListener(notifyListeners);
    _expeditionRepository.addListener(notifyListeners);
  }

  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;
  final ExpeditionRepository _expeditionRepository;
  final AdvanceTimeUseCase _advanceTime;
  final SleepPetUseCase _sleepPet;

  String? _selectedPetId;
  String? _snackBarMessage;
  bool _isBusy = false;

  List<Pet> get pets => _petRepository.pets;
  int get hour => _gameClockRepository.hour;

  /// True until the first pet exists: show the name screen (UI-01).
  bool get isNewGame => _petRepository.isNewGame;

  /// True while an action is running. The buttons must be disabled then.
  bool get isBusy => _isBusy;

  /// Message waiting to be shown in a SnackBar, or null.
  String? get snackBarMessage => _snackBarMessage;

  /// The selected pet. If it no longer exists (it ran away) or nothing was
  /// selected yet, the first pet is used. Null when the player has no pet.
  Pet? get selectedPet {
    final pets = _petRepository.pets;
    if (pets.isEmpty) return null;
    return _petRepository.petById(_selectedPetId ?? '') ?? pets.first;
  }

  /// The running expedition of [petId], or null if the pet is at home.
  /// The View shows "On expedition until Hour n" from [Expedition.endHour].
  Expedition? expeditionOf(String petId) {
    for (final e in _expeditionRepository.runningExpeditions) {
      if (e.petId == petId) return e;
    }
    return null;
  }

  void selectPet(String petId) {
    _selectedPetId = petId;
    notifyListeners();
  }

  /// Skip 1 hour (FR-WKT-01).
  Future<void> skipHour() => _run(() async {
        final result = await _advanceTime();
        _showRunaways(result.runawayPetNames);
      });

  /// Sleep: the selected pet sleeps for 3 hours (FR-PET-04).
  Future<void> sleep() => _run(() async {
        final pet = selectedPet;
        if (pet == null) return;
        final result = await _sleepPet(pet.id);
        if (!result.action.isSuccess) {
          _snackBarMessage = result.action.message;
        } else {
          _showRunaways(result.runawayPetNames);
        }
      });

  /// Called by the View after it showed the SnackBar.
  void clearSnackBarMessage() {
    _snackBarMessage = null;
  }

  /// Shared guard for every action: ignores a second tap while busy
  /// (NFR-UX-01) and always releases the busy flag.
  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy || _petRepository.pets.isEmpty) return;
    _isBusy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _showRunaways(List<String> names) {
    if (names.isEmpty) return;
    _snackBarMessage = names.map(Messages.petRanAway).join('\n');
  }

  @override
  void dispose() {
    _petRepository.removeListener(notifyListeners);
    _gameClockRepository.removeListener(notifyListeners);
    _expeditionRepository.removeListener(notifyListeners);
    super.dispose();
  }
}