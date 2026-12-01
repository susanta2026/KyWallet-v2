import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/account_sheet.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'transaction_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _open(BuildContext context, String type, [TransactionItem? existing]) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TransactionFormScreen(type: type, existing: existing),
    ));
  }

  DateTime _currentCycleMonth(AppController c) {
    final now = DateTime.now();
    final startDay = c.settings.budgetStartDay.clamp(1, 28);
    if (now.day < startDay) {
      return DateTime(now.year, now.month - 1);
    }
    return DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final month = _currentCycleMonth(c);
    final periodText = c.periodLabel(month);
    final income = c.totalOf(month, 'income');
    final expense = c.totalOf(month, 'expense');
    final budget = c.effectiveBudget(month);
    final recent = c.transactions.take(5).toList();
    final wallets = c.activeAccounts;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final themeIcons = c.activeThemeIcons;
    final themeSpec = c.activeThemeSpec;
    final accentGradient =
        themedMainGradient(themeSpec, c.settings.accentColorIndex);
    final accent = accentColorAt(c.settings.accentColorIndex);
    final incomeGradient = themedIncomeGradient(themeSpec);
    final expenseGradient = themedExpenseGradient(themeSpec);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: accentGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDark ? null : kSoftShadow,
                ),
                child: Icon(themeIcons.wallet, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KyWallet',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: inkColor)),
                    Text('Periode: $periodText · ${themeSpec.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: mutedColor, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Panel(
            gradient: accentGradient,
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Total Saldo',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                    if (c.totalBalance < 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.red.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Minus',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rupiah(c.totalBalance),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(
                        icon: themeIcons.income,
                        label: 'Pemasukan periode ini',
                        value: rupiah(income),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        icon: themeIcons.expense,
                        label: 'Pengeluaran periode ini',
                        value: rupiah(expense),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: 'Masuk',
                  icon: themeIcons.income,
                  gradient: incomeGradient,
                  onTap: () => _open(context, 'income'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  label: 'Keluar',
                  icon: themeIcons.expense,
                  gradient: expenseGradient,
                  onTap: () => _open(context, 'expense'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  label: 'Pindah',
                  icon: themeIcons.transactions,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [themeSpec.primaryColor, accent],
                  ),
                  onTap: () => _open(context, 'transfer'),
                ),
              ),
            ],
          ),
          SectionTitle(
            'Dompet & Rekening (${wallets.length})',
            trailing: TextButton.icon(
              onPressed: () => showAccountSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah'),
            ),
          ),
          SizedBox(
            height: 122,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: wallets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) => _AccountCard(
                account: wallets[i],
                onTap: () => showAccountSheet(context, existing: wallets[i]),
              ),
            ),
          ),
          if (budget > 0) ...[
            const SectionTitle('Anggaran periode ini'),
            Panel(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${rupiah(expense)} dari ${rupiah(budget)}',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: inkColor),
                        ),
                      ),
                      Text(
                        '${percentText(expense * 100 / budget)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: budgetColor(expense / budget,
                              warningRatio: c.warningRatio),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BudgetBar(spent: expense, limit: budget),
                ],
              ),
            ),
          ],
          const SectionTitle('Pengeluaran per kategori'),
          Panel(child: CategoryPie(data: c.expenseByCategory(month))),
          const SectionTitle('Transaksi terbaru'),
          if (recent.isEmpty)
            Panel(
              child: EmptyState(
                icon: themeIcons.transactionsOutlined,
                text:
                    'Belum ada transaksi. Mulai catat pemasukan, pengeluaran, atau pindah dana.',
              ),
            )
          else
            for (final t in recent)
              TransactionTile(tx: t, onTap: () => _open(context, t.type, t)),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MiniStat(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
                color: Colors.white24, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 10)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  final VoidCallback onTap;

  const _AccountCard({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = account.colorValue;
    final negative = account.balance < 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    return SizedBox(
      width: 152,
      child: Panel(
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryAvatar(icon: account.icon, color: color, size: 34),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    account.typeLabel,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(account.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(rupiah(account.balance),
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: negative ? AppColors.red : inkColor)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      gradient: gradient,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }
}
