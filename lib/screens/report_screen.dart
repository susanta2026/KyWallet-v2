import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/evaluation_view.dart';

/// Laporan periode + evaluasi otomatis (menonjol saat anggaran minus).
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final m = c.selectedMonth;
    final ev = c.evaluate(m);
    final net = ev.income - ev.spent;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final themeSpec = c.activeThemeSpec;
    final themeIcons = c.activeThemeIcons;
    final incomeGradient = themedIncomeGradient(themeSpec);
    final expenseGradient = themedExpenseGradient(themeSpec);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageTitle(
            'Laporan & Evaluasi',
            subtitle: 'Ringkasan keuangan periode aktif',
            trailing: IconButton.filledTonal(
              tooltip: 'Ekspor PDF',
              onPressed: () => shareReportPdf(context, ev),
              icon: const Icon(Icons.picture_as_pdf_rounded),
            ),
          ),
          const MonthSwitcher(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Panel(
                  gradient: incomeGradient,
                  padding: const EdgeInsets.all(14),
                  child: _Figure(label: 'Pemasukan', value: rupiah(ev.income)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Panel(
                  gradient: expenseGradient,
                  padding: const EdgeInsets.all(14),
                  child: _Figure(label: 'Pengeluaran', value: rupiah(ev.spent)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Panel(
            child: Row(
              children: [
                Icon(
                  net >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: net >= 0 ? AppColors.green : AppColors.red,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Selisih pemasukan - pengeluaran',
                      style: TextStyle(color: mutedColor)),
                ),
                Text(
                  rupiah(net),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: net >= 0 ? AppColors.green : AppColors.red,
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Pemasukan vs pengeluaran'),
          const Panel(child: MonthlyBars()),
          const SectionTitle('Pengeluaran per kategori'),
          Panel(child: CategoryPie(data: c.expenseByCategory(m))),
          const SectionTitle('Evaluasi anggaran'),
          if (ev.hasBudget)
            EvaluationView(ev: ev)
          else
            Panel(
              child: EmptyState(
                icon: themeIcons.budgetOutlined,
                text:
                    'Atur anggaran di menu Anggaran untuk mendapatkan evaluasi otomatis.',
              ),
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;

  const _Figure({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
        ),
      ],
    );
  }
}
