import 'package:flutter/material.dart';

import '../ui/viewmodel/shared/status_bar_view_model.dart';
import '../ui/widget/shared/status_app_bar.dart';

/// One tab of the bottom navigation: its label, icon and the screen it shows.
class AppTab {
  const AppTab({
    required this.label,
    required this.icon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.statusBarViewModel,
    required this.tabs,
    required this.walletPageBuilder,
  });

  final StatusBarViewModel statusBarViewModel;
  final List<AppTab> tabs;
  final WidgetBuilder walletPageBuilder;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  /// A tab is built on its first visit only, so the Shop catalog loads when Shop is first opened (FR-TKO-01), and a built tab keeps its state when the player switches tabs.
  final Set<int> _visited = {0};

  void _select(int index) {
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  void _openWallet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: widget.walletPageBuilder),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    return Scaffold(
      appBar: StatusAppBar(
        viewModel: widget.statusBarViewModel,
        title: tabs[_index].label,
        onCoinTap: _openWallet,
      ),
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < tabs.length; i++)
            _visited.contains(i) ? tabs[i].builder(context) : const SizedBox(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}