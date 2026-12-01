import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/account_sheet.dart';
import '../widgets/common.dart';

/// Form tambah/ubah pemasukan atau pengeluaran.
class TransactionFormScreen extends StatefulWidget {
  final String type; // income | expense
  final TransactionItem? existing;

  const TransactionFormScreen({super.key, required this.type, this.existing});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  late String _accountId;
  int? _categoryId;
  late DateTime _date;
  bool _saving = false;

  bool get _isIncome => widget.type == 'income';

  @override
  void initState() {
    super.initState();
    final c = context.read<AppController>();
    final e = widget.existing;
    final now = DateTime.now();
    final active = c.activeAccounts;
    _accountId = e?.accountId ?? (active.isNotEmpty ? active.first.id : 'cash');
    _categoryId = e?.categoryId;
    _date = e?.date ?? DateTime(now.year, now.month, now.day);
    if (e != null) {
      _amount.text = plainNumber(e.amount);
      _note.text = e.note;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _addWallet() async {
    final newId = await showAccountSheet(context);
    if (newId != null && mounted) {
      setState(() => _accountId = newId);
    }
  }

  Future<void> _save() async {
    final controller = context.read<AppController>();
    final amount = parseRupiah(_amount.text);
    if (amount <= 0) {
      showMessage(context, 'Nominal harus lebih dari 0.', error: true);
      return;
    }
    if (_categoryId == null) {
      showMessage(context, 'Pilih kategori terlebih dahulu.', error: true);
      return;
    }
    setState(() => _saving = true);
    final tx = TransactionItem(
      id: widget.existing?.id,
      type: widget.type,
      accountId: _accountId,
      categoryId: _categoryId!,
      amount: amount,
      date: _date,
      note: _note.text.trim(),
    );
    try {
      await controller.saveTransaction(tx, old: widget.existing);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, e.message, error: true);
    }
  }

  Future<void> _delete() async {
    final controller = context.read<AppController>();
    final ok = await confirmDialog(
      context,
      title: 'Hapus transaksi?',
      message: 'Saldo akun akan dikembalikan seperti sebelum transaksi ini dicatat.',
      okLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !mounted) return;
    try {
      await controller.removeTransaction(widget.existing!);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final accent = _isIncome ? AppColors.teal : AppColors.pink;

    var accounts = c.activeAccounts;
    final currentAcc = c.accountById(_accountId);
    if (currentAcc.isDeleted && !accounts.any((a) => a.id == currentAcc.id)) {
      accounts = [currentAcc, ...accounts];
    }

    var categories = c.activeCategories(widget.type);
    final current = _categoryId == null ? null : c.categoryById(_categoryId!);
    if (current != null && current.isDeleted) {
      categories = [current, ...categories];
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(widget.existing != null
            ? 'Ubah Transaksi'
            : (_isIncome ? 'Tambah Pemasukan' : 'Tambah Pengeluaran')),
        actions: [
          if (widget.existing != null)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Panel(
            gradient: _isIncome ? kIncomeGradient : kExpenseGradient,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isIncome ? 'Nominal pemasukan' : 'Nominal pengeluaran',
                    style: const TextStyle(color: Colors.white70)),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  style: const TextStyle(
                      color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                        color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                    hintText: '0',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(
            _isIncome ? 'Masuk ke dompet / akun' : 'Bayar dari dompet / akun',
            trailing: TextButton.icon(
              onPressed: _addWallet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah wallet'),
            ),
          ),
          if (accounts.isEmpty)
            Panel(
              child: Column(
                children: [
                  const EmptyState(
                    icon: Icons.account_balance_wallet_rounded,
                    text: 'Belum ada dompet atau akun aktif.',
                  ),
                  FilledButton.icon(
                    onPressed: _addWallet,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah dompet'),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 10) / 2;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final type in AccountType.all)
                      if (accounts.any((a) => a.type == type)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 8, left: 2),
                          child: Text(
                            AccountType.label(type),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final a in accounts.where((x) => x.type == type))
                              SizedBox(
                                width: cardWidth,
                                child: _AccountChoice(
                                  account: a,
                                  selected: a.id == _accountId,
                                  onTap: () => setState(() => _accountId = a.id),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                  ],
                );
              },
            ),
          const SectionTitle('Kategori'),
          if (categories.isEmpty)
            const Panel(
              child: EmptyState(
                icon: Icons.category_rounded,
                text: 'Belum ada kategori. Tambahkan di menu Pengaturan.',
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in categories)
                  ChoiceChip(
                    avatar: Icon(
                      cat.iconData,
                      size: 18,
                      color: cat.id == _categoryId ? Colors.white : cat.colorValue,
                    ),
                    label: Text(cat.name),
                    selected: cat.id == _categoryId,
                    showCheckmark: false,
                    selectedColor: cat.colorValue,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: cat.id == _categoryId ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                  ),
              ],
            ),
          const SectionTitle('Tanggal & catatan'),
          Panel(
            onTap: _pickDate,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Icon(Icons.event_rounded, color: AppColors.purple),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(dateHeader(_date),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, color: AppColors.ink)),
                ),
                const Icon(Icons.edit_calendar_rounded, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 120,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: InputDecoration(
              labelText: 'Catatan (opsional)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(widget.existing != null ? 'Simpan perubahan' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}

class _AccountChoice extends StatelessWidget {
  final Account account;
  final bool selected;
  final VoidCallback onTap;

  const _AccountChoice({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = account.colorValue;
    final negative = account.balance < 0;
    return Panel(
      onTap: onTap,
      color: selected ? color : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white.withValues(alpha: 0.22)
                  : color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(account.icon,
                size: 18, color: selected ? Colors.white : color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rupiah(account.balance),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: negative ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.9)
                          : (negative ? AppColors.red : AppColors.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
