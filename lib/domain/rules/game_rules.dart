/// Every game rule number lives here and nowhere else (NFR-ARS-10), so
/// changing one rule means changing one line.
///
/// Each module keeps its own numbers in its own section: Module A (Pets and
/// time), Module B (Shop and wallet), Module C (Expeditions and
/// achievements).
class GameRules {
  const GameRules._();

  // Module A: Pets and time

  // Stat bounds (all pets)
  static const int statMin = 0;
  static const int statMax = 100;

  // Initial values of a new pet
  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;

  // Status thresholds (checked top to bottom: sakit, lapar, lelah)
  static const int sickHungerMin = 80;
  static const int sickHappinessMax = 10;
  static const int hungryHungerMin = 50;
  static const int tiredEnergyMax = 20;

  // Stage thresholds
  static const int teenAgeMin = 24;
  static const int adultAgeMin = 72;
  static const int adultCarePointsMin = 30;

  // Time
  static const int initialHour = 0;
  static const int hoursPerDay = 24;
  static const int sleepHours = 3;

  // Hourly stat changes (FR-WKT-03). Magnitudes are positive, the use-case
  // decides the direction.
  // At home. TW-01 (Greedy cat): Hunger +12 per hour, the SRS base value is 10.
  static const int homeHungerGain = 12;
  static const int homeHappinessLoss = 5;
  static const int homeEnergyLoss = 5;
  // Sleeping (Happiness unchanged)
  static const int sleepEnergyGain = 20;
  static const int sleepHungerGain = 5;
  // On expedition (only Hunger changes)
  static const int expeditionHungerGain = 5;

  // TW-12 (Bored): a pet that has not played for [boredAfterHours] hours
  // loses [boredHappinessLoss] extra Happiness every hour.
  static const int boredAfterHours = 12;
  static const int boredHappinessLoss = 10;

  // Daily allowance (FR-WKT-04), paid when the clock reaches a multiple of
  // [hoursPerDay].
  static const int allowanceCoins = 20;

  // Care points gained per successful Play or Feed
  static const int carePointsPerAction = 1;

  // Play (FR-PET-03)
  static const int playHappinessGain = 15;
  static const int playHappinessGainWithBall = 25;
  static const int playEnergyCost = 10;
  static const int playHungerGain = 5;
  static const int playMinEnergy = 15; // rejected when Energy is below this
  static const int playCoinsBayi = 3;
  static const int playCoinsRemaja = 5;
  static const int playCoinsDewasa = 8;

  // Sleep (FR-PET-04): rejected when Energy is at or above this
  static const int sleepRejectEnergyMin = 90;

  // Feed (FR-PET-05, FR-PET-06)
  static const int minHungerToEat = 10; // food rejected when Hunger is below this
  static const int biskuitHungerReduction = 15;
  static const int ikanBakarHungerReduction = 35;
  static const int obatHungerReduction = 30;
  static const int obatHappinessGain = 30;
  static const int vitaminEnergyGain = 40;

  // Item ids (same ids as ShopService). Feed needs them to apply effects.
  // biskuitItemId and bolaItemId are defined in Module B.
  static const String ikanItemId = 'ikan';
  static const String obatItemId = 'obat';
  static const String vitaminItemId = 'vitamin';

  // Food is rejected with "Masih kenyang" when Hunger is low (FR-PET-05).
  static const Set<String> foodItemIds = {biskuitItemId, ikanItemId};

  // Items that can be given through Feed. Bola is a toy, not feedable.
  static const Set<String> feedableItemIds = {
    biskuitItemId,
    ikanItemId,
    obatItemId,
    vitaminItemId,
  };

  // Display names for the Feed choices. The shop catalog is only loaded when
  // the Shop tab opens, so the Pets tab cannot depend on it.
  static const Map<String, String> itemNames = {
    biskuitItemId: 'Biskuit',
    ikanItemId: 'Ikan Bakar',
    obatItemId: 'Obat',
    vitaminItemId: 'Vitamin',
    bolaItemId: 'Bola',
  };

  // Adoption and naming (FR-PET-01, FR-PET-07, UI-01)
  static const int adoptCost = 150;
  static const int maxPets = 3;
  static const int petNameMinLength = 1;
  static const int petNameMaxLength = 12;

  // Number of different looks a pet can have (see PetAvatar)
  static const int petAppearanceCount = 3;

  // Running away (FR-PET-09)
  static const int runAwaySickHours = 24;

  // Module B: Shop and wallet
  static const int startingCoins = 100;
  static const int startingBiskuit = 2;
  static const int walletHistoryLimit = 20;
  static const int inventoryCapacity = 10;
  static const int maxBolaOwned = 1;
  static const int maxBuyQuantity = 99;
  static const String biskuitItemId = 'biskuit';
  static const String bolaItemId = 'bola';
  static const int sellRefundPercent = 50;
  static const Map<String, int> itemPrices = {
    'biskuit': 10,
    'ikan': 25,
    'obat': 40,
    'vitamin': 35,
    'bola': 30,
  };

  // Module C: Expeditions and achievements

  // Full bag on claim: the reward item becomes coins worth this percent
  // of its price (FR-EKS-05)
  static const int fullBagRewardPercent = 50;

  // Coin reward for each achievement (SRS 3.5)
  static const int rewardFirstFriend = 10;
  static const int rewardVet = 15;
  static const int rewardExplorer = 30;
  static const int rewardBigFamily = 50;
  static const int rewardGrownUp = 40;
  static const int rewardTycoon = 20;

  // Unlock conditions (used by AchievementTracker)
  static const int explorerClaimTarget = 3;
  static const int bigFamilyPetTarget = 3;
  static const int tycoonBalanceTarget = 300;
}