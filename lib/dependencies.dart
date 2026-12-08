import 'data/repositories/achievement & expedition/achievement_repository.dart';
import 'data/repositories/achievement & expedition/achievement_repository_local.dart';
import 'data/repositories/achievement & expedition/expedition_repository.dart';
import 'data/repositories/achievement & expedition/expedition_repository_local.dart';
import 'data/repositories/pets & time/game_clock_repository.dart';
import 'data/repositories/pets & time/game_clock_repository_impl.dart';
import 'data/repositories/pets & time/pet_repository.dart';
import 'data/repositories/pets & time/pet_repository_impl.dart';
import 'data/repositories/shop & wallet/inventory_repository.dart';
import 'data/repositories/shop & wallet/inventory_repository_local.dart';
import 'data/repositories/shop & wallet/shop_repository.dart';
import 'data/repositories/shop & wallet/shop_repository_local.dart';
import 'data/repositories/shop & wallet/wallet_repository.dart';
import 'data/repositories/shop & wallet/wallet_repository_local.dart';
import 'data/services/expedition/expedition_service.dart';
import 'data/services/shop/shop_service.dart';
import 'data/services/storage_service.dart';
import 'domain/usecases/expedition/achievement_tracker.dart';
import 'domain/usecases/expedition/claim_reward_use_case.dart';
import 'domain/usecases/expedition/start_expedition_use_case.dart';
import 'domain/usecases/pets/adopt_pet_use_case.dart';
import 'domain/usecases/pets/advance_time_use_case.dart';
import 'domain/usecases/pets/feed_pet_use_case.dart';
import 'domain/usecases/pets/play_pet_use_case.dart';
import 'domain/usecases/pets/sleep_pet_use_case.dart';
import 'domain/usecases/shop/buy_item_use_case.dart';
import 'domain/usecases/shop/sell_item_use_case.dart';
import 'ui/viewmodel/achievement & expedition/achievement_view_model.dart';
import 'ui/viewmodel/achievement & expedition/expedition_view_model.dart';
import 'ui/viewmodel/pets & time/pet_view_model.dart';
import 'ui/viewmodel/shared/status_bar_view_model.dart';
import 'ui/viewmodel/shop & wallet/shop_view_model.dart';
import 'ui/viewmodel/shop & wallet/wallet_view_model.dart';

/// The objects the app needs, typed as abstract repositories so nothing
/// outside this file knows the concrete classes (NFR-ARS-06).
class Dependencies {
  const Dependencies({
    required this.petRepository,
    required this.gameClockRepository,
    required this.walletRepository,
    required this.inventoryRepository,
    required this.shopRepository,
    required this.buyItemUseCase,
    required this.sellItemUseCase,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionRepository,
    required this.achievementRepository,
    required this.achievementTracker,
    required this.expeditionViewModel,
    required this.achievementViewModel,
    required this.petViewModel,
    required this.statusBarViewModel,
  });

  final PetRepository petRepository;
  final GameClockRepository gameClockRepository;
  final WalletRepository walletRepository;
  final InventoryRepository inventoryRepository;
  final ShopRepository shopRepository;
  final BuyItemUseCase buyItemUseCase;
  final SellItemUseCase sellItemUseCase;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepository achievementRepository;
  final AchievementTracker achievementTracker;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;
  final PetViewModel petViewModel;
  final StatusBarViewModel statusBarViewModel;
}

