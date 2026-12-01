import 'package:flutter/material.dart';

import '../utils/icons.dart';

class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class AccountType {
  AccountType._();

  static const String cash = 'cash';
  static const String bank = 'bank';
  static const String wallet = 'wallet';

  static const List<String> all = [cash, bank, wallet];

  static String label(String type) {
    switch (type) {
      case cash:
        return 'Dompet / Cash';
      case bank:
        return 'Rekening Bank';
      case wallet:
        return 'E-Wallet';
      default:
        return 'Lainnya';
    }
  }

  static String shortLabel(String type) {
    switch (type) {
      case cash:
        return 'Dompet';
      case bank:
        return 'Bank';
      case wallet:
        return 'E-Wallet';
      default:
        return 'Akun';
    }
  }

  static IconData icon(String type) {
    switch (type) {
      case cash:
        return Icons.payments_rounded;
      case bank:
        return Icons.account_balance_rounded;
      case wallet:
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.wallet_rounded;
    }
  }

  static int defaultColorIndex(String type) {
    switch (type) {
      case cash:
        return 4; // oranye
      case bank:
        return 1; // biru
      case wallet:
        return 0; // ungu
      default:
        return 2; // toska
    }
  }
}

class Account {
  final String id;
  final String name;
  final String type; // cash | bank | wallet
  final int balance;
  final int color; // indeks ke kCategoryColors
  final bool isDeleted;

  const Account({
    required this.id,
    required this.name,
    this.type = AccountType.cash,
    required this.balance,
    this.color = 4,
    this.isDeleted = false,
  });

  factory Account.fromMap(Map<String, Object?> m) {
    final id = m['id'] as String;
    final rawType = m['type'] as String?;
    final type = rawType ??
        (id == 'bank'
            ? AccountType.bank
            : (id == 'wallet' ? AccountType.wallet : AccountType.cash));
    return Account(
      id: id,
      name: m['name'] as String,
      type: type,
      balance: m['balance'] as int,
      color: (m['color'] as int?) ?? AccountType.defaultColorIndex(type),
      isDeleted: ((m['is_deleted'] as int?) ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'balance': balance,
        'color': color,
        'is_deleted': isDeleted ? 1 : 0,
      };

  IconData get icon => AccountType.icon(type);
  Color get colorValue => colorAt(color);
  String get typeLabel => AccountType.shortLabel(type);
}

class Category {
  final int? id;
  final String name;
  final String type; // income | expense
  final int icon; // indeks ke kCategoryIcons
  final int color; // indeks ke kCategoryColors
  final bool isDeleted;

  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.isDeleted = false,
  });

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int,
        name: m['name'] as String,
        type: m['type'] as String,
        icon: m['icon'] as int,
        color: m['color'] as int,
        isDeleted: (m['is_deleted'] as int) == 1,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'type': type,
        'icon': icon,
        'color': color,
        'is_deleted': isDeleted ? 1 : 0,
      };

  IconData get iconData => iconAt(icon);
  Color get colorValue => colorAt(color);
}

class TransactionItem {
  final int? id;
  final String type; // income | expense | transfer
  final String accountId; // akun sumber (atau akun transaksi)
  final String? toAccountId; // akun tujuan khusus untuk type == 'transfer'
  final int categoryId; // 0 jika transfer
  final int amount;
  final int adminFee; // biaya admin opsional saat transfer
  final DateTime date;
  final String note;

