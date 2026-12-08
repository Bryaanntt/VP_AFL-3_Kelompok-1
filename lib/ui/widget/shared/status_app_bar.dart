import 'package:flutter/material.dart';

import '../../viewmodel/shared/status_bar_view_model.dart';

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
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icon/app_icon.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.pets),
              ),
            ),
          ),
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
