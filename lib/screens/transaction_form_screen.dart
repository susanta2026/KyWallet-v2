import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/account_sheet.dart';
import '../widgets/common.dart';

/// Form tambah/ubah pemasukan, pengeluaran, atau pemindahan dana antar akun.
class TransactionFormScreen extends StatefulWidget {
  final String type; // income | expense | transfer
  final TransactionItem? existing;

  const TransactionFormScreen({super.key, required this.type, this.existing});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _adminFee = TextEditingController();
  final TextEditingController _note = TextEditingController();

  late String _type;
  late String _accountId;
  String? _toAccountId;
  int? _categoryId;
  late DateTime _date;
  bool _saving = false;

  bool get _isIncome => _type == 'income';
  bool get _isTransfer => _type == 'transfer';

  @override
  void initState() {
    super.initState();
    final c = context.read<AppController>();
    final e = widget.existing;
    final now = DateTime.now();
    final active = c.activeAccounts;

    _type = e?.type ?? widget.type;
    _accountId = e?.accountId ?? (active.isNotEmpty ? active.first.id : 'cash');
    _toAccountId = e?.toAccountId ?? _pickDefaultDestination(active, _accountId);
    _categoryId = (e != null && !e.isTransfer) ? e.categoryId : null;
    _date = e?.date ?? DateTime(now.year, now.month, now.day);

    if (e != null) {
      _amount.text = plainNumber(e.amount);
      _note.text = e.note;
      if (e.adminFee > 0) {
        _adminFee.text = plainNumber(e.adminFee);
      }
    }
  }

