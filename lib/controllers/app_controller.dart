import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AppController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  bool loading = true;
  String? error;

  List<Account> accounts = const []; // termasuk yang sudah dihapus (soft delete)
  List<Category> categories = const []; // termasuk yang sudah dihapus (soft delete)
  List<TransactionItem> transactions = const [];
  List<Budget> budgets = const [];
  List<SavingMutation> savings = const [];
  Map<String, int> closings = const {};

  AppSettings settings = const AppSettings();
  AppThemePreset _themePreset = AppThemePreset.liquidGlass;
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  static const _kThemeMode = 'kw_theme_mode';
  static const _kAccentColor = 'kw_accent_color';
  static const _kThemePreset = 'kw_theme_preset';
  static const _kBudgetStartDay = 'kw_budget_start_day';
  static const _kUseCustomRange = 'kw_use_custom_range';
  static const _kCustomStart = 'kw_custom_start';
  static const _kCustomEnd = 'kw_custom_end';
  static const _kBudgetAlertPercent = 'kw_budget_alert_percent';
  static const _kDefaultTab = 'kw_default_tab';

  AppThemePreset get themePreset => _themePreset;

  ThemePresetSpec get activeThemeSpec => themePresetSpecFromId(_themePreset.name);

  AppThemeIcons get activeThemeIcons => iconsForThemePreset(_themePreset);

  // ------------------------------------------------------------ Lifecycle
  Future<void> load() async {
    try {
      await _loadSettings();
      selectedMonth = _anchorMonthFor(DateTime.now(), settings.budgetStartDay);
      await _refresh();
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  DateTime _anchorMonthFor(DateTime now, int startDay) {
    final safeDay = startDay.clamp(1, 28);
    if (now.day < safeDay) {
      return DateTime(now.year, now.month - 1);
    }
    return DateTime(now.year, now.month);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final rawMode = prefs.getString(_kThemeMode) ?? 'system';
    final themeMode = switch (rawMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final savedPresetId = prefs.getString(_kThemePreset);
    _themePreset = themePresetSpecFromId(savedPresetId).preset;

    final startStr = prefs.getString(_kCustomStart);
    final endStr = prefs.getString(_kCustomEnd);
    settings = AppSettings(
      themeMode: themeMode,
      accentColorIndex: prefs.getInt(_kAccentColor) ?? 0,
      budgetStartDay: (prefs.getInt(_kBudgetStartDay) ?? 1).clamp(1, 28),
      useCustomRange: prefs.getBool(_kUseCustomRange) ?? false,
      customStartDate: startStr != null ? DateTime.tryParse(startStr) : null,
      customEndDate: endStr != null ? DateTime.tryParse(endStr) : null,
      budgetAlertPercent:
          (prefs.getInt(_kBudgetAlertPercent) ?? 80).clamp(50, 100),
      defaultTabIndex: (prefs.getInt(_kDefaultTab) ?? 0).clamp(0, 3),
    );
  }

  Future<void> _saveSettings(AppSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    final modeStr = switch (s.themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_kThemeMode, modeStr);
    await prefs.setInt(_kAccentColor, s.accentColorIndex);
    await prefs.setString(_kThemePreset, activeThemeSpec.id);
    await prefs.setInt(_kBudgetStartDay, s.budgetStartDay);
    await prefs.setBool(_kUseCustomRange, s.useCustomRange);
    if (s.customStartDate != null) {
      await prefs.setString(_kCustomStart, s.customStartDate!.toIso8601String());
    } else {
      await prefs.remove(_kCustomStart);
    }
    if (s.customEndDate != null) {
      await prefs.setString(_kCustomEnd, s.customEndDate!.toIso8601String());
    } else {
      await prefs.remove(_kCustomEnd);
    }
    await prefs.setInt(_kBudgetAlertPercent, s.budgetAlertPercent);
    await prefs.setInt(_kDefaultTab, s.defaultTabIndex);
  }

  Future<void> setThemePreset(AppThemePreset preset) async {
    _themePreset = preset;
    final spec = themePresetSpecFromId(preset.name);
    var bestIdx = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < kAccentChoices.length; i++) {
      final c = kAccentChoices[i].color;
      final dr = (c.r - spec.primaryColor.r).abs();
      final dg = (c.g - spec.primaryColor.g).abs();
      final db = (c.b - spec.primaryColor.b).abs();
      final dist = dr + dg + db;
      if (dist < bestDist) {
        bestDist = dist;
        bestIdx = i;
      }
    }
    settings = settings.copyWith(accentColorIndex: bestIdx);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemePreset, spec.id);
    await prefs.setInt(_kAccentColor, settings.accentColorIndex);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    final startDayChanged = next.budgetStartDay != settings.budgetStartDay;
    settings = next;
    if (startDayChanged && !next.useCustomRange) {
      selectedMonth = _anchorMonthFor(DateTime.now(), next.budgetStartDay);
    }
    await _saveSettings(next);
    notifyListeners();
  }

  Future<void> setBudgetStartDay(int day) => updateSettings(
        settings.copyWith(
          budgetStartDay: day.clamp(1, 28),
          useCustomRange: false,
        ),
      );

  Future<void> setCustomDateRange(DateTime start, DateTime end) => updateSettings(
        settings.copyWith(
          useCustomRange: true,
          customStartDate: DateTime(start.year, start.month, start.day),
          customEndDate: DateTime(end.year, end.month, end.day),
        ),
      );

  Future<void> clearCustomDateRange() =>
      updateSettings(settings.copyWith(useCustomRange: false));

  Future<void> _refresh() async {
    accounts = await _db.getAccounts();
    categories = await _db.getCategories();
    transactions = await _db.getTransactions();
    budgets = await _db.getBudgets();
    savings = await _db.getSavings();
    closings = await _db.getClosings();
  }

  Future<void> _mutate(Future<void> Function() action) async {
    await action();
    await _refresh();
    notifyListeners();
  }

  // ------------------------------------------------------------ Periode / Siklus aktif
  BudgetPeriod periodFor(DateTime m) {
    if (settings.useCustomRange &&
        settings.customStartDate != null &&
        settings.customEndDate != null) {
      return BudgetPeriod.custom(
        settings.customStartDate!,
        settings.customEndDate!,
      );
    }
    return BudgetPeriod.fromCycle(m, settings.budgetStartDay);
  }

  BudgetPeriod get activePeriod => periodFor(selectedMonth);

  String periodKey(DateTime m) => periodFor(m).key;

  String periodLabel(DateTime m) {
    final p = periodFor(m);
    if (!p.isCustom && settings.budgetStartDay == 1) {
      return monthLabel(m);
    }
    return '${_shortDate(p.start)} - ${_shortDate(p.end)}';
  }

  String _shortDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  double get warningRatio => settings.budgetAlertPercent / 100.0;

  void shiftMonth(int delta) {
    if (settings.useCustomRange &&
        settings.customStartDate != null &&
        settings.customEndDate != null) {
      final p = activePeriod;
      final shiftDays = p.totalDays * delta;
      final nextStart = p.start.add(Duration(days: shiftDays));
      final nextEnd = DateTime(p.end.year, p.end.month, p.end.day)
          .add(Duration(days: shiftDays));
      updateSettings(
        settings.copyWith(
          customStartDate: nextStart,
          customEndDate: nextEnd,
        ),
      );
      return;
    }
    selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + delta);
    notifyListeners();
  }

  // ------------------------------------------------------------ Query
  List<Account> get activeAccounts =>
      accounts.where((a) => !a.isDeleted).toList();

  List<Account> activeAccountsByType(String type) =>
      accounts.where((a) => !a.isDeleted && a.type == type).toList();

  int get totalBalance => activeAccounts.fold<int>(0, (s, a) => s + a.balance);

  Account accountById(String id) => accounts.firstWhere(
        (a) => a.id == id,
        orElse: () => Account(id: id, name: id, balance: 0),
      );

  List<Category> activeCategories(String type) =>
      categories.where((c) => c.type == type && !c.isDeleted).toList();

  Category? categoryById(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<TransactionItem> txOfMonth(DateTime m) {
    final p = periodFor(m);
    final inclusiveEnd =
        DateTime(p.end.year, p.end.month, p.end.day, 23, 59, 59, 999, 999);
    return transactions
        .where((t) => !t.date.isBefore(p.start) && !t.date.isAfter(inclusiveEnd))
        .toList();
  }

  int totalOf(DateTime m, String type) => txOfMonth(m)
      .where((t) => t.type == type)
      .fold<int>(0, (s, t) => s + t.amount);

  Map<int, int> expenseByCategory(DateTime m) {
    final map = <int, int>{};
    for (final t in txOfMonth(m)) {
      if (!t.isExpense) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  int budgetOf(DateTime m, int? categoryId) {
    final key = periodKey(m);
    for (final b in budgets) {
      if (b.month == key && b.categoryId == categoryId) return b.amount;
    }
    return 0;
  }

  /// Anggaran total yang diset; bila belum ada, dijumlahkan dari batas kategori.
  int effectiveBudget(DateTime m) {
    final total = budgetOf(m, null);
    if (total > 0) return total;
    final key = periodKey(m);
    var sum = 0;
    for (final b in budgets) {
      if (b.month == key && b.categoryId != null) sum += b.amount;
    }
    return sum;
  }

  bool hasExplicitTotal(DateTime m) => budgetOf(m, null) > 0;

  bool isClosed(DateTime m) => closings.containsKey(periodKey(m));

  int get savingsBalance =>
      savings.fold<int>(0, (s, e) => e.isIn ? s + e.amount : s - e.amount);

  bool hasBudgetsIn(DateTime m) {
    final key = periodKey(m);
    return budgets.any((b) => b.month == key);
  }

  // ------------------------------------------------------------ Evaluasi
  Evaluation evaluate(DateTime m) {
    final period = periodFor(m);
    final budget = effectiveBudget(m);
    final spent = totalOf(m, 'expense');
    final income = totalOf(m, 'income');

    final usages = <CategoryUsage>[];
    expenseByCategory(m).forEach((id, value) {
      final cat = categoryById(id);
      usages.add(
        CategoryUsage(
          categoryId: id,
          name: cat?.name ?? 'Tanpa kategori',
          color: cat?.colorValue ?? AppColors.muted,
          icon: cat?.iconData ?? Icons.category_rounded,
          spent: value,
          limit: budgetOf(m, id),
          share: spent > 0 ? value * 100 / spent : 0.0,
        ),
      );
    });
    usages.sort((a, b) => b.spent.compareTo(a.spent));

    final expenses = txOfMonth(m).where((t) => t.isExpense).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final top = expenses.take(10).map((t) {
      final cat = categoryById(t.categoryId);
      return EvalTx(
        date: t.date,
        category: cat?.name ?? '-',
        account: accountById(t.accountId).name,
        note: t.note,
        amount: t.amount,
      );
    }).toList();

    final notes = <String>[];
    final label = periodLabel(m);
    if (budget > 0) {
      if (spent > budget) {
        final over = (spent - budget) * 100 / budget;
        notes.add(
          'Pengeluaran $label sebesar ${rupiah(spent)} melebihi anggaran ${rupiah(budget)} '
          'sebanyak ${rupiah(spent - budget)} (${percentText(over)}%).',
        );
      } else {
        notes.add(
          'Pengeluaran $label ${rupiah(spent)} masih di dalam anggaran ${rupiah(budget)}. '
          'Sisa anggaran ${rupiah(budget - spent)}.',
        );
      }
    } else {
      notes.add('Anggaran belum diatur untuk periode $label.');
    }
    if (usages.isNotEmpty) {
      final t1 = usages.first;
      notes.add(
        'Kategori terbesar: ${t1.name} sebesar ${rupiah(t1.spent)} (${percentText(t1.share)}% dari total pengeluaran).',
      );
      if (usages.length > 1) {
        final t2 = usages[1];
        notes.add(
          'Kategori kedua: ${t2.name} sebesar ${rupiah(t2.spent)} (${percentText(t2.share)}%).',
        );
      }
    }
    for (final u in usages) {
      if (u.overLimit) {
        notes.add(
          'Kategori ${u.name} melewati batas ${rupiah(u.limit)} sebesar ${rupiah(u.spent - u.limit)}.',
        );
      }
    }
    if (budget > 0 && spent > budget) {
      final focus = usages.isNotEmpty ? usages.first.name : 'kategori terbesar';
      notes.add(
        'Target periode berikutnya: kurangi pengeluaran minimal ${rupiah(spent - budget)}, mulai dari $focus.',
      );
      notes.add(
        'Catat pengeluaran setiap hari dan tinjau berkala agar tidak melewati batas anggaran.',
      );
      if (income > 0 && spent > income) {
        notes.add(
          'Pengeluaran juga melebihi pemasukan periode ini (${rupiah(income)}). '
          'Pertimbangkan menekan pengeluaran yang tidak mendesak atau menambah pemasukan.',
        );
      }
    }

    return Evaluation(
      month: m,
      period: period,
      budget: budget,
      spent: spent,
      income: income,
      usages: usages,
      topTransactions: top,
      notes: notes,
    );
  }

  // ------------------------------------------------------------ Aksi: akun/wallet
  Future<void> saveAccount(Account a, {bool isNew = false}) => _mutate(() async {
        if (isNew) {
          await _db.insertAccount(a);
        } else {
          await _db.updateAccount(a);
        }
      });

  Future<void> deleteAccount(Account a) => _mutate(() async {
        if (activeAccounts.length <= 1) {
          throw const AppException('Minimal harus ada 1 dompet atau akun aktif.');
        }
        await _db.softDeleteAccount(a.id);
      });

  // ------------------------------------------------------------ Aksi: transaksi & transfer
  Future<void> saveTransaction(TransactionItem t, {TransactionItem? old}) =>
      _mutate(() async {
        if (old == null) {
          await _db.addTransaction(t);
        } else {
          await _db.updateTransaction(old, t);
        }
      });

  Future<void> transferFunds({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    int adminFee = 0,
    required DateTime date,
    String note = '',
  }) async {
    if (amount <= 0) {
      throw const AppException('Nominal transfer harus lebih dari 0.');
    }
    if (fromAccountId == toAccountId) {
      throw const AppException('Akun asal dan akun tujuan tidak boleh sama.');
    }
    if (adminFee < 0) {
      throw const AppException('Biaya admin tidak boleh negatif.');
    }
    final tx = TransactionItem(
      type: 'transfer',
      accountId: fromAccountId,
      toAccountId: toAccountId,
      categoryId: 0,
      amount: amount,
      adminFee: adminFee,
      date: date,
      note: note.trim().isEmpty ? 'Transfer antar akun' : note.trim(),
    );
    await saveTransaction(tx);
  }

  Future<void> removeTransaction(TransactionItem t) =>
      _mutate(() => _db.deleteTransaction(t));

  // ------------------------------------------------------------ Aksi: kategori
  Future<void> saveCategory(Category c) => _mutate(() async {
        if (c.name.trim().isEmpty) {
          throw const AppException('Nama kategori tidak boleh kosong.');
        }
        if (c.id == null) {
          await _db.insertCategory(c);
        } else {
          await _db.updateCategory(c);
        }
      });

  Future<void> deleteCategory(Category c) =>
      _mutate(() => _db.softDeleteCategory(c.id!));

  // ------------------------------------------------------------ Aksi: anggaran
  Future<void> setBudget(DateTime m, int? categoryId, int amount) =>
      _mutate(() => _db.setBudget(periodKey(m), categoryId, amount));

  Future<void> copyBudgetsFromPrevious() async {
    final prev = BudgetPeriod.fromCycle(
      DateTime(selectedMonth.year, selectedMonth.month - 1),
      settings.budgetStartDay,
    );
    final from = prev.key;
    final to = periodKey(selectedMonth);
    if (!budgets.any((b) => b.month == from)) {
      throw const AppException('Periode sebelumnya belum memiliki anggaran.');
    }
    await _mutate(() => _db.copyBudgets(from, to));
  }

  Future<void> closeMonth(DateTime m) async {
    final label = periodLabel(m);
    if (isClosed(m)) {
      throw AppException('Periode $label sudah ditutup.');
    }
    final budget = effectiveBudget(m);
    if (budget <= 0) {
      throw const AppException('Atur anggaran periode ini terlebih dahulu.');
    }
    final spent = totalOf(m, 'expense');
    await _mutate(
      () => _db.closeMonth(periodKey(m), budget, spent, 'Sisa anggaran $label'),
    );
  }

  // ------------------------------------------------------------ Aksi: tabungan
  Future<void> addSaving(String type, int amount, String note) async {
    if (amount <= 0) throw const AppException('Nominal harus lebih dari 0.');
    if (type == 'out' && amount > savingsBalance) {
      throw AppException(
        'Saldo tabungan tidak mencukupi. Tersedia ${rupiah(savingsBalance)}.',
      );
    }
    final fallback = type == 'in' ? 'Setoran tabungan' : 'Penarikan tabungan';
    await _mutate(
      () => _db.addSaving(type, amount, note.isEmpty ? fallback : note),
    );
  }
}
