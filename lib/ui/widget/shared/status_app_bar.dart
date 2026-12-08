import 'package:flutter/material.dart';

import '../../viewmodel/shared/status_bar_view_model.dart';

/// App bar for every screen: title, coin chip and "Jam n" (SRS 3.1).
/// Tapping the coin chip calls [onCoinTap], which opens the Wallet screen.
class StatusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StatusAppBar({
    super.key,
    required this.viewModel,
    required this.title,
    required this.onCoinTap,
  });

  final StatusBarViewModel viewModel;
  final String title;
  final VoidCallback onCoinTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return AppBar(
          title: Text(title),
          actions: [
            ActionChip(
              avatar: const Icon(Icons.monetization_on, color: Colors.amber),
              label: Text('${viewModel.balance}'),
              onPressed: onCoinTap,
            ),
            const SizedBox(width: 12),
            Center(child: Text('Jam ${viewModel.hour}')),
            const SizedBox(width: 16),
          ],
        );
      },
    );
  }
}
