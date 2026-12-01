import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_motion_glass.dart';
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
    DashboardScreen(key: ValueKey('tab_dashboard')),
    TransactionsScreen(key: ValueKey('tab_transactions')),
    BudgetScreen(key: ValueKey('tab_budget')),
    ReportScreen(key: ValueKey('tab_report')),
    SettingsScreen(key: ValueKey('tab_settings')),
  ];

  @override
  void initState() {
    super.initState();
    final defaultTab = context.read<AppController>().settings.defaultTabIndex;
    _index = defaultTab.clamp(0, _pages.length - 1);
  }

  void _onSelectTab(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final accent = accentColorAt(c.settings.accentColorIndex);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: LiquidBackdrop(
        accentColor: accent,
        child: LiquidMenuSwitcher(
          currentIndex: _index,
          duration: const Duration(milliseconds: 280),
          child: _pages[_index],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  color: isDark
                      ? AppColors.darkCard.withValues(alpha: 0.78)
                      : Colors.white.withValues(alpha: 0.82),
                  border: Border.all(
                    width: 1.3,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.28)
                        : Colors.white.withValues(alpha: 0.96),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: NavigationBar(
                  height: 68,
                  elevation: 0,
                  selectedIndex: _index,
                  onDestinationSelected: _onSelectTab,
                  backgroundColor: Colors.transparent,
                  indicatorColor: accent.withValues(alpha: 0.22),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
