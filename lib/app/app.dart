import 'package:flutter/material.dart';

import '../dependencies.dart';
import '../ui/view/achievement & expedition/achievement_screen.dart';
import '../ui/view/achievement & expedition/expedition_screen.dart';
import '../ui/view/pets & time/pet_screen.dart';
import '../ui/view/shop & wallet/shop_screen.dart';
import '../ui/view/shop & wallet/wallet_screen.dart';
import '../ui/widget/achievement & expedition/achievement_banner.dart';
import '../ui/widget/shared/status_app_bar.dart';
import 'app_shell.dart';

class App extends StatelessWidget {
  const App({super.key, required this.dependencies});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paw Patrol',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      builder: (context, child) => Stack(
        children: [
          child ?? const SizedBox.shrink(),
          Align(
            alignment: Alignment.topCenter,
            child: AchievementBanner(
              viewModel: dependencies.achievementViewModel,
            ),
          ),
        ],
      ),
      home: AppShell(
        statusBarViewModel: dependencies.statusBarViewModel,
        tabs: [
          AppTab(
            label: 'Paw Patrol',
            icon: Icons.pets,
            builder: (_) => PetScreen(viewModel: dependencies.petViewModel),
          ),
          AppTab(
            label: 'Toko',
            icon: Icons.storefront,
            builder: (_) => ShopScreen(viewModel: dependencies.shopViewModel),
          ),
          AppTab(
            label: 'Ekspedisi',
            icon: Icons.explore,
            builder: (_) =>
                ExpeditionScreen(viewModel: dependencies.expeditionViewModel),
          ),
          AppTab(
            label: 'Pencapaian',
            icon: Icons.emoji_events,
            builder: (_) =>
                AchievementScreen(viewModel: dependencies.achievementViewModel),
          ),
        ],
        walletPageBuilder: (_) => Scaffold(
          appBar: StatusAppBar(
            viewModel: dependencies.statusBarViewModel,
            title: 'Dompet',
            onCoinTap: () {},
          ),
          body: WalletScreen(viewModel: dependencies.walletViewModel),
        ),
      ),
    );
  }
}
