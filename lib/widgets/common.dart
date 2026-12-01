import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Kartu putih/gelap/gradien dengan bayangan lembut.
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark ? AppColors.darkCard : Colors.white;
    final radius = BorderRadius.circular(22);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? defaultColor) : null,
        gradient: gradient,
        borderRadius: radius,
        boxShadow: isDark ? null : kSoftShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class CategoryAvatar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.ink,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const PageTitle(this.title, {super.key, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.ink)),
                if (subtitle != null)
                  Text(subtitle!,
                      style: TextStyle(
                          color: isDark ? Colors.white60 : AppColors.muted,
                          fontSize: 12)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: primary, size: 28),
          ),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: isDark ? Colors.white60 : AppColors.muted)),
        ],
      ),
    );
  }
}

/// Pemilih periode yang dipakai bersama oleh tab Transaksi, Anggaran, dan Laporan.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        children: [
          IconButton(
            onPressed: () => c.shiftMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  c.periodLabel(c.selectedMonth),
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isDark ? Colors.white : AppColors.ink),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => c.shiftMonth(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionItem tx;
  final VoidCallback? onTap;

  const TransactionTile({super.key, required this.tx, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final acc = c.accountById(tx.accountId);

    if (tx.isTransfer) {
      final dest = tx.toAccountId != null
          ? c.accountById(tx.toAccountId!)
          : const Account(id: '', name: 'Akun tujuan', balance: 0);
      final feeNote =
          tx.adminFee > 0 ? 'Admin ${rupiah(tx.adminFee)}' : '';
      final notePart = tx.note.isEmpty ? '' : tx.note;
      final subParts = [
        if (feeNote.isNotEmpty) feeNote,
        if (notePart.isNotEmpty) notePart,
      ];
      final sub =
          subParts.isEmpty ? 'Pemindahan dana' : subParts.join(' \u2022 ');

      return Panel(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            const CategoryAvatar(
              icon: Icons.swap_horiz_rounded,
              color: AppColors.blue,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${acc.name} \u2192 ${dest.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: inkColor)),
                  const SizedBox(height: 2),
                  Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: mutedColor, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              rupiah(tx.amount),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.blue,
              ),
            ),
          ],
        ),
      );
    }

    final cat = c.categoryById(tx.categoryId);
    final income = tx.isIncome;
    final sub = tx.note.isEmpty ? acc.name : '${acc.name} \u2022 ${tx.note}';
    return Panel(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          CategoryAvatar(
            icon: cat?.iconData ?? Icons.category_rounded,
            color: cat?.colorValue ?? mutedColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cat?.name ?? 'Tanpa kategori',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: inkColor)),
                const SizedBox(height: 2),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: mutedColor, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${income ? '+' : '-'}${rupiah(tx.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: income ? AppColors.teal : AppColors.pink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress bar anggaran: hijau (aman), kuning (mendekati), merah (over).
class BudgetBar extends StatelessWidget {
  final int spent;
  final int limit;
  final double height;

  const BudgetBar(
      {super.key, required this.spent, required this.limit, this.height = 10});

  @override
  Widget build(BuildContext context) {
    final warningRatio = context.watch<AppController>().warningRatio;
    final ratio = limit > 0 ? spent / limit : 0.0;
    final color = budgetColor(ratio, warningRatio: warningRatio);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: ratio > 1.0 ? 1.0 : ratio,
        minHeight: height,
        backgroundColor: color.withValues(alpha: 0.15),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.red : AppColors.ink,
      behavior: SnackBarBehavior.floating,
    ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String okLabel = 'Ya',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style:
              danger ? FilledButton.styleFrom(backgroundColor: AppColors.red) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(okLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Dialog input nominal (format Rupiah) dengan catatan opsional.
/// Mengembalikan (nominal, catatan) atau null bila dibatalkan.
Future<(int, String)?> askAmount(
  BuildContext context, {
  required String title,
  int initial = 0,
  bool withNote = false,
  String? helper,
  String okLabel = 'Simpan',
}) {
  return showDialog<(int, String)>(
    context: context,
    builder: (_) => _AmountDialog(
      title: title,
      initial: initial,
      withNote: withNote,
      helper: helper,
      okLabel: okLabel,
    ),
  );
}

class _AmountDialog extends StatefulWidget {
  final String title;
  final int initial;
  final bool withNote;
  final String? helper;
  final String okLabel;

  const _AmountDialog({
    required this.title,
    required this.initial,
    required this.withNote,
    required this.helper,
    required this.okLabel,
  });

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final TextEditingController _amount;
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
        text: widget.initial > 0 ? plainNumber(widget.initial) : '');
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              RupiahInputFormatter()
            ],
            decoration: InputDecoration(
              prefixText: 'Rp ',
              labelText: 'Nominal',
              helperText: widget.helper,
              border: const OutlineInputBorder(),
            ),
          ),
          if (widget.withNote) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, (parseRupiah(_amount.text), _note.text.trim())),
          child: Text(widget.okLabel),
        ),
      ],
    );
  }
}
