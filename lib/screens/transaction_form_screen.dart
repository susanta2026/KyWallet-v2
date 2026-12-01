import 'dart:ui';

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

  static const List<int> _quickSteps = [10000, 25000, 50000, 100000];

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

  void _applyQuickAmount(int delta) {
    HapticFeedback.selectionClick();
    final next = parseRupiah(_amount.text) + delta;
    _amount.text = plainNumber(next);
    _amount.selection = TextSelection.fromPosition(
      TextPosition(offset: _amount.text.length),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _amount.dispose();
    _adminFee.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _addWallet({bool asDestination = false}) async {
    HapticFeedback.selectionClick();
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

  Future<void> _openAccountPopup(
    List<Account> accounts, {
    required String title,
    required String? selectedId,
    String? disabledId,
    required ValueChanged<String> onSelect,
  }) async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<Account>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final inkColor = isDark ? Colors.white : AppColors.ink;
        final mutedColor = isDark ? Colors.white60 : AppColors.muted;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _GlassSheetBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: mutedColor.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.56,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final type in AccountType.all)
                          if (accounts.any((a) => a.type == type)) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 6, bottom: 6, left: 4),
                              child: Text(
                                AccountType.label(type),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: mutedColor,
                                ),
                              ),
                            ),
                            for (final a in accounts.where((x) => x.type == type)) ...[
                              Builder(
                                builder: (_) {
                                  final isDisabled = a.id == disabledId;
                                  final isSelected = a.id == selectedId;
                                  final accColor = a.colorValue;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Opacity(
                                      opacity: isDisabled ? 0.42 : 1.0,
                                      child: _GlassTile(
                                        accent: accColor,
                                        selected: isSelected,
                                        onTap: () {
                                          if (isDisabled) {
                                            showMessage(
                                              context,
                                              'Akun asal dan tujuan tidak boleh sama.',
                                              error: true,
                                            );
                                            return;
                                          }
                                          HapticFeedback.lightImpact();
                                          Navigator.of(ctx).pop(a);
                                        },
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Colors.white.withValues(alpha: 0.22)
                                                    : accColor.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                a.icon,
                                                size: 19,
                                                color: isSelected ? Colors.white : accColor,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    a.name,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                      color: isSelected ? Colors.white : inkColor,
                                                    ),
                                                  ),
                                                  Text(
                                                    rupiah(a.balance),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: isSelected
                                                          ? Colors.white.withValues(alpha: 0.9)
                                                          : mutedColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            AnimatedSwitcher(
                                              duration: const Duration(milliseconds: 180),
                                              child: isSelected
                                                  ? const Icon(
                                                      Icons.check_circle_rounded,
                                                      key: ValueKey('sel'),
                                                      color: Colors.white,
                                                    )
                                                  : const SizedBox(
                                                      key: ValueKey('unsel'),
                                                      width: 24,
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      onSelect(picked.id);
    }
  }

  Future<void> _openCategoryPopup(List<Category> categories) async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final inkColor = isDark ? Colors.white : AppColors.ink;
        final mutedColor = isDark ? Colors.white60 : AppColors.muted;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _GlassSheetBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: mutedColor.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Text(
                    'Pilih Kategori',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.52,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final cat = categories[idx];
                        final isSelected = cat.id == _categoryId;
                        final catColor = cat.colorValue;

                        return _GlassTile(
                          accent: catColor,
                          selected: isSelected,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.of(ctx).pop(cat);
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.22)
                                      : catColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  cat.iconData,
                                  size: 19,
                                  color: isSelected ? Colors.white : catColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : inkColor,
                                  ),
                                ),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        key: ValueKey('cat_sel'),
                                        color: Colors.white,
                                      )
                                    : const SizedBox(
                                        key: ValueKey('cat_unsel'),
                                        width: 24,
                                      ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _categoryId = picked.id);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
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
        showMessage(
          context,
          'Akun asal dan akun tujuan tidak boleh sama.',
          error: true,
        );
        return;
      }
    } else if (_categoryId == null) {
      showMessage(context, 'Pilih kategori terlebih dahulu.', error: true);
      return;
    }

    final adminFee = _isTransfer ? parseRupiah(_adminFee.text) : 0;
    final noteText = _note.text.trim();

    setState(() => _saving = true);
    HapticFeedback.lightImpact();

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
    if (_saving || widget.existing == null) return;
    HapticFeedback.selectionClick();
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
    setState(() => _saving = true);
    try {
      await controller.removeTransaction(widget.existing!);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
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

    Account? selectedAccount;
    for (final a in accounts) {
      if (a.id == _accountId) {
        selectedAccount = a;
        break;
      }
    }

    Account? selectedToAccount;
    for (final a in accounts) {
      if (a.id == _toAccountId) {
        selectedToAccount = a;
        break;
      }
    }

    Category? selectedCategory;
    for (final cItem in categories) {
      if (cItem.id == _categoryId) {
        selectedCategory = cItem;
        break;
      }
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
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
            ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -50,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: isDark ? 0.28 : 0.18),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 96, 20, 32),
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
                    HapticFeedback.selectionClick();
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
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
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                      cursorColor: Colors.white,
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                        hintText: '0',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final step in _quickSteps)
                          ActionChip(
                            backgroundColor: Colors.white.withValues(alpha: 0.18),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            label: Text(
                              '+${rupiah(step)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            onPressed: () => _applyQuickAmount(step),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Pop-up Dompet / Akun Asal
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
                _GlassSelectorCard(
                  accent: selectedAccount?.colorValue ?? accent,
                  leadingIcon: selectedAccount?.icon ??
                      Icons.account_balance_wallet_rounded,
                  label: _isTransfer ? 'Dompet / Akun Asal' : 'Dompet / Akun',
                  valueText: selectedAccount != null
                      ? '${selectedAccount.name} (${rupiah(selectedAccount.balance)})'
                      : 'Pilih dompet atau akun',
                  onTap: () => _openAccountPopup(
                    accounts,
                    title: _isTransfer
                        ? 'Pilih Akun Asal'
                        : 'Pilih Dompet / Akun',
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
                  _GlassSelectorCard(
                    accent: selectedToAccount?.colorValue ?? accent,
                    leadingIcon: selectedToAccount?.icon ??
                        Icons.swap_horiz_rounded,
                    label: 'Dompet / Akun Tujuan',
                    valueText: selectedToAccount != null
                        ? '${selectedToAccount.name} (${rupiah(selectedToAccount.balance)})'
                        : 'Pilih dompet tujuan',
                    onTap: () => _openAccountPopup(
                      accounts,
                      title: 'Pilih Akun Tujuan',
                      selectedId: _toAccountId,
                      disabledId: _accountId,
                      onSelect: (id) => setState(() => _toAccountId = id),
                    ),
                  ),
                const SectionTitle('Biaya admin (opsional)'),
                _GlassFieldShell(
                  child: TextField(
                    controller: _adminFee,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      hintText: '0 (kosongkan jika gratis)',
                      border: InputBorder.none,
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
                  _GlassSelectorCard(
                    accent: selectedCategory?.colorValue ?? accent,
                    leadingIcon:
                        selectedCategory?.iconData ?? Icons.category_rounded,
                    label: 'Kategori Transaksi',
                    valueText: selectedCategory?.name ?? 'Ketuk untuk memilih kategori',
                    onTap: () => _openCategoryPopup(categories),
                  ),
              ],

              const SectionTitle('Tanggal & catatan'),
              _GlassSelectorCard(
                accent: accentColorAt(c.settings.accentColorIndex),
                leadingIcon: Icons.event_rounded,
                label: 'Tanggal Transaksi',
                valueText: dateHeader(_date),
                trailingIcon: Icons.edit_calendar_rounded,
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              _GlassFieldShell(
                child: TextField(
                  controller: _note,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 120,
                  inputFormatters: [LengthLimitingTextInputFormatter(120)],
                  decoration: InputDecoration(
                    labelText: _isTransfer
                        ? 'Catatan transfer (opsional)'
                        : 'Catatan (opsional)',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: Icon(
                  _isTransfer ? Icons.swap_horiz_rounded : Icons.check_rounded,
                ),
                label: Text(
                  _saving
                      ? 'Menyimpan...'
                      : (widget.existing != null
                          ? 'Simpan perubahan'
                          : (_isTransfer ? 'Pindahkan Dana' : 'Simpan')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlassSelectorCard extends StatelessWidget {
  final Color accent;
  final IconData leadingIcon;
  final String label;
  final String valueText;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _GlassSelectorCard({
    required this.accent,
    required this.leadingIcon,
    required this.label,
    required this.valueText,
    this.trailingIcon = Icons.expand_more_rounded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? Colors.white : AppColors.ink;
    final mutedColor = isDark ? Colors.white60 : AppColors.muted;
    final radius = BorderRadius.circular(20);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.78),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.16)
                      : Colors.white.withValues(alpha: 0.9),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(leadingIcon, size: 20, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(fontSize: 11, color: mutedColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          valueText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(trailingIcon, color: mutedColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassFieldShell extends StatelessWidget {
  final Widget child;

  const _GlassFieldShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(18);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white.withValues(alpha: 0.78),
            borderRadius: radius,
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.white.withValues(alpha: 0.9),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassSheetBox extends StatelessWidget {
  final Widget child;

  const _GlassSheetBox({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(28);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF1E2230).withValues(alpha: 0.88),
                      const Color(0xFF141722).withValues(alpha: 0.84),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.92),
                      Colors.white.withValues(alpha: 0.82),
                    ],
            ),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassTile extends StatelessWidget {
  final Color accent;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _GlassTile({
    required this.accent,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(18);

    return AnimatedScale(
      scale: selected ? 1.01 : 0.99,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: selected
                  ? accent
                  : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.white.withValues(alpha: 0.65)),
              border: Border.all(
                color: selected
                    ? accent.withValues(alpha: 0.8)
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.85)),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
