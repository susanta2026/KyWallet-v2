import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../theme/app_theme.dart';
import 'budget_screen.dart';
import 'dashboard_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index;

  static const List<Widget> _pages = <Widget>[
    DashboardScreen(),
    TransactionsScreen(),
    BudgetScreen(),
    ReportScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final defaultTab = context.read<AppController>().settings.defaultTabIndex;
    _index = defaultTab.clamp(0, _pages.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final accent = accentColorAt(c.settings.accentColorIndex);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        indicatorColor: accent.withValues(alpha: 0.15),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: accent),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: const Icon(Icons.swap_vert_rounded),
            selectedIcon: Icon(Icons.swap_vert_rounded, color: accent),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: const Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings_rounded, color: accent),
            label: 'Anggaran',
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded, color: accent),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded, color: accent),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
