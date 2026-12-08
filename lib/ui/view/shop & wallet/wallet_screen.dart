import 'package:flutter/material.dart';

import '../../viewmodel/shop & wallet/wallet_view_model.dart';

/// UI-04. Dibuka dengan mengetuk coin chip di app bar.
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, required this.viewModel});
  final WalletViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dompet')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final transactions = viewModel.recentTransactions;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Saldo: ${viewModel.balance} koin',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('20 transaksi terakhir'),
              ),
              Expanded(
                child: transactions.isEmpty
                    ? const Center(child: Text('Belum ada transaksi'))
                    : ListView.separated(
                        itemCount: transactions.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final t = transactions[i];
                          final sign = t.amount > 0 ? '+' : '';
                          return ListTile(
                            title: Text(t.description),
                            subtitle: Text('Jam ${t.hour}'),
                            trailing: Text(
                              '$sign${t.amount}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: t.amount >= 0
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
