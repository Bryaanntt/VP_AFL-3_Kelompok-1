class GameRules {
  const GameRules._();

  // Stat bounds (all pets)
  static const int statMin = 0;
  static const int statMax = 100;

  // Initial values of a new pet
  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;

  // Status thresholds
  static const int sickHungerMin = 80;
  static const int sickHappinessMax = 10;
  static const int hungryHungerMin = 50;
  static const int tiredEnergyMax = 20;

  // Stage thresholds
  static const int teenAgeMin = 24;
  static const int adultAgeMin = 72;
  static const int adultCarePointsMin = 30;
}