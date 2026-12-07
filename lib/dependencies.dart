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
import 'domain/usecases/expeditions/achievement_tracker.dart';
import 'domain/usecases/expeditions/claim_reward_use_case.dart';
import 'domain/usecases/expeditions/start_expedition_use_case.dart';
import 'ui/viewmodel/achivements & expeditions/achivements_view_model.dart';
import 'ui/viewmodel/achivements & expeditions/expeditions_view_model.dart';

/// The objects the app needs, typed as abstract repositories so nothing
/// outside this file knows the concrete classes (NFR-ARS-06).
class Dependencies {
  const Dependencies({
    required this.petRepository,
    required this.gameClockRepository,
    required this.walletRepository,
    required this.inventoryRepository,
    required this.shopRepository,
    required this.expeditionRepository,
    required this.achievementRepository,
    required this.achievementTracker,
    required this.startExpeditionUseCase,
    required this.claimRewardUseCase,
    required this.expeditionViewModel,
    required this.achievementViewModel,
  });

  final PetRepository petRepository;
  final GameClockRepository gameClockRepository;
  final WalletRepository walletRepository;
  final InventoryRepository inventoryRepository;
  final ShopRepository shopRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepository achievementRepository;

  final AchievementTracker achievementTracker;
  final StartExpeditionUseCase startExpeditionUseCase;
  final ClaimRewardUseCase claimRewardUseCase;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;
}

/// The single place where everything is assembled (NFR-ARS-04). Each
/// repository is created exactly once and shared by the whole app.
Future<Dependencies> buildDependencies({
  ExpeditionService? expeditionService,
  ShopService? shopService,
}) async {
  final storage = await StorageService.init();

  final petRepository = PetRepositoryImpl(storage);
  final gameClockRepository = GameClockRepositoryImpl(storage);
  final walletRepository = WalletRepositoryImpl(storage);
  final inventoryRepository = InventoryRepositoryImpl(storage);
  final shopRepository = ShopRepositoryImpl(shopService ?? ShopService());
  final expeditionRepository = ExpeditionRepositoryImpl(
    service: expeditionService ?? ExpeditionService(),
    storage: storage,
  );
  final achievementRepository = AchievementRepositoryImpl(storage: storage);

  // Restore the saved game state before use-cases and screens read it.
  await petRepository.load();
  await gameClockRepository.load();
  await walletRepository.load();
  await inventoryRepository.load();

  // Start tracker AFTER repositories finish loading so restored state is
  // evaluated once and listeners react to every change (FR-PCP-02).
  final achievementTracker = AchievementTracker(
    achievements: achievementRepository,
    wallet: walletRepository,
    pets: petRepository,
    clock: gameClockRepository,
  )..start();

  final startExpeditionUseCase = StartExpeditionUseCase(
    pets: petRepository,
    expeditions: expeditionRepository,
    clock: gameClockRepository,
  );

  final claimRewardUseCase = ClaimRewardUseCase(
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
    startExpedition: startExpeditionUseCase,
    claimReward: claimRewardUseCase,
  );

  final achievementViewModel = AchievementViewModel(
    achievements: achievementRepository,
    tracker: achievementTracker,
  );

  // TODO(Module A & B): assemble Module A and Module B use-cases & ViewModels.

  return Dependencies(
    petRepository: petRepository,
    gameClockRepository: gameClockRepository,
    walletRepository: walletRepository,
    inventoryRepository: inventoryRepository,
    shopRepository: shopRepository,
    expeditionRepository: expeditionRepository,
    achievementRepository: achievementRepository,
    achievementTracker: achievementTracker,
    startExpeditionUseCase: startExpeditionUseCase,
    claimRewardUseCase: claimRewardUseCase,
    expeditionViewModel: expeditionViewModel,
    achievementViewModel: achievementViewModel,
  );
}
