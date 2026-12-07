import '../../../data/repositories/achievement & expedition/achievement_repository.dart';
import '../../../data/repositories/achievement & expedition/expedition_repository.dart';
import '../../../data/repositories/pets & time/game_clock_repository.dart';
import '../../../data/repositories/shop & wallet/inventory_repository.dart';
import '../../../data/repositories/shop & wallet/wallet_repository.dart';
import '../../models/achievement & expedition/pending_reward.dart';
import '../../rules/game_rules.dart';
import '../../rules/messages.dart';
import 'achievement_tracker.dart';

/// Claims a pending expedition reward (FR-EKS-05, TC-19 to TC-21).
///
/// Errors are not caught here:
/// - Exception from the server: the reward stays pending, the ViewModel
///   shows [Messages.claimFailed].
/// - StateError: double tap (already claimed or in progress), the
///   ViewModel ignores it.
class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditions,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required AchievementRepository achievements,
    required AchievementTracker tracker,
    required GameClockRepository clock,
  })  : _expeditions = expeditions,
        _wallet = wallet,
        _inventory = inventory,
        _achievements = achievements,
        _tracker = tracker,
        _clock = clock;

  final ExpeditionRepository _expeditions;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final AchievementRepository _achievements;
  final AchievementTracker _tracker;
  final GameClockRepository _clock;

  Future<void> call(PendingReward reward) async {
    // The repository calls the server and removes the PendingReward only on
    // success. A second tap throws StateError, so the code below runs at
    // most once per reward.
    final result = await _expeditions.claimReward(reward);

    final hour = _clock.hour;
    final coins = result['coins'] as int;
    final item = result['item'] as String?;

    await _wallet.record(
      hour: hour,
      amount: coins,
      description: Messages.expeditionReward(reward.destinationName),
    );

    if (item != null) {
      if (_inventory.totalCount + 1 > GameRules.inventoryCapacity) {
        // Full bag: the item becomes coins worth a percent of its price.
        final price = GameRules.itemPrices[item] ?? 0;
        final replacement = price * GameRules.fullBagRewardPercent ~/ 100;
        await _wallet.record(
          hour: hour,
          amount: replacement,
          description: Messages.rewardBagFull,
        );
      } else {
        await _inventory.add(item, 1);
      }
    }

    // TC-21: count the successful claim, then check Penjelajah.
    await _achievements.incrementClaimedExpeditionCount();
    await _tracker.evaluate();
  }
}