  const TransactionItem({
    this.id,
    required this.type,
    required this.accountId,
    this.toAccountId,
    required this.categoryId,
    required this.amount,
    this.adminFee = 0,
    required this.date,
    this.note = '',
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
  bool get isTransfer => type == 'transfer';

  factory TransactionItem.fromMap(Map<String, Object?> m) => TransactionItem(
        id: m['id'] as int,
        type: m['type'] as String,
        accountId: m['account_id'] as String,
        toAccountId: m['to_account_id'] as String?,
        categoryId: (m['category_id'] as int?) ?? 0,
        amount: m['amount'] as int,
        adminFee: (m['admin_fee'] as int?) ?? 0,
        date: DateTime.parse(m['date'] as String),
        note: (m['note'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'account_id': accountId,
        'to_account_id': toAccountId,
        'category_id': categoryId,
        'amount': amount,
        'admin_fee': adminFee,
        'date': date.toIso8601String(),
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      };
}

class Budget {
  final int? id;
  final String month; // kunci periode (yyyy-MM atau custom:yyyyMMdd-yyyyMMdd)
  final int? categoryId; // null = anggaran total periode
  final int amount;

  const Budget({
    this.id,
    required this.month,
    this.categoryId,
    required this.amount,
  });

  factory Budget.fromMap(Map<String, Object?> m) => Budget(
        id: m['id'] as int,
        month: m['month'] as String,
        categoryId: m['category_id'] as int?,
        amount: m['amount'] as int,
      );
}

class BudgetPeriod {
  final DateTime start;
  final DateTime end;
  final String key;
  final bool isCustom;

  const BudgetPeriod({
    required this.start,
    required this.end,
    required this.key,
    this.isCustom = false,
  });

  /// Menghitung jendela siklus bulanan berdasarkan tanggal mulai (misal: tgl 10 -> 10 bulan ini s.d. 9 bulan depan).
  factory BudgetPeriod.fromCycle(DateTime anchorMonth, int startDay) {
    final safeDay = startDay.clamp(1, 28);
    final start = DateTime(anchorMonth.year, anchorMonth.month, safeDay);
    final nextMonth = DateTime(anchorMonth.year, anchorMonth.month + 1, safeDay);
    final end = nextMonth.subtract(const Duration(seconds: 1));
    final mm = anchorMonth.month.toString().padLeft(2, '0');
    return BudgetPeriod(
      start: start,
      end: end,
      key: '${anchorMonth.year}-$mm',
      isCustom: false,
    );
  }

  /// Rentang tanggal bebas yang dipilih langsung oleh user.
  factory BudgetPeriod.custom(DateTime startDate, DateTime endDate) {
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    final rawEnd = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    final e = rawEnd.isBefore(s)
        ? DateTime(s.year, s.month, s.day, 23, 59, 59)
        : rawEnd;
    String fmt(DateTime d) =>
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return BudgetPeriod(
      start: s,
      end: e,
      key: 'custom:${fmt(s)}-${fmt(e)}',
      isCustom: true,
    );
  }

  int get totalDays => end.difference(start).inDays + 1;
}

class AppSettings {
  final ThemeMode themeMode;
  final int accentColorIndex; // indeks ke kCategoryColors
  final int budgetStartDay; // 1..28
  final bool useCustomRange;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final int budgetAlertPercent; // misal 80%
  final int defaultTabIndex; // 0..3

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accentColorIndex = 0,
    this.budgetStartDay = 1,
    this.useCustomRange = false,
    this.customStartDate,
    this.customEndDate,
    this.budgetAlertPercent = 80,
    this.defaultTabIndex = 0,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? accentColorIndex,
    int? budgetStartDay,
    bool? useCustomRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    int? budgetAlertPercent,
    int? defaultTabIndex,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accentColorIndex: accentColorIndex ?? this.accentColorIndex,
      budgetStartDay: budgetStartDay ?? this.budgetStartDay,
      useCustomRange: useCustomRange ?? this.useCustomRange,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
      budgetAlertPercent: budgetAlertPercent ?? this.budgetAlertPercent,
      defaultTabIndex: defaultTabIndex ?? this.defaultTabIndex,
    );
  }
}

class SavingMutation {
  final int id;
  final String type; // in | out
  final int amount;
  final DateTime date;
  final String note;

  const SavingMutation({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
  });

  bool get isIn => type == 'in';

  factory SavingMutation.fromMap(Map<String, Object?> m) => SavingMutation(
        id: m['id'] as int,
        type: m['type'] as String,
        amount: m['amount'] as int,
        date: DateTime.parse(m['date'] as String),
        note: (m['note'] as String?) ?? '',
      );
}

class CategoryUsage {
  final int? categoryId;
  final String name;
  final Color color;
  final IconData icon;
  final int spent;
  final int limit; // 0 = tanpa batas
  final double share; // persen dari total pengeluaran

  const CategoryUsage({
    this.categoryId,
    required this.name,
    required this.color,
    required this.icon,
    required this.spent,
    required this.limit,
    required this.share,
  });

  bool get overLimit => limit > 0 && spent > limit;
}

class EvalTx {
  final DateTime date;
  final String category;
  final String account;
  final String note;
  final int amount;

  const EvalTx({
    required this.date,
    required this.category,
    required this.account,
    required this.note,
    required this.amount,
  });
}

class Evaluation {
  final DateTime month;
  final BudgetPeriod? period;
  final int budget;
  final int spent;
  final int income;
  final List<CategoryUsage> usages;
  final List<EvalTx> topTransactions;
  final List<String> notes;

  const Evaluation({
    required this.month,
    this.period,
    required this.budget,
    required this.spent,
    required this.income,
    required this.usages,
    required this.topTransactions,
    required this.notes,
  });

  bool get hasBudget => budget > 0;
  bool get isDeficit => budget > 0 && spent > budget;
  int get diff => spent - budget; // > 0 berarti defisit
  double get overPercent => budget > 0 ? (spent - budget) * 100 / budget : 0.0;
  double get usedRatio => budget > 0 ? spent / budget : 0.0;
}
