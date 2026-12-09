import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/constants/enums.dart';

/// Bottom navigation: one destination per [HomeTab].
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final HomeTab selected;
  final ValueChanged<HomeTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selected.index,
      onDestinationSelected: (index) => onSelected(HomeTab.values[index]),
      destinations: [
        for (final tab in HomeTab.values)
          NavigationDestination(
            icon: Icon(_iconOf(tab)),
            selectedIcon: Icon(_selectedIconOf(tab)),
            label: _labelOf(tab),
          ),
      ],
    );
  }

  static String _labelOf(HomeTab tab) => switch (tab) {
    HomeTab.market => 'Market',
    HomeTab.watchlist => 'Watchlist',
    HomeTab.holdings => 'Holdings',
    HomeTab.orders => 'Orders',
  };

  static IconData _iconOf(HomeTab tab) => switch (tab) {
    HomeTab.market => Icons.show_chart,
    HomeTab.watchlist => Icons.bookmark_border,
    HomeTab.holdings => Icons.pie_chart_outline,
    HomeTab.orders => Icons.receipt_long_outlined,
  };

  static IconData _selectedIconOf(HomeTab tab) => switch (tab) {
    HomeTab.market => Icons.show_chart,
    HomeTab.watchlist => Icons.bookmark,
    HomeTab.holdings => Icons.pie_chart,
    HomeTab.orders => Icons.receipt_long,
  };
}
