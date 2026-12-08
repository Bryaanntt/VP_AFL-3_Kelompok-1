import 'package:flutter/material.dart';

import '../../../domain/models/shop & wallet/item.dart';
import '../../../domain/rules/game_rules.dart';
import '../../viewmodel/shop & wallet/shop_view_model.dart';

/// Card widget displaying an item in the shop catalog with quantity selector and Buy button.
class ShopItemTile extends StatelessWidget {
  const ShopItemTile({
    super.key,
    required this.item,
    required this.viewModel,
  });

  final Item item;
  final ShopViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final qty = viewModel.quantityFor(item);
    final isBuying = viewModel.isBuying;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${item.price} koin',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              viewModel.effectLabel(item),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: qty > 1 && !isBuying
                      ? () => viewModel.setQuantity(item, qty - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  '$qty',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                IconButton(
                  onPressed: qty < GameRules.maxBuyQuantity && !isBuying
                      ? () => viewModel.setQuantity(item, qty + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: isBuying ? null : () => viewModel.buy(item),
                  child: const Text('Beli'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
