import 'package:flutter/foundation.dart';

import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/pets & time/pet_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../domain/models/achievement & expedition/expedition.dart';
import '../../../domain/models/pets & time/pet.dart';
import '../../../domain/results/action_result.dart';
import '../../../domain/rules/game_rules.dart';
import '../../../domain/rules/messages.dart';
import '../../../domain/usecases/pets/advance_time_use_case.dart';
import '../../../domain/usecases/pets/feed_pet_use_case.dart';
import '../../../domain/usecases/pets/play_pet_use_case.dart';
import '../../../domain/usecases/pets/sleep_pet_use_case.dart';
import '../../../domain/usecases/pets/adopt_pet_use_case.dart';

/// One row of the Feed dialog: an inventory item the pet can eat.
class FeedChoice {
  const FeedChoice({
    required this.itemId,
    required this.name,
    required this.quantity,
  });

  final String itemId;
  final String name;
  final int quantity;
}

/// Screen state of the Pets tab. The View knows only this class (NFR-ARS-02).
class PetViewModel extends ChangeNotifier {
    PetViewModel({
    required this._petRepository,
    required this._gameClockRepository,
    required this._expeditionRepository,
    required this._inventoryRepository,
    required this._advanceTime,
    required this._sleepPet,
    required this._playPet,
    required this._feedPet,
    required this._adoptPet,
  }) {
    // Repositories own the data (NFR-ARS-07). When it changes, the screen
    // rebuilds automatically.
    _petRepository.addListener(notifyListeners);
    _gameClockRepository.addListener(notifyListeners);
    _expeditionRepository.addListener(notifyListeners);
    _inventoryRepository.addListener(notifyListeners);
  }

  final PetRepository _petRepository;
  final GameClockRepository _gameClockRepository;
  final ExpeditionRepository _expeditionRepository;
  final InventoryRepository _inventoryRepository;
  final AdvanceTimeUseCase _advanceTime;
  final SleepPetUseCase _sleepPet;
  final PlayPetUseCase _playPet;
  final FeedPetUseCase _feedPet;
  final AdoptPetUseCase _adoptPet;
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

  /// Items the player can give with Feed, taken from the inventory (UI-02).
  List<FeedChoice> get feedChoices => [
        for (final entry in _inventoryRepository.entries)
          if (GameRules.feedableItemIds.contains(entry.itemId) &&
              entry.quantity > 0)
            FeedChoice(
              itemId: entry.itemId,
              name: GameRules.itemNames[entry.itemId] ?? entry.itemId,
              quantity: entry.quantity,
            ),
      ];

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
        if (_petRepository.pets.isEmpty) return;
        final result = await _advanceTime();
        _showRunaways(result.runawayPetNames);
      });

  /// Sleep: the selected pet sleeps for 3 hours (FR-PET-04).
  Future<void> sleep() => _run(() async {
        final pet = selectedPet;
        if (pet == null) return;
        final result = await _sleepPet(pet.id);
        _showRejection(result.action);
        if (result.action.isSuccess) _showRunaways(result.runawayPetNames);
      });

  /// Play with the selected pet (FR-PET-03).
  Future<void> play() => _run(() async {
        final pet = selectedPet;
        if (pet == null) return;
        _showRejection(await _playPet(pet.id));
      });

  /// Give [itemId] from the inventory to the selected pet (FR-PET-05).
  Future<void> feed(String itemId) => _run(() async {
        final pet = selectedPet;
        if (pet == null) return;
        _showRejection(await _feedPet(petId: pet.id, itemId: itemId));
      });

  /// Adopt a pet named [name]. Used for the first pet (UI-01), free
  /// adoption after all pets ran away (FR-PET-08) and normal adoption
  /// (FR-PET-07). Returns true when the pet was added, so the View can close
  /// its dialog or leave the name screen.
  Future<bool> adopt(String name) async {
    var adopted = false;
    await _run(() async {
      final result = await _adoptPet(name);
      _showRejection(result);
      adopted = result.isSuccess;
    });
    return adopted;
  }

  /// Called by the View after it showed the SnackBar.
  void clearSnackBarMessage() {
    _snackBarMessage = null;
  }

  /// Shared guard for every action: ignores a second tap while busy
  /// (NFR-UX-01) and always releases the busy flag.
  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();
    try {
      await action();
    } catch (error, stackTrace) {
      debugPrint('PetViewModel action failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _snackBarMessage = Messages.unexpectedError;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void _showRejection(ActionResult result) {
    if (!result.isSuccess) _snackBarMessage = result.message;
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
    _inventoryRepository.removeListener(notifyListeners);
    super.dispose();
  }
}