import 'package:flutter/foundation.dart';

import '../../../domain/models/pets & time/pet.dart';

/// Single owner of all pet data (NFR-ARS-07). Listeners are notified after
/// every change, so screens and other modules update automatically.
/// Other modules depend on this abstract class only (NFR-ARS-06).
abstract class PetRepository implements Listenable {
  /// All pets the player owns (0 to 3). The list is unmodifiable.
  List<Pet> get pets;

  /// True until a pet has ever been saved. This tells the first launch
  /// (UI-01, ask for a name) apart from "all pets ran away" (FR-PET-08,
  /// free adoption): in the second case the saved list exists but is empty.
  bool get isNewGame;

  Pet? petById(String id);

  Future<void> load();

  Future<void> addPet(Pet pet);

  Future<void> updatePet(Pet pet);

  Future<void> replaceAll(List<Pet> pets);
}
