import '../../rules/game_rules.dart';
import 'pet_stage.dart';
import 'pet_status.dart';

/// (NFR-ARS-08)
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

  final String id;
  final String name;

  final int hunger;
  final int happiness;
  final int energy;

  final int age;

  final int carePoints;

  final int lastPlayedHour;

  /// Consecutive sick hours, used for running away (FR-PET-09).
  final int sickHours;

  /// Game day of the last Vitamin given to this pet, or null if never (once per pet per day, FR-PET-05).
  final int? lastVitaminDay;

  final int appearance;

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