import 'data/repositories/pets & time/game_clock_repository.dart';
import 'data/repositories/pets & time/game_clock_repository_impl.dart';
import 'data/repositories/pets & time/pet_repository.dart';
import 'data/repositories/pets & time/pet_repository_impl.dart';
import 'data/services/storage_service.dart';

/// The objects the app needs, typed as abstract repositories so nothing
/// outside this file knows the concrete classes (NFR-ARS-06).
class Dependencies {
  const Dependencies({
    required this.petRepository,
    required this.gameClockRepository,
    // TODO(Module B): walletRepository, inventoryRepository, shopRepository
    // TODO(Module C): expeditionRepository, achievementRepository
  });

  final PetRepository petRepository;
  final GameClockRepository gameClockRepository;
}

/// The single place where everything is assembled (NFR-ARS-04). Each
/// repository is created exactly once and shared by the whole app.
Future<Dependencies> buildDependencies() async {
  final storage = await StorageService.init();

  final petRepository = PetRepositoryImpl(storage);
  final gameClockRepository = GameClockRepositoryImpl(storage);

  // Restore the saved game state before the first screen is built.
  await petRepository.load();
  await gameClockRepository.load();

  return Dependencies(
    petRepository: petRepository,
    gameClockRepository: gameClockRepository,
  );
}