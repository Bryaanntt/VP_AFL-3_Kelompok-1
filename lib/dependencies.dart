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
import 'data/services/shop/shop_service.dart';
import 'data/services/storage_service.dart';
import 'domain/usecases/shop/buy_item_use_case.dart';
import 'domain/usecases/shop/sell_item_use_case.dart';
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
}

/// The single place where everything is assembled (NFR-ARS-04). Each
/// repository is created exactly once and shared by the whole app.
Future<Dependencies> buildDependencies() async {
  final storage = StorageService();

  final petRepository = PetRepositoryImpl(storage);
  final gameClockRepository = GameClockRepositoryImpl(storage);
  final walletRepository = WalletRepositoryImpl(storage);
  final inventoryRepository = InventoryRepositoryImpl(storage);
  final shopService = ShopService();
  final shopRepository = ShopRepositoryImpl(shopService);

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
  );
}
