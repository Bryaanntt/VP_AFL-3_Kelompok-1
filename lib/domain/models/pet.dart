import '../rules/game_rules.dart';
import 'pet_stage.dart';
import 'pet_status.dart';

/// Immutable pet data. Status and stage are derived, never stored
/// (NFR-ARS-08). Every change goes through [copyWith] (NFR-ARS-11).
class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.hunger,
    required this.happiness,
    required this.energy,
    required this.age,
    required this.carePoints,
    required this.lastPlayedHour,
    this.sickHours = 0,
    this.lastVitaminDay,
    this.appearance = 0,
  })  : assert(hunger >= GameRules.statMin && hunger <= GameRules.statMax),
        assert(
          happiness >= GameRules.statMin && happiness <= GameRules.statMax,
        ),
        assert(energy >= GameRules.statMin && energy <= GameRules.statMax);

  /// A new pet (first pet or adoption) with the initial values of the SRS.
  /// [currentHour] is the game hour at creation time.
  factory Pet.newborn({
    required String id,
    required String name,
    required int currentHour,
    int appearance = 0,
  }) {
    return Pet(
      id: id,
      name: name,
      hunger: GameRules.initialHunger,
      happiness: GameRules.initialHappiness,
      energy: GameRules.initialEnergy,
      age: 0,
      carePoints: 0,
      lastPlayedHour: currentHour,
      appearance: appearance,
    );
  }

  /// Stable identity. Names are unique too (FR-PET-01), but an id keeps
  /// references from other modules (e.g. expeditions) valid.
  final String id;
  final String name;

  /// Stats, always between GameRules.statMin and GameRules.statMax.
  final int hunger;
  final int happiness;
  final int energy;

  /// Age in game hours.
  final int age;

  /// Care points (CP, Poin Perawatan).
  final int carePoints;

  /// Game hour of the last Play, used by TW-12 (Bored).
  final int lastPlayedHour;

  /// Consecutive sick hours, used for running away (FR-PET-09).
  final int sickHours;

  /// Game day of the last Vitamin given to this pet, or null if never
  /// (once per pet per day, FR-PET-05).
  final int? lastVitaminDay;

  /// Which look the pet has, from 0 to GameRules.petAppearanceCount - 1.
  /// Part of the pet's identity like [name], so it is stored and cannot be
  /// changed by [copyWith].
  final int appearance;

  /// Checked top to bottom, the first match wins.
  PetStatus get status {
    if (hunger >= GameRules.sickHungerMin ||
        happiness <= GameRules.sickHappinessMax) {
      return PetStatus.sakit;
    }
    if (hunger >= GameRules.hungryHungerMin) return PetStatus.lapar;
    if (energy <= GameRules.tiredEnergyMax) return PetStatus.lelah;
    return PetStatus.sehat;
  }

  PetStage get stage {
    if (age >= GameRules.adultAgeMin &&
        carePoints >= GameRules.adultCarePointsMin) {
      return PetStage.dewasa;
    }
    if (age >= GameRules.teenAgeMin) return PetStage.remaja;
    return PetStage.bayi;
  }

  /// Stats passed here are clamped, so callers can add or subtract freely.
  /// [id] cannot be changed. [lastVitaminDay] can be set but not cleared.
  Pet copyWith({
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? age,
    int? carePoints,
    int? lastPlayedHour,
    int? sickHours,
    int? lastVitaminDay,
  }) {
    return Pet(
      id: id,
      name: name ?? this.name,
      hunger: _clampStat(hunger ?? this.hunger),
      happiness: _clampStat(happiness ?? this.happiness),
      energy: _clampStat(energy ?? this.energy),
      age: age ?? this.age,
      carePoints: carePoints ?? this.carePoints,
      lastPlayedHour: lastPlayedHour ?? this.lastPlayedHour,
      sickHours: sickHours ?? this.sickHours,
      lastVitaminDay: lastVitaminDay ?? this.lastVitaminDay,
      appearance: appearance,
    );
  }

  static int _clampStat(int value) =>
      value.clamp(GameRules.statMin, GameRules.statMax).toInt();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pet &&
          other.id == id &&
          other.name == name &&
          other.hunger == hunger &&
          other.happiness == happiness &&
          other.energy == energy &&
          other.age == age &&
          other.carePoints == carePoints &&
          other.lastPlayedHour == lastPlayedHour &&
          other.sickHours == sickHours &&
          other.lastVitaminDay == lastVitaminDay &&
          other.appearance == appearance;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        hunger,
        happiness,
        energy,
        age,
        carePoints,
        lastPlayedHour,
        sickHours,
        lastVitaminDay,
        appearance,
      );
}