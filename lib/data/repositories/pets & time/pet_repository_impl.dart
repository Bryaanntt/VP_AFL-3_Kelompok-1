import 'package:flutter/foundation.dart';

import '../../../domain/models/pet.dart';
import '../../services/storage_service.dart';
import 'pet_repository.dart';

class PetRepositoryImpl extends ChangeNotifier implements PetRepository {
  PetRepositoryImpl(this._storage);

  static const String _storageKey = 'pets';

  final StorageService _storage;

  List<Pet> _pets = const [];
  bool _isNewGame = true;

  @override
  List<Pet> get pets => _pets;

  @override
  bool get isNewGame => _isNewGame;

  @override
  Pet? petById(String id) {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  @override
  Future<void> load() async {
    // The service gives raw Maps. The repository turns them into Pet
    // objects, so nothing above this layer ever sees a Map.
    final rawList = _storage.getObjectList(_storageKey);
    if (rawList == null) {
      // Nothing saved yet: first launch.
      _pets = const [];
      _isNewGame = true;
    } else {
      _pets = List.unmodifiable(rawList.map(_petFromMap));
      _isNewGame = false;
    }
    notifyListeners();
  }

  @override
  Future<void> addPet(Pet pet) => _commit([..._pets, pet]);

  @override
  Future<void> updatePet(Pet pet) async {
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index == -1) {
      throw StateError('Pet ${pet.id} does not exist');
    }
    await _commit([..._pets]..[index] = pet);
  }

  @override
  Future<void> replaceAll(List<Pet> pets) => _commit(pets);

  /// Updates memory first and notifies, then saves, so the UI is not
  /// blocked by storage.
  Future<void> _commit(List<Pet> next) async {
    _pets = List.unmodifiable(next);
    _isNewGame = false;
    notifyListeners();
    await _storage.setObjectList(_storageKey, _pets.map(_petToMap).toList());
  }
}

// Map <-> Pet conversion lives here, so the domain model stays free of
// storage details. Every Pet field must be listed (NFR-DAT-01).
Map<String, dynamic> _petToMap(Pet pet) => {
      'id': pet.id,
      'name': pet.name,
      'hunger': pet.hunger,
      'happiness': pet.happiness,
      'energy': pet.energy,
      'age': pet.age,
      'carePoints': pet.carePoints,
      'lastPlayedHour': pet.lastPlayedHour,
      'sickHours': pet.sickHours,
      'lastVitaminDay': pet.lastVitaminDay,
      'appearance': pet.appearance,
    };

Pet _petFromMap(Map<String, dynamic> map) => Pet(
      id: map['id'] as String,
      name: map['name'] as String,
      hunger: map['hunger'] as int,
      happiness: map['happiness'] as int,
      energy: map['energy'] as int,
      age: map['age'] as int,
      carePoints: map['carePoints'] as int,
      lastPlayedHour: map['lastPlayedHour'] as int,
      sickHours: map['sickHours'] as int,
      lastVitaminDay: map['lastVitaminDay'] as int?,
      appearance: map['appearance'] as int? ?? 0,
    );