  String? _pickDefaultDestination(List<Account> active, String sourceId) {
    for (final a in active) {
      if (a.id != sourceId) return a.id;
    }
    return null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _adminFee.dispose();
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

  Future<void> _addWallet({bool asDestination = false}) async {
    final newId = await showAccountSheet(context);
    if (newId != null && mounted) {
      setState(() {
        if (asDestination) {
          _toAccountId = newId;
        } else {
          _accountId = newId;
        }
      });
    }
  }

  Future<void> _save() async {
    final controller = context.read<AppController>();
    final amount = parseRupiah(_amount.text);
    if (amount <= 0) {
      showMessage(context, 'Nominal harus lebih dari 0.', error: true);
      return;
    }

    if (_isTransfer) {
      if (_toAccountId == null || _toAccountId!.isEmpty) {
        showMessage(context, 'Pilih akun tujuan terlebih dahulu.', error: true);
        return;
      }
      if (_toAccountId == _accountId) {
        showMessage(context, 'Akun asal dan akun tujuan tidak boleh sama.',
            error: true);
        return;
      }
    } else if (_categoryId == null) {
      showMessage(context, 'Pilih kategori terlebih dahulu.', error: true);
      return;
    }

    final adminFee = _isTransfer ? parseRupiah(_adminFee.text) : 0;
    final noteText = _note.text.trim();

    setState(() => _saving = true);
    final tx = TransactionItem(
      id: widget.existing?.id,
      type: _type,
      accountId: _accountId,
      toAccountId: _isTransfer ? _toAccountId : null,
      categoryId: _isTransfer ? 0 : _categoryId!,
      amount: amount,
      adminFee: adminFee,
      date: _date,
      note: _isTransfer && noteText.isEmpty ? 'Transfer antar akun' : noteText,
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
      message:
          'Saldo akun akan dikembalikan seperti sebelum transaksi ini dicatat.',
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

  Widget _buildAccountGrid(
    List<Account> accounts, {
    required String? selectedId,
    String? disabledId,
    required ValueChanged<String> onSelect,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    return LayoutBuilder(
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
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: mutedColor,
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
                        child: Opacity(
                          opacity: a.id == disabledId ? 0.45 : 1.0,
                          child: _AccountChoice(
                            account: a,
                            selected: a.id == selectedId,
                            onTap: () {
                              if (a.id == disabledId) {
                                showMessage(
                                  context,
                                  'Akun asal dan tujuan tidak boleh sama.',
                                  error: true,
                                );
                                return;
                              }
                              onSelect(a.id);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    final accent = _isTransfer
        ? AppColors.blue
        : (_isIncome ? AppColors.teal : AppColors.pink);
    final headerGradient = _isTransfer
        ? mainGradientFor(c.settings.accentColorIndex)
        : (_isIncome ? kIncomeGradient : kExpenseGradient);

    var accounts = c.activeAccounts;
    final currentAcc = c.accountById(_accountId);
    if (currentAcc.isDeleted && !accounts.any((a) => a.id == currentAcc.id)) {
      accounts = [currentAcc, ...accounts];
    }
    if (_toAccountId != null) {
      final destAcc = c.accountById(_toAccountId!);
      if (destAcc.isDeleted && !accounts.any((a) => a.id == destAcc.id)) {
        accounts = [...accounts, destAcc];
      }
    }

    var categories = _isTransfer ? <Category>[] : c.activeCategories(_type);
    final currentCat = _categoryId == null ? null : c.categoryById(_categoryId!);
    if (!_isTransfer && currentCat != null && currentCat.isDeleted) {
      categories = [currentCat, ...categories];
    }

    final titleText = widget.existing != null
        ? (_isTransfer ? 'Ubah Transfer Dana' : 'Ubah Transaksi')
        : (_isTransfer
            ? 'Pindah Dana Antar Akun'
            : (_isIncome ? 'Tambah Pemasukan' : 'Tambah Pengeluaran'));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(titleText),
        actions: [
          if (widget.existing != null)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.red),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          if (widget.existing == null) ...[
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'expense',
                  icon: Icon(Icons.arrow_upward_rounded, size: 16),
                  label: Text('Keluar'),
                ),
                ButtonSegment(
                  value: 'income',
                  icon: Icon(Icons.arrow_downward_rounded, size: 16),
                  label: Text('Masuk'),
                ),
                ButtonSegment(
                  value: 'transfer',
                  icon: Icon(Icons.swap_horiz_rounded, size: 16),
                  label: Text('Pindah'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (v) {
                final next = v.first;
                setState(() {
                  _type = next;
                  _categoryId = null;
                  if (next == 'transfer' &&
                      (_toAccountId == null || _toAccountId == _accountId)) {
                    _toAccountId =
                        _pickDefaultDestination(c.activeAccounts, _accountId);
                  }
                });
              },
            ),
            const SizedBox(height: 14),
          ],
          Panel(
            gradient: headerGradient,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isTransfer
                      ? 'Nominal pindah dana'
                      : (_isIncome
                          ? 'Nominal pemasukan'
                          : 'Nominal pengeluaran'),
                  style: const TextStyle(color: Colors.white70),
                ),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800),
                  cursorColor: Colors.white,
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800),
                    hintText: '0',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(
            _isTransfer
                ? 'Dari akun (sumber dana)'
                : (_isIncome
                    ? 'Masuk ke dompet / akun'
                    : 'Bayar dari dompet / akun'),
            trailing: TextButton.icon(
              onPressed: () => _addWallet(),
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
                    onPressed: () => _addWallet(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah dompet'),
                  ),
                ],
              ),
            )
          else
            _buildAccountGrid(
              accounts,
              selectedId: _accountId,
              disabledId: _isTransfer ? _toAccountId : null,
              onSelect: (id) {
                setState(() {
                  _accountId = id;
                  if (_isTransfer && _toAccountId == id) {
                    _toAccountId = _pickDefaultDestination(accounts, id);
                  }
                });
              },
            ),
          if (_isTransfer) ...[
            SectionTitle(
              'Ke akun (tujuan dana)',
              trailing: TextButton.icon(
                onPressed: () => _addWallet(asDestination: true),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah tujuan'),
              ),
            ),
            if (accounts.length < 2)
              Panel(
                child: Column(
                  children: [
                    const EmptyState(
                      icon: Icons.swap_horiz_rounded,
                      text:
                          'Minimal butuh 2 dompet/akun aktif untuk melakukan pindah dana.',
                    ),
                    FilledButton.icon(
                      onPressed: () => _addWallet(asDestination: true),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambah dompet tujuan'),
                    ),
                  ],
                ),
              )
            else
              _buildAccountGrid(
                accounts,
                selectedId: _toAccountId,
                disabledId: _accountId,
                onSelect: (id) => setState(() => _toAccountId = id),
              ),
            const SectionTitle('Biaya admin (opsional)'),
            TextField(
              controller: _adminFee,
              keyboardType: TextInputType.number,
              inputFormatters: [RupiahInputFormatter()],
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: '0 (kosongkan jika gratis)',
                filled: true,
                fillColor: cardBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                'Pemindahan dana tidak dihitung sebagai pengeluaran anggaran.',
                style: TextStyle(fontSize: 11, color: mutedColor),
              ),
            ),
          ] else ...[
            const SectionTitle('Kategori'),
            if (categories.isEmpty)
              const Panel(
                child: EmptyState(
                  icon: Icons.category_rounded,
                  text: 'Belum ada kategori. Tambahkan di menu Anggaran.',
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
                        color: cat.id == _categoryId
                            ? Colors.white
                            : cat.colorValue,
                      ),
                      label: Text(cat.name),
                      selected: cat.id == _categoryId,
                      showCheckmark: false,
                      selectedColor: cat.colorValue,
                      backgroundColor: cardBg,
                      labelStyle: TextStyle(
                        color: cat.id == _categoryId ? Colors.white : inkColor,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _categoryId = cat.id),
                    ),
                ],
              ),
          ],
          const SectionTitle('Tanggal & catatan'),
          Panel(
            onTap: _pickDate,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.event_rounded,
                    color: accentColorAt(c.settings.accentColorIndex)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(dateHeader(_date),
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: inkColor)),
                ),
                Icon(Icons.edit_calendar_rounded, color: mutedColor),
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
              labelText: _isTransfer
                  ? 'Catatan transfer (opsional)'
                  : 'Catatan (opsional)',
              filled: true,
              fillColor: cardBg,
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
            icon: Icon(
                _isTransfer ? Icons.swap_horiz_rounded : Icons.check_rounded),
            label: Text(widget.existing != null
                ? 'Simpan perubahan'
                : (_isTransfer ? 'Pindahkan Dana' : 'Simpan')),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;

    return Panel(
      onTap: onTap,
      color: selected ? color : cardBg,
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
                    color: selected ? Colors.white : inkColor,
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
                          : (negative ? AppColors.red : mutedColor),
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
