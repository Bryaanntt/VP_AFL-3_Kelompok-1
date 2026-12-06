import 'dart:convert';

import 'package:flutter/foundation.dart';

import 	'../../../domain/models/pet.dart';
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
    final raw = await _storage.getString(_storageKey);
    if (raw == null) {
      // Nothing saved yet: first launch.
      _pets = const [];
      _isNewGame = true;
    } else {
      final list = jsonDecode(raw) as List<dynamic>;
      _pets = List.unmodifiable(
        list.map((e) => _petFromJson(e as Map<String, dynamic>)),
      );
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
    await _storage.setString(
      _storageKey,
      jsonEncode(_pets.map(_petToJson).toList()),
    );
  }
}

// The storage format lives here, not in Pet, so the domain model stays free
// of persistence details. Every Pet field must be listed (NFR-DAT-01).
Map<String, dynamic> _petToJson(Pet pet) => {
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
    };

Pet _petFromJson(Map<String, dynamic> json) => Pet(
      id: json['id'] as String,
      name: json['name'] as String,
      hunger: json['hunger'] as int,
      happiness: json['happiness'] as int,
      energy: json['energy'] as int,
      age: json['age'] as int,
      carePoints: json['carePoints'] as int,
      lastPlayedHour: json['lastPlayedHour'] as int,
      sickHours: json['sickHours'] as int,
      lastVitaminDay: json['lastVitaminDay'] as int?,
    );