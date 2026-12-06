import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../data/repositories/shop & wallet/shop_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/item.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

/// FR-TKO-03. Penolakan (1)-(3) tidak menghubungi server.
class BuyItemUseCase {
  BuyItemUseCase({
    required ShopRepository shopRepository,
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required GameClockRepository gameClockRepository,
  })  : _shop = shopRepository,
        _inventory = inventoryRepository,
        _wallet = walletRepository,
        _clock = gameClockRepository;

  final ShopRepository _shop;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;

  Future<ActionResult> call(Item item, int quantity) async {
    // (1) Bola maksimal 1.
    if (item.id == GameRules.bolaItemId &&
        (quantity > GameRules.maxBolaOwned ||
            _inventory.quantityOf(item.id) >= GameRules.maxBolaOwned)) {
      return ActionResult.rejected(Messages.ballMax);
    }
    final total = item.price * quantity;
    // (2) Koin cukup.
    if (_wallet.balance < total) {
      return ActionResult.rejected(Messages.notEnoughCoins);
    }
    // (3) Tas cukup.
    if (_inventory.totalCount + quantity > GameRules.inventoryCapacity) {
      return ActionResult.rejected(Messages.bagFull);
    }
    // (4) Server. Gagal: koin, inventori, riwayat tidak berubah.
    try {
      await _shop.purchase(item.id, quantity);
    } catch (_) {
      return ActionResult.rejected(Messages.shopBusy);
    }
    // (5) Sukses: satu transaksi, lalu barang masuk inventori.
    final paid = await _wallet.record(
      hour: _clock.hour,
      amount: -total,
      description: Messages.buy(item.name, quantity),
    );
    if (!paid.isSuccess) return paid;
    await _inventory.add(item.id, quantity);
    return ActionResult.success();
  }
}
