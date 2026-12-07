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
import 'data/repositories/shop & wallet/wallet_repository.dart';
import 'data/repositories/shop & wallet/wallet_repository_local.dart';
import 'data/services/expedition/expedition_service.dart';
import 'data/services/storage_service.dart';
import 'domain/usecases/expeditions/achievement_tracker.dart';
import 'domain/usecases/pets/advance_time_use_case.dart';
import 'domain/usecases/pets/sleep_pet_use_case.dart';
import 'domain/usecases/pets/feed_pet_use_case.dart';
import 'domain/usecases/pets/play_pet_use_case.dart';
import 'domain/usecases/pets/adopt_pet_use_case.dart';
import 'ui/viewmodel/pets & time/pet_view_model.dart';

/// The objects the app needs, typed as abstract repositories so nothing
/// outside this file knows the concrete classes (NFR-ARS-06).
class Dependencies {
  const Dependencies({
    required this.petRepository,
    required this.gameClockRepository,
    required this.walletRepository,
    required this.inventoryRepository,
    required this.expeditionRepository,
    required this.achievementRepository,
    required this.achievementTracker,
    required this.petViewModel,
    // TODO(Module B): shopViewModel, walletViewModel
    // TODO(Module C): expeditionViewModel, achievementViewModel
  });

  final PetRepository petRepository;
  final GameClockRepository gameClockRepository;
  final WalletRepository walletRepository;
  final InventoryRepository inventoryRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepository achievementRepository;
  final AchievementTracker achievementTracker;
  final PetViewModel petViewModel;
}

/// The single place where everything is assembled (NFR-ARS-04). Each
/// repository is created exactly once and shared by the whole app.
Future<Dependencies> buildDependencies() async {
  final storage = await StorageService.init();

  // Repositories. The Impl types are kept only to call load(), which is not
  // part of the abstract contract of Module B.
  final petRepository = PetRepositoryImpl(storage);
  final gameClockRepository = GameClockRepositoryImpl(storage);
  final walletRepository = WalletRepositoryImpl(storage);
  final inventoryRepository = InventoryRepositoryImpl(storage);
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

  // Module C. start() listens to wallet and pets, so it runs after load().
  final achievementTracker = AchievementTracker(
    achievements: achievementRepository,
    wallet: walletRepository,
    pets: petRepository,
    clock: gameClockRepository,
  )..start();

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
    expeditionRepository: expeditionRepository,
    achievementRepository: achievementRepository,
    achievementTracker: achievementTracker,
    petViewModel: petViewModel,
  );
}