/// The single place where everything is assembled (NFR-ARS-04). Each
/// repository is created exactly once and shared by the whole app.
Future<Dependencies> buildDependencies() async {
  final storage = await StorageService.init();

  // Repositories.
  final petRepository = PetRepositoryImpl(storage);
  final gameClockRepository = GameClockRepositoryImpl(storage);
  final walletRepository = WalletRepositoryImpl(storage);
  final inventoryRepository = InventoryRepositoryImpl(storage);
  final shopService = ShopService();
  final shopRepository = ShopRepositoryImpl(shopService);
  final expeditionRepository = ExpeditionRepositoryImpl(
    service: ExpeditionService(),
    storage: storage,
  );
  final achievementRepository = AchievementRepositoryImpl(storage: storage);

  // Restore the saved game state before the first screen is built.
  await petRepository.load();
  await gameClockRepository.load();
  await walletRepository.load();
  await inventoryRepository.load();

  final buyItemUseCase = BuyItemUseCase(
    shopRepository: shopRepository,
    inventoryRepository: inventoryRepository,
    walletRepository: walletRepository,
    gameClockRepository: gameClockRepository,
  );

  final sellItemUseCase = SellItemUseCase(
    inventoryRepository: inventoryRepository,
    walletRepository: walletRepository,
    gameClockRepository: gameClockRepository,
  );

  final shopViewModel = ShopViewModel(
    shopRepository: shopRepository,
    inventoryRepository: inventoryRepository,
    buyItem: buyItemUseCase,
    sellItem: sellItemUseCase,
  );

  final walletViewModel = WalletViewModel(
    walletRepository: walletRepository,
  );

  // Shared: coin balance and hour for the app bar on every screen.
  final statusBarViewModel = StatusBarViewModel(
    walletRepository: walletRepository,
    gameClockRepository: gameClockRepository,
  );

  // Module C. start() listens to wallet and pets, so it runs after load().
  final achievementTracker = AchievementTracker(
    achievements: achievementRepository,
    wallet: walletRepository,
    pets: petRepository,
    clock: gameClockRepository,
  )..start();
  final startExpedition = StartExpeditionUseCase(
    pets: petRepository,
    expeditions: expeditionRepository,
    clock: gameClockRepository,
  );
  final claimReward = ClaimRewardUseCase(
    expeditions: expeditionRepository,
    wallet: walletRepository,
    inventory: inventoryRepository,
    achievements: achievementRepository,
    tracker: achievementTracker,
    clock: gameClockRepository,
  );
  final expeditionViewModel = ExpeditionViewModel(
    expeditions: expeditionRepository,
    pets: petRepository,
    clock: gameClockRepository,
    startExpedition: startExpedition,
    claimReward: claimReward,
  );
  final achievementViewModel = AchievementViewModel(
    achievements: achievementRepository,
    tracker: achievementTracker,
  );

  // Module A: use-cases and ViewModel.
  final advanceTime = AdvanceTimeUseCase(
    petRepository: petRepository,
    gameClockRepository: gameClockRepository,
    walletRepository: walletRepository,
    expeditionRepository: expeditionRepository,
    achievementTracker: achievementTracker,
  );
  final sleepPet = SleepPetUseCase(
    petRepository: petRepository,
    expeditionRepository: expeditionRepository,
    advanceTime: advanceTime,
  );
  final playPet = PlayPetUseCase(
    petRepository: petRepository,
    expeditionRepository: expeditionRepository,
    inventoryRepository: inventoryRepository,
    walletRepository: walletRepository,
    gameClockRepository: gameClockRepository,
    achievementTracker: achievementTracker,
  );
  final feedPet = FeedPetUseCase(
    petRepository: petRepository,
    expeditionRepository: expeditionRepository,
    inventoryRepository: inventoryRepository,
    gameClockRepository: gameClockRepository,
    achievementTracker: achievementTracker,
  );
  final adoptPet = AdoptPetUseCase(
    pets: petRepository,
    wallet: walletRepository,
    clock: gameClockRepository,
    tracker: achievementTracker,
  );
  final petViewModel = PetViewModel(
    petRepository: petRepository,
    gameClockRepository: gameClockRepository,
    expeditionRepository: expeditionRepository,
    inventoryRepository: inventoryRepository,
    advanceTime: advanceTime,
    sleepPet: sleepPet,
    playPet: playPet,
    feedPet: feedPet,
    adoptPet: adoptPet,
  );

  return Dependencies(
    petRepository: petRepository,
    gameClockRepository: gameClockRepository,
    walletRepository: walletRepository,
    inventoryRepository: inventoryRepository,
    shopRepository: shopRepository,
    buyItemUseCase: buyItemUseCase,
    sellItemUseCase: sellItemUseCase,
    shopViewModel: shopViewModel,
    walletViewModel: walletViewModel,
    expeditionRepository: expeditionRepository,
    achievementRepository: achievementRepository,
    achievementTracker: achievementTracker,
    expeditionViewModel: expeditionViewModel,
    achievementViewModel: achievementViewModel,
    petViewModel: petViewModel,
    statusBarViewModel: statusBarViewModel,
  );
}