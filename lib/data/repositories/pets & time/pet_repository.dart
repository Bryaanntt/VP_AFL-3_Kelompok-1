import 'package:flutter/foundation.dart';

import '../../../domain/models/pet.dart';

/// Single owner of all pet data (NFR-ARS-07). Listeners are notified after
/// every change, so screens and other modules update automatically.
///
/// Other modules depend on this abstract class only (NFR-ARS-06).
abstract class PetRepository implements Listenable {
  /// All pets the player owns (0 to 3). The list is unmodifiable.
  List<Pet> get pets;

  /// True until a pet has ever been saved. This tells the first launch
  /// (UI-01, ask for a name) apart from "all pets ran away" (FR-PET-08,
  /// free adoption): in the second case the saved list exists but is empty.
  bool get isNewGame;

  /// The pet with [id], or null if it does not exist.
  Pet? petById(String id);

  /// Reads the saved pets from storage. Call once at startup.
  Future<void> load();

  /// Adds [pet]. The limits (max 3 pets, unique names) are rules for the
  /// use-cases, not for the repository.
  Future<void> addPet(Pet pet);

  /// Replaces the pet that has the same id as [pet].
  /// Throws [StateError] if no such pet exists.
  Future<void> updatePet(Pet pet);

  /// Replaces all pets at once with a single notification. Used by the
  /// hourly update, which changes every pet and may remove runaway pets.
  Future<void> replaceAll(List<Pet> pets);
}