import 'package:flutter/material.dart';

import '../../../domain/models/item.dart';
import '../../../domain/rules/game_rules.dart';
import '../../viewmodel/shop & wallet/shop_view_model.dart';

/// UI-03. Isi tab Shop (Scaffold + AppBar disediakan app_shell).
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.viewModel});
  final ShopViewModel viewModel;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ShopViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    if (vm.catalog.isEmpty) Future.microtask(vm.loadCatalog);
  }

  void _flushMessage(BuildContext context) {
    final msg = vm.takeMessage();
    if (msg == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        _flushMessage(context);
        if (vm.isLoadingCatalog) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.catalogError != null && vm.catalog.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(vm.catalogError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: vm.loadCatalog, child: const Text('Coba lagi')),
              ],
            ),
          );
        }
        return Column(
          children: [
            if (vm.isBuying) const LinearProgressIndicator(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Katalog', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final item in vm.catalog) _CatalogCard(item: item, vm: vm),
                  const SizedBox(height: 16),
                  Text('Tas ${vm.capacityLabel}',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (vm.inventoryLines.isEmpty) const Text('Tas kosong'),
                  for (final line in vm.inventoryLines)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${line.name} ×${line.quantity}'),
                      trailing: OutlinedButton(
                        onPressed: line.item == null
                            ? null
                            : () => vm.sell(line.item!),
                        child: Text('Jual (+${line.sellPrice ?? '-'})'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CatalogCard extends StatelessWidget {
  const _CatalogCard({required this.item, required this.vm});
  final Item item;
  final ShopViewModel vm;

  @override
  Widget build(BuildContext context) {
    final qty = vm.quantityFor(item);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(item.name,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Text('${item.price} koin'),
              ],
            ),
            Text(vm.effectLabel(item)),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: qty > 1 && !vm.isBuying
                      ? () => vm.setQuantity(item, qty - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$qty'),
                IconButton(
                  onPressed: qty < GameRules.maxBuyQuantity && !vm.isBuying
                      ? () => vm.setQuantity(item, qty + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: vm.isBuying ? null : () => vm.buy(item),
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
