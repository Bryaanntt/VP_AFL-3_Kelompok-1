import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/shop & wallet/item.dart';
import '../../results/action_result.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';

/// FR-TKO-04. Tidak menghubungi server.
class SellItemUseCase {
  SellItemUseCase({
    required InventoryRepository inventoryRepository,
    required WalletRepository walletRepository,
    required GameClockRepository gameClockRepository,
  })  : _inventory = inventoryRepository,
        _wallet = walletRepository,
        _clock = gameClockRepository;

  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;

  /// 50% harga beli, dibulatkan ke bawah. Satu-satunya tempat rumus ini
  /// (dipakai juga oleh ViewModel untuk label tombol).
  static int sellPriceOf(Item item) =>
      item.price * GameRules.sellRefundPercent ~/ 100;

  Future<ActionResult> call(Item item) async {
    if (_inventory.quantityOf(item.id) < 1) {
      return ActionResult.rejected(Messages.outOfStock);
    }
    final removed = await _inventory.remove(item.id, 1);
    if (!removed) return ActionResult.rejected(Messages.outOfStock);
    return _wallet.record(
      hour: _clock.hour,
      amount: sellPriceOf(item),
      description: Messages.sell(item.name),
    );
  }
}
