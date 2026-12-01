import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filter = 'all'; // all | income | expense | transfer

  void _open(String type, [TransactionItem? existing]) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TransactionFormScreen(type: type, existing: existing),
    ));
  }

  Future<void> _chooseType() async {
    final c = context.read<AppController>();
    final themeIcons = c.activeThemeIcons;
    final themeSpec = c.activeThemeSpec;
    final mainGradient = themedMainGradient(themeSpec, c.settings.accentColorIndex);
    final incomeGradient = themedIncomeGradient(themeSpec);
    final expenseGradient = themedExpenseGradient(themeSpec);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.darkCard : Colors.white;
    final inkColor = isDark ? Colors.white : AppColors.ink;

    final type = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambah transaksi',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: inkColor)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Panel(
                      gradient: incomeGradient,
                      onTap: () => Navigator.pop(ctx, 'income'),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: [
                          Icon(themeIcons.income,
                              color: Colors.white, size: 26),
                          const SizedBox(height: 6),
                          const Text('Pemasukan',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Panel(
                      gradient: expenseGradient,
                      onTap: () => Navigator.pop(ctx, 'expense'),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: [
                          Icon(themeIcons.expense,
                              color: Colors.white, size: 26),
                          const SizedBox(height: 6),
                          const Text('Pengeluaran',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Panel(
                      gradient: mainGradient,
                      onTap: () => Navigator.pop(ctx, 'transfer'),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: Column(
                        children: [
                          Icon(themeIcons.transactions,
                              color: Colors.white, size: 26),
                          const SizedBox(height: 6),
                          const Text('Pindah Dana',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (type != null && mounted) _open(type);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final month = c.selectedMonth;
    final items = c
        .txOfMonth(month)
        .where((t) => _filter == 'all' || t.type == _filter)
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final accent = accentColorAt(c.settings.accentColorIndex);
    final themeSpec = c.activeThemeSpec;
    final themeIcons = c.activeThemeIcons;
    final incomeGradient = themedIncomeGradient(themeSpec);
    final expenseGradient = themedExpenseGradient(themeSpec);

    final children = <Widget>[];
    DateTime? last;
    for (final t in items) {
      if (last == null || !sameDay(last, t.date)) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
          child: Text(dateHeader(t.date),
              style: TextStyle(
                  color: mutedColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12)),
        ));
        last = t.date;
      }
      children.add(TransactionTile(tx: t, onTap: () => _open(t.type, t)));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _chooseType,
        backgroundColor: accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 90),
          children: [
            const PageTitle('Transaksi',
                subtitle: 'Riwayat pemasukan, pengeluaran & transfer'),
            const MonthSwitcher(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Total(
                    label: 'Pemasukan',
                    value: c.totalOf(month, 'income'),
                    gradient: incomeGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Total(
                    label: 'Pengeluaran',
                    value: c.totalOf(month, 'expense'),
                    gradient: expenseGradient,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<String>(value: 'all', label: Text('Semua')),
                  ButtonSegment<String>(value: 'income', label: Text('Masuk')),
                  ButtonSegment<String>(value: 'expense', label: Text('Keluar')),
                  ButtonSegment<String>(
                      value: 'transfer', label: Text('Transfer')),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Panel(
                  child: EmptyState(
                    icon: themeIcons.transactionsOutlined,
                    text: 'Tidak ada transaksi pada periode ini.',
                  ),
                ),
              )
            else
              ...children,
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  final String label;
  final int value;
  final Gradient gradient;

  const _Total(
      {required this.label, required this.value, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Panel(
      gradient: gradient,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(rupiah(value),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
